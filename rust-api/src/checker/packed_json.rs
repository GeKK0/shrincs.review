//! The front matter and the body of a record in one block of memory.
//!
//! `serde_json::Value` takes 72 bytes, and a field of an object 104 and its name: the records of one content took 5.3 GB, half of it
//! for these places and not for what is in them (2026-12-28). Here a value takes 16 bytes and a field 24, names are there once,
//! and the values and texts of a record lie side by side. A `&Json` is read as a `&Value` is.
use crate::checker::{interned::Id, shelf::Shelf};
use serde::{Deserialize, Deserializer, Serialize, Serializer, ser::{SerializeMap, SerializeSeq}};
use serde_json::{Number, Value};
use std::{fmt, marker::PhantomData, mem::{align_of, size_of}, ops::{Deref, Index}, ptr::NonNull, sync::Arc};

#[derive(Clone, Copy, PartialEq, Eq)]
#[repr(u8)]
enum Kind {
    Null,
    False,
    True,
    /// `bits` is the number.
    Unsigned,
    Negative,
    Float,
    /// `bits` is where the first of `len` bytes, values or fields is.
    Text,
    List,
    Fields,
}

/// A value within a block. It is never copied out of it, so a reference to one is a borrow of its `Packed`.
#[repr(C)]
pub struct Json {
    bits: u64,
    len: u32,
    kind: Kind,
}

/// A field of an object.
#[repr(C)]
pub struct Field {
    /// In memory once: the schemas and the merged records decide which names there are.
    name: Id,
    value: Json,
}

/// The fields of an object, in the order of the file.
#[derive(Clone, Copy)]
pub struct Fields<'a> {
    list: &'a [Field],
    /// The places of the fields in the order of their names, for an object with more than `FEW`: a pin has thousands of paths.
    by_name: &'a [u32],
}

/// Up to so many fields are compared one after the other.
const FEW: usize = 24;
/// Words for the places in the order of names.
const fn order_words(fields: usize) -> usize {
    if fields > FEW { fields.div_ceil(2) } else { 0 }
}

static NULL: Json = Json { bits: 0, len: 0, kind: Kind::Null };

