//! IDs that many lists name. The lists of the topics alone had 8 million copies of them (2026-12-28).
use parking_lot::RwLock;
use serde::{Serialize, Serializer};
use std::{borrow::Borrow, collections::HashSet, fmt, hash::{Hash, Hasher}, ops::Deref, sync::LazyLock};

/// A text that is in memory once and stays: 8 bytes where it is named. For IDs of records and names of their fields, not for what
/// a caller sends.
#[derive(Clone, Copy)]
pub struct Id(&'static &'static str);

impl Id {
    pub fn new(text: &str) -> Id {
        static KNOWN: LazyLock<RwLock<HashSet<Id>>> = LazyLock::new(Default::default);
        if let Some(known) = KNOWN.read().get(text) {
            return *known;
        }
        let mut all = KNOWN.write();
        if let Some(known) = all.get(text) {
            return *known;
        }
        let text: &'static str = Box::leak(Box::from(text));
        let new = Id(Box::leak(Box::new(text)));
        all.insert(new);
        new
    }
    pub fn as_str(self) -> &'static str {
        self.0
    }
}
impl Deref for Id {
    type Target = str;
    fn deref(&self) -> &str {
        self.0
    }
}
/// A map finds one by a `&str`: it is equal and hashed as its text.
impl AsRef<str> for Id {
    fn as_ref(&self) -> &str {
        self
    }
}
impl Default for Id {
    fn default() -> Id {
        Id::new("")
    }
}
impl Borrow<str> for Id {
    fn borrow(&self) -> &str {
        self.as_str()
    }
}
impl PartialEq for Id {
    fn eq(&self, o: &Id) -> bool {
        std::ptr::eq(self.0, o.0)
    }
}
impl Eq for Id {}
impl Hash for Id {
    fn hash<H: Hasher>(&self, h: &mut H) {
        self.as_str().hash(h);
    }
}
impl PartialEq<str> for Id {
    fn eq(&self, o: &str) -> bool {
        self.as_str() == o
    }
}
impl PartialEq<&str> for Id {
    fn eq(&self, o: &&str) -> bool {
        self.as_str() == *o
    }
}
impl PartialEq<String> for Id {
    fn eq(&self, o: &String) -> bool {
        self.as_str() == o
    }
}
impl From<&str> for Id {
    fn from(text: &str) -> Id {
        Id::new(text)
    }
}
impl From<Id> for serde_json::Value {
    fn from(id: Id) -> Self {
        id.as_str().into()
    }
}
impl Serialize for Id {
    fn serialize<S: Serializer>(&self, s: S) -> Result<S::Ok, S::Error> {
        s.serialize_str(self.as_str())
    }
}
impl fmt::Debug for Id {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        self.as_str().fmt(f)
    }
}
impl fmt::Display for Id {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        self.as_str().fmt(f)
    }
}
