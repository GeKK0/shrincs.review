//! Lists of ascending numbers in little memory, for the indexes over all records.

/// Entry numbers in ascending order, each kept as its distance from the one before: seven bits a byte, the lowest first.
#[derive(Default)]
pub(crate) struct Packed {
    pub(crate) bytes: Vec<u8>,
    last: u32,
}

impl Packed {
    pub(crate) fn push(&mut self, i: u32) {
        let mut gap = i - self.last;
        self.last = i;
        while gap >= 0x80 {
            self.bytes.push(gap as u8 | 0x80);
            gap >>= 7;
        }
        self.bytes.push(gap as u8);
    }
}

pub(crate) fn unpack(bytes: &[u8]) -> Vec<u32> {
    let mut out = Vec::with_capacity(bytes.iter().filter(|b| **b < 0x80).count());
    out.extend(numbers(bytes));
    out
}

pub(crate) fn numbers(bytes: &[u8]) -> impl Iterator<Item = u32> {
    let (mut at, mut gap, mut shift) = (0, 0, 0);
    bytes.iter().filter_map(move |b| {
        gap |= u32::from(b & 0x7f) << shift;
        shift += 7;
        if *b >= 0x80 {
            return None;
        }
        at += gap;
        (gap, shift) = (0, 0);
        Some(at)
    })
}