impl Json {
    /// # Safety
    /// `T` is what `kind` says `bits` points to.
    unsafe fn items<T>(&self) -> &[T] {
        // SAFETY: `Writer` wrote `len` of them there, aligned, before the value; they live and stay the same as long as the block.
        unsafe { std::slice::from_raw_parts(self.bits as usize as *const T, self.len as usize) }
    }
    pub fn as_str(&self) -> Option<&str> {
        // SAFETY: the bytes of a `str`.
        (self.kind == Kind::Text).then(|| unsafe { std::str::from_utf8_unchecked(self.items::<u8>()) })
    }
    pub fn as_array(&self) -> Option<&[Json]> {
        // SAFETY: a list has values.
        (self.kind == Kind::List).then(|| unsafe { self.items::<Json>() })
    }
    pub fn as_object(&self) -> Option<Fields<'_>> {
        if self.kind != Kind::Fields {
            return None;
        }
        let len = self.len as usize;
        // SAFETY: an object has fields, and `Writer` wrote as many places behind them when there are more than `FEW`.
        unsafe {
            let list = self.items::<Field>();
            let by_name = if len > FEW { std::slice::from_raw_parts((self.bits as usize as *const Field).add(len).cast::<u32>(), len) } else { &[] };
            Some(Fields { list, by_name })
        }
    }
    fn numeral(&self) -> Option<Number> {
        match self.kind {
            Kind::Unsigned => Some(self.bits.into()),
            Kind::Negative => Some(self.bits.cast_signed().into()),
            Kind::Float => Number::from_f64(f64::from_bits(self.bits)),
            _ => None,
        }
    }
    pub fn as_i64(&self) -> Option<i64> {
        self.numeral()?.as_i64()
    }
    pub fn as_u64(&self) -> Option<u64> {
        self.numeral()?.as_u64()
    }
    pub fn as_f64(&self) -> Option<f64> {
        self.numeral()?.as_f64()
    }
    pub fn is_i64(&self) -> bool {
        self.numeral().is_some_and(|n| n.is_i64())
    }
    pub fn is_u64(&self) -> bool {
        self.kind == Kind::Unsigned
    }
    pub fn as_bool(&self) -> Option<bool> {
        match self.kind { Kind::True => Some(true), Kind::False => Some(false), _ => None }
    }
    pub fn is_null(&self) -> bool {
        self.kind == Kind::Null
    }
    pub fn is_string(&self) -> bool {
        self.kind == Kind::Text
    }
    pub fn is_array(&self) -> bool {
        self.kind == Kind::List
    }
    pub fn is_object(&self) -> bool {
        self.kind == Kind::Fields
    }
    pub fn is_number(&self) -> bool {
        matches!(self.kind, Kind::Unsigned | Kind::Negative | Kind::Float)
    }
    pub fn is_boolean(&self) -> bool {
        matches!(self.kind, Kind::True | Kind::False)
    }
    pub fn get<I: Place>(&self, at: I) -> Option<&Json> {
        at.of(self)
    }
    /// `Value::pointer`
    pub fn pointer(&self, path: &str) -> Option<&Json> {
        if path.is_empty() {
            return Some(self);
        }
        path.strip_prefix('/')?.split('/').map(|p| p.replace("~1", "/").replace("~0", "~")).try_fold(self, |v, p| match v.kind {
            Kind::Fields => v.get(p.as_str()),
            Kind::List if !p.starts_with('+') && (p == "0" || !p.starts_with('0')) => v.get(p.parse::<usize>().ok()?),
            _ => None,
        })
    }
    /// Equal with the same order of fields: some records are hashed as they are written.
    pub fn same(&self, o: &Value) -> bool {
        match o {
            Value::Array(l) => self.as_array().is_some_and(|a| a.len() == l.len() && a.iter().zip(l).all(|(a, b)| a.same(b))),
            Value::Object(m) => self.as_object().is_some_and(|a| a.len() == m.len() && a.iter().zip(m).all(|((k, v), (l, w))| k == l && v.same(w))),
            _ => self == o,
        }
    }
    pub fn to_value(&self) -> Value {
        match self.kind {
            Kind::Null => Value::Null,
            Kind::True | Kind::False => Value::Bool(self.kind == Kind::True),
            Kind::Unsigned | Kind::Negative | Kind::Float => self.numeral().map_or(Value::Null, Value::Number),
            Kind::Text => Value::String(self.as_str().unwrap_or_default().to_owned()),
            Kind::List => Value::Array(self.as_array().unwrap_or_default().iter().map(Json::to_value).collect()),
            Kind::Fields => Value::Object(self.as_object().map(|f| f.to_object()).unwrap_or_default()),
        }
    }
}

/// What the rules of JavaScript in `crate::js` read: a `Value` or a `Json`.
pub trait AnyJson {
    /// What a list and an object have in them.
    type Item: AnyJson;
    fn view(&self) -> View<'_, Self::Item>;
    /// The fields of an object, in order.
    fn each_field<'a>(&'a self, f: &mut dyn FnMut(&'a str, &'a Self::Item));
    /// A field of an object.
    fn field(&self, key: &str) -> Option<&Self::Item>;
    fn text(&self) -> Option<&str> {
        match self.view() { View::Text(s) => Some(s), _ => None }
    }
    fn list(&self) -> Option<&[Self::Item]> {
        match self.view() { View::List(l) => Some(l), _ => None }
    }
    fn number(&self) -> Option<f64> {
        match self.view() { View::Number(n) => n.as_f64(), _ => None }
    }
    fn has_fields(&self) -> bool {
        matches!(self.view(), View::Fields)
    }
    fn copy(&self) -> Value;
}
pub enum View<'a, V> {
    Null,
    Bool(bool),
    Number(Number),
    Text(&'a str),
    List(&'a [V]),
    Fields,
}
impl AnyJson for Value {
    type Item = Value;
    fn view(&self) -> View<'_, Value> {
        match self {
            Value::Null => View::Null,
            Value::Bool(b) => View::Bool(*b),
            Value::Number(n) => View::Number(n.clone()),
            Value::String(s) => View::Text(s),
            Value::Array(l) => View::List(l),
            Value::Object(_) => View::Fields,
        }
    }
    fn each_field<'a>(&'a self, f: &mut dyn FnMut(&'a str, &'a Value)) {
        self.as_object().into_iter().flatten().for_each(|(k, v)| f(k, v));
    }
    fn field(&self, key: &str) -> Option<&Value> {
        self.get(key)
    }
    fn copy(&self) -> Value {
        self.clone()
    }
}
impl AnyJson for Json {
    type Item = Json;
    fn view(&self) -> View<'_, Json> {
        match self.kind {
            Kind::Null => View::Null,
            Kind::True | Kind::False => View::Bool(self.kind == Kind::True),
            Kind::Unsigned | Kind::Negative | Kind::Float => self.numeral().map_or(View::Null, View::Number),
            Kind::Text => View::Text(self.as_str().unwrap_or_default()),
            Kind::List => View::List(self.as_array().unwrap_or_default()),
            Kind::Fields => View::Fields,
        }
    }
    fn each_field<'a>(&'a self, f: &mut dyn FnMut(&'a str, &'a Json)) {
        self.as_object().into_iter().flatten().for_each(|(k, v)| f(k, v));
    }
    fn field(&self, key: &str) -> Option<&Json> {
        self.get(key)
    }
    fn copy(&self) -> Value {
        self.to_value()
    }
}

