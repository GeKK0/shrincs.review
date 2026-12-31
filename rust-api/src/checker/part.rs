//! Texts that lists beside the records name: the title of a record in the atlas, the question of a follow-up.
use crate::checker::model::RecordFile;
use serde::{Serialize, Serializer};
use std::{fmt, ops::Deref, ptr::NonNull, sync::Arc};

/// A text of a record, read where the record has it, or one that somebody made. The titles, summaries and questions were in memory
/// a second and third time: 900 MB (2026-12-28).
#[derive(Clone)]
pub struct Part(Place);

#[derive(Clone)]
enum Place {
    Made(Box<str>),
    /// `len` bytes of the record, which is held for them.
    Of { _record: Arc<RecordFile>, at: NonNull<u8>, len: usize },
}

// SAFETY: a `Part` only reads the text, as a `&str` does, and the record that it holds can go to another thread.
unsafe impl Send for Part {}
// SAFETY: as above.
unsafe impl Sync for Part {}

impl Part {
    /// The text that `find` gives of the record. "" when it gives none.
    pub fn of(record: &Arc<RecordFile>, find: impl for<'r> FnOnce(&'r RecordFile) -> Option<&'r str>) -> Part {
        match find(record) {
            // Shorter ones are no larger than the place that names them.
            Some(text) if text.len() > 16 => Part(Place::Of { _record: record.clone(), at: NonNull::from(text).cast(), len: text.len() }),
            text => text.unwrap_or("").into(),
        }
    }
    /// The same text, and not of another copy of the record: that one would stay in memory for it.
    pub fn same(&self, o: &Part) -> bool {
        let held = |p: &Part| match &p.0 { Place::Of { _record, .. } => Some(Arc::as_ptr(_record)), Place::Made(_) => None };
        held(self) == held(o) && self == o
    }
    pub fn as_str(&self) -> &str {
        self
    }
}

impl Deref for Part {
    type Target = str;
    fn deref(&self) -> &str {
        match &self.0 {
            Place::Made(text) => text,
            // SAFETY: `find` must work for every lifetime, so it gave a text of the record or a `'static` one. The record is held here:
            // nobody can have it mutably or free it, and its texts are not where its `Arc` is moved to.
            Place::Of { at, len, .. } => unsafe { std::str::from_utf8_unchecked(std::slice::from_raw_parts(at.as_ptr(), *len)) },
        }
    }
}
impl Default for Part {
    fn default() -> Part {
        "".into()
    }
}
impl From<&str> for Part {
    fn from(text: &str) -> Part {
        Part(Place::Made(text.into()))
    }
}
impl From<String> for Part {
    fn from(text: String) -> Part {
        Part(Place::Made(text.into()))
    }
}
impl PartialEq for Part {
    fn eq(&self, o: &Part) -> bool {
        **self == **o
    }
}
impl PartialEq<str> for Part {
    fn eq(&self, o: &str) -> bool {
        **self == *o
    }
}
impl PartialEq<&str> for Part {
    fn eq(&self, o: &&str) -> bool {
        **self == **o
    }
}
impl Serialize for Part {
    fn serialize<S: Serializer>(&self, s: S) -> Result<S::Ok, S::Error> {
        s.serialize_str(self)
    }
}
impl fmt::Debug for Part {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        (**self).fmt(f)
    }
}
impl fmt::Display for Part {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        (**self).fmt(f)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::checker::packed_json::Packed;
    use serde_json::json;

    #[test]
    fn a_part_outlives_the_list_its_record_was_in() {
        let long = "é title that is longer than its place";
        let record = Arc::new(RecordFile { path: "a.md".into(), data: Packed::new(&json!({ "title": long, "id": "TASK-1" })), body: "the text below the fields".into() });
        let (title, id, none, body) = (Part::of(&record, |r| r.str("title")), Part::of(&record, |r| r.str("id")), Part::of(&record, |r| r.str("why")), Part::of(&record, |r| Some(&r.body)));
        assert_eq!(title.as_ptr(), record.str("title").unwrap().as_ptr());
        let again = Arc::new(RecordFile { path: record.path.clone(), data: record.data.clone(), body: "a new text".into() });
        let other = Part::of(&again, |r| r.str("title"));
        assert!(title == other && !title.same(&other) && title.same(&title.clone()) && id.same(&Part::of(&again, |r| r.str("id"))));
        drop(record);
        let title = std::thread::spawn(move || title.clone()).join().unwrap();
        assert_eq!((&*title, &*id, &*none, &*body), (long, "TASK-1", "", "the text below the fields"));
        assert!(title == *long && json!({ "t": title }) == json!({ "t": long }));
    }
}
