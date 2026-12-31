//! A file in memory for what is written once and read for days: the records of the content.
//!
//! Memory of the heap can only go to swap, and the service has none: 2.5 GB of records were there in full however seldom somebody read
//! them. Pages of a mapped file the system writes out and drops when it needs room, and reads again on the next use. With enough
//! memory they stay. The file has no name, so it is gone with the last record that is in it, or with the process.
use std::{fs::{File, OpenOptions}, io, os::fd::AsRawFd, path::{Path, PathBuf}, ptr::NonNull, sync::{Arc, OnceLock}};
use parking_lot::Mutex;

/// Room in the address space. The disk is taken in steps of `STEP`, before anything is written: a page that finds no room on the
/// disk would end the process.
const ROOM: usize = 64 << 30;
const STEP: usize = 32 << 20;
/// Bytes that stay free on the disk: the database and its log are on it too.
const RESERVE: u64 = 8 << 30;
const WORD: usize = size_of::<u64>();

pub struct Shelf {
    base: NonNull<u8>,
    end: Mutex<End>,
}

struct End {
    file: File,
    used: usize,
    /// Bytes that the disk has given.
    given: usize,
    /// The disk gave no more once: what comes later goes to the heap, and does not take what somebody else makes free.
    full: bool,
    reserve: u64,
}

// SAFETY: `take` gives each part of the mapping to one caller, and nothing else writes to it.
unsafe impl Send for Shelf {}
// SAFETY: as above; `end` is behind a lock.
unsafe impl Sync for Shelf {}

static DIR: OnceLock<PathBuf> = OnceLock::new();

/// Where the server puts such files: a directory on a disk. Without one, as in tools and tests, records are on the heap.
pub fn set_dir(dir: &Path) {
    let _ = DIR.set(dir.to_owned());
}

impl Shelf {
    /// None without a directory, or when the system gives no such file; the heap does as well.
    pub fn new() -> Option<Arc<Shelf>> {
        Shelf::within(DIR.get()?, RESERVE).inspect_err(|e| eprintln!("no mapped file for the records, they go to the heap: {e}")).ok().map(Arc::new)
    }

    fn within(dir: &Path, reserve: u64) -> io::Result<Shelf> {
        use std::os::unix::fs::OpenOptionsExt;
        let file = OpenOptions::new().read(true).write(true).mode(0o600).custom_flags(libc::O_TMPFILE).open(dir)?;
        file.set_len(ROOM as u64)?;
        // SAFETY: a new mapping at a place that the system chooses. The file has no name, so nobody else can cut it.
        let base = unsafe { libc::mmap(std::ptr::null_mut(), ROOM, libc::PROT_READ | libc::PROT_WRITE, libc::MAP_SHARED | libc::MAP_NORESERVE, file.as_raw_fd(), 0) };
        if base == libc::MAP_FAILED {
            return Err(io::Error::last_os_error());
        }
        let base = NonNull::new(base.cast()).ok_or(io::ErrorKind::OutOfMemory)?;
        Ok(Shelf { base, end: Mutex::new(End { file, used: 0, given: 0, full: false, reserve }) })
    }

    /// `words` zeros of 8 bytes that belong to the caller as long as the shelf lives. None when the disk has no room.
    pub fn take(&self, words: usize) -> Option<NonNull<u64>> {
        let mut end = self.end.lock();
        let (at, to) = (end.used, end.used.checked_add(words.checked_mul(WORD)?)?);
        if to > end.given {
            let given = to.next_multiple_of(STEP);
            if end.full || given > ROOM {
                return None;
            }
            if !end.grow(given) {
                end.full = true;
                eprintln!("the mapped file for the records takes no more of the disk, the rest go to the heap: {} MiB", end.given >> 20);
                return None;
            }
            end.given = given;
        }
        end.used = to;
        // SAFETY: `at` is within the mapping, and a multiple of 8 from its start, which is that of a page.
        Some(unsafe { self.base.add(at) }.cast())
    }
}

impl End {
    /// Whether the disk gave room up to `given` bytes and still has the reserve.
    fn grow(&self, given: usize) -> bool {
        // SAFETY: plain numbers, for which zeros are a value.
        let mut disk: libc::statvfs = unsafe { std::mem::zeroed() };
        // SAFETY: a call with a file that is open and a place for the answer.
        if unsafe { libc::fstatvfs(self.file.as_raw_fd(), &mut disk) } != 0 {
            return false;
        }
        let (more, free) = ((given - self.given) as u64, disk.f_bavail as u64 * disk.f_frsize as u64);
        // SAFETY: a call with a file that is open.
        free >= self.reserve.saturating_add(more) && unsafe { libc::fallocate(self.file.as_raw_fd(), 0, self.given as i64, more as i64) } == 0
    }
}

impl Drop for Shelf {
    fn drop(&mut self) {
        // SAFETY: the mapping of `within`. Whoever took a part holds the shelf, so nobody has one now.
        unsafe { libc::munmap(self.base.as_ptr().cast(), ROOM) };
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::checker::packed_json::Packed;
    use serde_json::json;

    #[test]
    fn records_on_a_shelf_read_as_those_on_the_heap() {
        let dir = std::env::current_dir().unwrap();
        let shelf = Arc::new(Shelf::within(&dir, 0).unwrap());
        let of = |i: usize| json!({ "id": format!("TASK-{i}"), "n": i, "text": "é".repeat(i % 700), "list": [i, null, { "a": [] }], "many": (0..i % 40).map(|k| (format!("k{k}"), json!(k))).collect::<serde_json::Map<_, _>>() });
        let made: Vec<Packed> = (0..20_000).map(|i| Packed::on(&of(i), Some(&shelf))).collect();
        assert!(shelf.end.lock().given >= STEP);
        assert_eq!(Arc::strong_count(&shelf), made.len() + 1);
        for (i, p) in made.iter().enumerate() {
            assert!(p.same(&of(i)));
        }
        drop(made);
        assert_eq!(Arc::strong_count(&shelf), 1);
    }

    #[test]
    fn a_shelf_without_room_gives_nothing() {
        let shelf = Shelf::within(&std::env::current_dir().unwrap(), 0).unwrap();
        assert!(shelf.take(ROOM / WORD + 1).is_none());
        assert!(shelf.take(usize::MAX).is_none());
        assert!(shelf.take(1).is_some());
        assert!(Shelf::within(Path::new("/nowhere"), 0).is_err());
    }

    /// The reserve is not touched, also when room comes back; the record is on the heap then.
    #[test]
    fn a_shelf_leaves_the_reserve_of_the_disk() {
        let shelf = Arc::new(Shelf::within(&std::env::current_dir().unwrap(), u64::MAX).unwrap());
        assert!(shelf.take(1).is_none());
        shelf.end.lock().reserve = 0;
        assert!(shelf.take(1).is_none());
        assert_eq!(shelf.end.lock().given, 0);
        let record = json!({ "id": "TASK-1", "text": "on the heap" });
        assert!(Packed::on(&record, Some(&shelf)).same(&record));
        assert_eq!(Arc::strong_count(&shelf), 1);
    }
}