impl AnyJson for Packed {
    type Item = Json;
    fn view(&self) -> View<'_, Json> {
        (**self).view()
    }
    fn each_field<'a>(&'a self, f: &mut dyn FnMut(&'a str, &'a Json)) {
        (**self).each_field(f);
    }
    fn field(&self, key: &str) -> Option<&Json> {
        (**self).field(key)
    }
    fn copy(&self) -> Value {
        (**self).copy()
    }
}
impl<V: AnyJson> AnyJson for &V {
    type Item = V::Item;
    fn view(&self) -> View<'_, V::Item> {
        (**self).view()
    }
    fn each_field<'a>(&'a self, f: &mut dyn FnMut(&'a str, &'a V::Item)) {
        (**self).each_field(f);
    }
    fn field(&self, key: &str) -> Option<&V::Item> {
        (**self).field(key)
    }
    fn copy(&self) -> Value {
        (**self).copy()
    }
}

/// What `Json::get` takes: the name of a field or the place in a list.
pub trait Place {
    fn of(self, v: &Json) -> Option<&Json>;
}
impl Place for &str {
    fn of(self, v: &Json) -> Option<&Json> {
        v.as_object()?.get(self)
    }
}
impl Place for &String {
    fn of(self, v: &Json) -> Option<&Json> {
        v.as_object()?.get(self)
    }
}
impl Place for usize {
    fn of(self, v: &Json) -> Option<&Json> {
        v.as_array()?.get(self)
    }
}

impl<I: Place> Index<I> for Json {
    type Output = Json;
    /// Null when there is none, as for a `&Value`.
    fn index(&self, at: I) -> &Json {
        at.of(self).unwrap_or(&NULL)
    }
}

impl<'a> Fields<'a> {
    pub fn get(self, key: &str) -> Option<&'a Json> {
        if self.by_name.is_empty() {
            return self.list.iter().find(|f| *f.name == *key).map(|f| &f.value);
        }
        let at = self.by_name.binary_search_by(|&i| (*self.list[i as usize].name).cmp(key)).ok()?;
        Some(&self.list[self.by_name[at] as usize].value)
    }
    pub fn contains_key(self, key: &str) -> bool {
        self.get(key).is_some()
    }
    pub fn iter(self) -> impl DoubleEndedIterator<Item = (&'static str, &'a Json)> + ExactSizeIterator + Clone {
        self.list.iter().map(|f| (f.name.as_str(), &f.value))
    }
    pub fn keys(self) -> impl DoubleEndedIterator<Item = &'static str> + ExactSizeIterator + Clone {
        self.list.iter().map(|f| f.name.as_str())
    }
    pub fn values(self) -> impl DoubleEndedIterator<Item = &'a Json> + ExactSizeIterator + Clone {
        self.list.iter().map(|f| &f.value)
    }
    pub fn len(self) -> usize {
        self.list.len()
    }
    pub fn is_empty(self) -> bool {
        self.list.is_empty()
    }
    pub fn to_object(self) -> crate::util::Object {
        self.iter().map(|(k, v)| (k.to_owned(), v.to_value())).collect()
    }
}
impl<'a> IntoIterator for Fields<'a> {
    type Item = (&'static str, &'a Json);
    type IntoIter = std::iter::Map<std::slice::Iter<'a, Field>, fn(&'a Field) -> (&'static str, &'a Json)>;
    fn into_iter(self) -> Self::IntoIter {
        self.list.iter().map(|f| (f.name.as_str(), &f.value))
    }
}

impl PartialEq for Json {
    /// As `Value` compares: the order of fields does not count.
    fn eq(&self, o: &Json) -> bool {
        match self.kind {
            Kind::Text => self.as_str() == o.as_str(),
            Kind::List => self.as_array() == o.as_array(),
            Kind::Fields => match (self.as_object(), o.as_object()) {
                (Some(a), Some(b)) => a.len() == b.len() && a.iter().all(|(k, v)| b.get(k) == Some(v)),
                _ => false,
            },
            Kind::Float => o.kind == Kind::Float && f64::from_bits(self.bits) == f64::from_bits(o.bits),
            kind => kind == o.kind && self.bits == o.bits,
        }
    }
}
impl PartialEq<Value> for Json {
    fn eq(&self, o: &Value) -> bool {
        match o {
            Value::Null => self.is_null(),
            Value::Bool(b) => self.as_bool() == Some(*b),
            Value::Number(n) => self.numeral().as_ref() == Some(n),
            Value::String(s) => self.as_str() == Some(s),
            Value::Array(l) => self.as_array().is_some_and(|a| a.len() == l.len() && a.iter().zip(l).all(|(a, b)| a == b)),
            Value::Object(m) => self.as_object().is_some_and(|a| a.len() == m.len() && a.iter().all(|(k, v)| m.get(k).is_some_and(|o| v == o))),
        }
    }
}
impl PartialEq<Json> for Value {
    fn eq(&self, o: &Json) -> bool {
        o == self
    }
}
impl PartialEq<str> for Json {
    fn eq(&self, o: &str) -> bool {
        self.as_str() == Some(o)
    }
}
impl PartialEq<&str> for Json {
    fn eq(&self, o: &&str) -> bool {
        self.as_str() == Some(o)
    }
}

impl Serialize for Json {
    fn serialize<S: Serializer>(&self, s: S) -> Result<S::Ok, S::Error> {
        match self.kind {
            Kind::Null => s.serialize_unit(),
            Kind::True | Kind::False => s.serialize_bool(self.kind == Kind::True),
            Kind::Unsigned => s.serialize_u64(self.bits),
            Kind::Negative => s.serialize_i64(self.bits.cast_signed()),
            Kind::Float => s.serialize_f64(f64::from_bits(self.bits)),
            Kind::Text => s.serialize_str(self.as_str().unwrap_or_default()),
            Kind::List => {
                let l = self.as_array().unwrap_or_default();
                let mut out = s.serialize_seq(Some(l.len()))?;
                l.iter().try_for_each(|v| out.serialize_element(v))?;
                out.end()
            }
            Kind::Fields => match self.as_object() { Some(f) => f.serialize(s), None => s.serialize_unit() },
        }
    }
}
impl Serialize for Fields<'_> {
    fn serialize<S: Serializer>(&self, s: S) -> Result<S::Ok, S::Error> {
        let mut out = s.serialize_map(Some(self.len()))?;
        self.iter().try_for_each(|(k, v)| out.serialize_entry(k, v))?;
        out.end()
    }
}
impl fmt::Debug for Json {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        self.to_value().fmt(f)
    }
}
impl fmt::Display for Json {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        self.to_value().fmt(f)
    }
}

/// A value and all that is in it, in one block of memory.
pub struct Packed {
    root: Json,
    /// `size` 8-byte words, or none. A raw place, because `root` points into it: a `Box` that is moved would claim it alone.
    block: NonNull<u64>,
    size: usize,
    /// Whose memory the block is, when it is not a box of its own.
    shelf: Option<Arc<Shelf>>,
    owned: PhantomData<Box<[u64]>>,
}

// SAFETY: the block belongs to this value alone and nothing changes it.
unsafe impl Send for Packed {}
// SAFETY: as above; `Json` has no cell.
unsafe impl Sync for Packed {}

impl Drop for Packed {
    fn drop(&mut self) {
        if self.shelf.is_none() {
            // SAFETY: `on` took it from such a box, and no `Json` outlives the borrow of `self`.
            drop(unsafe { Box::from_raw(std::ptr::slice_from_raw_parts_mut(self.block.as_ptr(), self.size)) });
        }
    }
}

const WORD: usize = size_of::<u64>();
const _: () = assert!(size_of::<Json>() == 16 && size_of::<Field>() == 24 && align_of::<Json>() == WORD && align_of::<Field>() == WORD && size_of::<usize>() == WORD);

/// Words for the values and bytes for the texts below `v`.
fn measure(v: &Value, words: &mut usize, bytes: &mut usize) {
    match v {
        Value::String(s) => *bytes += s.len(),
        Value::Array(l) => {
            *words += l.len() * (size_of::<Json>() / WORD);
            l.iter().for_each(|v| measure(v, words, bytes));
        }
        Value::Object(m) => {
            *words += m.len() * (size_of::<Field>() / WORD) + order_words(m.len());
            m.values().for_each(|v| measure(v, words, bytes));
        }
        _ => {}
    }
}

/// Fills a block: values from its start, texts behind all values.
struct Writer {
    values: *mut u64,
    texts: *mut u8,
}

impl Writer {
    /// # Safety
    /// `measure` counted `v`, and the block has what is left of that count.
    unsafe fn put(&mut self, v: &Value) -> Json {
        let len = |n: usize| u32::try_from(n).expect("a record of more than 4 GB");
        let of = |kind, bits| Json { bits, len: 0, kind };
        match v {
            Value::Null => of(Kind::Null, 0),
            Value::Bool(b) => of(if *b { Kind::True } else { Kind::False }, 0),
            Value::Number(n) => match (n.as_u64(), n.as_i64()) {
                (Some(n), _) => of(Kind::Unsigned, n),
                (None, Some(n)) => of(Kind::Negative, n.cast_unsigned()),
                (None, None) => of(Kind::Float, n.as_f64().unwrap_or_default().to_bits()),
            },
            Value::String(s) => {
                let at = self.texts;
                // SAFETY: `measure` counted these bytes.
                unsafe {
                    std::ptr::copy_nonoverlapping(s.as_ptr(), at, s.len());
                    self.texts = at.add(s.len());
                }
                Json { bits: at.expose_provenance() as u64, len: len(s.len()), kind: Kind::Text }
            }
            Value::Array(l) => {
                let at = self.values.cast::<Json>();
                // SAFETY: `measure` counted these places, and `u64` is aligned as `Json` is.
                unsafe {
                    self.values = at.add(l.len()).cast();
                    for (i, v) in l.iter().enumerate() {
                        let v = self.put(v);
                        at.add(i).write(v);
                    }
                }
                Json { bits: at.expose_provenance() as u64, len: len(l.len()), kind: Kind::List }
            }
            Value::Object(m) => {
                let at = self.values.cast::<Field>();
                // SAFETY: as for a list.
                unsafe {
                    let order = at.add(m.len()).cast::<u32>();
                    self.values = at.add(m.len()).cast::<u64>().add(order_words(m.len()));
                    for (i, (k, v)) in m.iter().enumerate() {
                        let field = Field { name: Id::new(k), value: self.put(v) };
                        at.add(i).write(field);
                    }
                    if m.len() > FEW {
                        let mut names: Vec<(&String, u32)> = m.keys().zip(0..).collect();
                        names.sort_unstable();
                        names.iter().enumerate().for_each(|(i, (_, place))| order.add(i).write(*place));
                    }
                }
                Json { bits: at.expose_provenance() as u64, len: len(m.len()), kind: Kind::Fields }
            }
        }
    }
}

impl Packed {
    pub fn new(v: &Value) -> Packed {
        Packed::on(v, None)
    }
    /// With the block on `shelf`, if there is one with room.
    pub fn on(v: &Value, shelf: Option<&Arc<Shelf>>) -> Packed {
        let (mut words, mut bytes) = (0, 0);
        measure(v, &mut words, &mut bytes);
        let size = words + bytes.div_ceil(WORD);
        let taken = shelf.and_then(|s| Some((s.take(size)?.as_ptr(), Arc::clone(s))));
        let (block, shelf) = match taken {
            Some((block, shelf)) => (block, Some(shelf)),
            None => (Box::into_raw(vec![0u64; size].into_boxed_slice()).cast::<u64>(), None),
        };
        // SAFETY: the block has `words` for values and `bytes` behind them, as counted. Neither a box nor a shelf is ever null.
        unsafe {
            let root = Writer { values: block, texts: block.add(words).cast() }.put(v);
            Packed { root, block: NonNull::new_unchecked(block), size, shelf, owned: PhantomData }
        }
    }
}

impl Deref for Packed {
    type Target = Json;
    fn deref(&self) -> &Json {
        &self.root
    }
}
impl Clone for Packed {
    fn clone(&self) -> Packed {
        Packed::new(&self.to_value())
    }
}
impl From<Value> for Packed {
    fn from(v: Value) -> Packed {
        Packed::new(&v)
    }
}
impl From<crate::util::Object> for Packed {
    fn from(o: crate::util::Object) -> Packed {
        Packed::new(&Value::Object(o))
    }
}
impl Default for Packed {
    fn default() -> Packed {
        Packed::new(&Value::Null)
    }
}

/// The text of a record below its front matter.
#[derive(Clone, Default)]
pub struct Body {
    text: Packed,
    /// SHA-256 of the file that the record was read from.
    file: Option<[u8; 32]>,
}

impl Body {
    pub fn on(text: String, shelf: Option<&Arc<Shelf>>) -> Body {
        Body { text: Packed::on(&Value::String(text), shelf), file: None }
    }
    pub fn of_file(self, hash: [u8; 32]) -> Body {
        Body { file: Some(hash), ..self }
    }
    /// Whether the record was read from a file with these bytes.
    pub fn is_of(&self, hash: &[u8; 32]) -> bool {
        self.file.as_ref() == Some(hash)
    }
}
impl Body {
    pub fn as_str(&self) -> &str {
        self
    }
}
impl Deref for Body {
    type Target = str;
    fn deref(&self) -> &str {
        self.text.as_str().unwrap_or_default()
    }
}
impl From<String> for Body {
    fn from(text: String) -> Body {
        Body::on(text, None)
    }
}
impl From<&str> for Body {
    fn from(text: &str) -> Body {
        text.to_owned().into()
    }
}
impl PartialEq<str> for Body {
    fn eq(&self, o: &str) -> bool {
        **self == *o
    }
}
impl fmt::Debug for Body {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        (**self).fmt(f)
    }
}
impl fmt::Display for Body {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        (**self).fmt(f)
    }
}
impl Serialize for Body {
    fn serialize<S: Serializer>(&self, s: S) -> Result<S::Ok, S::Error> {
        s.serialize_str(self)
    }
}
impl<'de> Deserialize<'de> for Body {
    fn deserialize<D: Deserializer<'de>>(d: D) -> Result<Body, D::Error> {
        String::deserialize(d).map(Body::from)
    }
}
impl PartialEq for Packed {
    fn eq(&self, o: &Packed) -> bool {
        **self == **o
    }
}
impl Serialize for Packed {
    fn serialize<S: Serializer>(&self, s: S) -> Result<S::Ok, S::Error> {
        (**self).serialize(s)
    }
}
impl<'de> Deserialize<'de> for Packed {
    fn deserialize<D: Deserializer<'de>>(d: D) -> Result<Packed, D::Error> {
        Value::deserialize(d).map(Packed::from)
    }
}
impl fmt::Debug for Packed {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        (**self).fmt(f)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::js;
    use serde_json::json;

    fn check(v: &Value) {
        let p = Packed::new(v);
        let back = p.to_value();
        assert_eq!(&back, v);
        // `==` leaves the order of fields out, the text does not.
        assert_eq!(js::stringify(&back), js::stringify(v));
        assert_eq!(js::stringify(&p), js::stringify(v));
        assert_eq!(serde_json::to_string(&p).unwrap(), serde_json::to_string(v).unwrap());
        assert!(p.same(v) && *p == *v && p == Packed::new(v) && p.clone().same(v));
        same_reads(&p, v);
    }
    /// Each value is read in the same way in both forms.
    fn same_reads(p: &Json, v: &Value) {
        assert_eq!((p.as_str(), p.as_bool(), p.as_i64(), p.as_u64(), p.as_f64()), (v.as_str(), v.as_bool(), v.as_i64(), v.as_u64(), v.as_f64()));
        assert_eq!((p.is_null(), p.is_boolean(), p.is_number(), p.is_i64(), p.is_u64()), (v.is_null(), v.is_boolean(), v.is_number(), v.is_i64(), v.is_u64()));
        assert_eq!((p.is_string(), p.is_array(), p.is_object()), (v.is_string(), v.is_array(), v.is_object()));
        assert_eq!((js::truthy(Some(p)), js::string_of(Some(p)), js::text_of(Some(p))), (js::truthy(Some(v)), js::string_of(Some(v)), js::text_of(Some(v))));
        assert_eq!((p.as_array().map(<[Json]>::len), p.as_object().map(Fields::len)), (v.as_array().map(Vec::len), v.as_object().map(|m| m.len())));
        for (i, w) in v.as_array().into_iter().flatten().enumerate() {
            same_reads(&p[i], w);
        }
        for (k, w) in v.as_object().into_iter().flatten() {
            same_reads(p.get(k).unwrap(), w);
            assert!(p.get(format!("{k} ").as_str()).is_none());
        }
    }

    #[test]
    fn a_packed_value_is_the_same_value() {
        for v in [
            json!(null), json!(true), json!(""), json!([]), json!({}), json!([[], {}, [[""]]]), json!(0), json!(-0.0), json!(1.0), json!(-1), json!(i64::MIN), json!(u64::MAX), json!(1e300),
            json!({ "z": 1, "a": [true, 2.5, null, "\u{1f600} \0"], "": { "z": "", "\u{e9}": false } }),
        ] {
            check(&v);
        }
        for n in [FEW - 1, FEW, FEW + 1, FEW + 2, 1000] {
            check(&Value::Object((0..n).rev().map(|i| (format!("path/{}", i * 7919 % 1009), json!({ "n": i }))).collect()));
        }
    }

    #[test]
    fn the_order_of_fields_counts_only_for_same() {
        let (a, b) = (json!({ "a": 1, "b": [2] }), json!({ "b": [2], "a": 1 }));
        let p = Packed::new(&a);
        assert!(p.same(&a) && !p.same(&b) && *p == b && p == Packed::new(&b));
        assert!(*p != json!({ "a": 1, "b": [2], "c": null }) && *p != json!({ "a": 1.0, "b": [2] }) && !p.same(&json!({ "a": 1.0, "b": [2] })));
    }

    #[test]
    fn a_pointer_reads_as_in_a_value() {
        let v = json!({ "a/b": [{ "~": 1 }, 2], "0": "zero" });
        let p = Packed::new(&v);
        for path in ["", "/a~1b/0/~0", "/a~1b/1", "/a~1b/01", "/a~1b/+1", "/a~1b/2", "/0", "0", "/x", "/0/0"] {
            assert_eq!(p.pointer(path).map(Json::to_value).as_ref(), v.pointer(path), "{path}");
        }
        assert!(p["a/b"][7]["x"].is_null());
    }

    /// The records of the checkout that `SHRINCS_RECORDS` names, or of the fixture.
    #[test]
    fn every_record_is_the_same_packed() {
        let root = std::env::var("SHRINCS_RECORDS").map_or_else(|_| std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("tests"), Into::into);
        let (mut dirs, mut files) = (vec![root], 0);
        while let Some(dir) = dirs.pop() {
            for e in std::fs::read_dir(&dir).unwrap().flatten() {
                let (path, kind) = (e.path(), e.file_type().unwrap());
                if kind.is_dir() {
                    dirs.push(path);
                } else if path.extension().is_some_and(|x| x == "md") && let Ok((v, _)) = crate::checker::frontmatter::parse_front_matter(&js::from_utf8(&std::fs::read(&path).unwrap()), "x") {
                    check(&v);
                    files += 1;
                }
            }
        }
        assert!(files > 0);
        println!("{files} records");
    }
}
