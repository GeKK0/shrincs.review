//! Numbers by key, made once. A map with a list of its own for each key took several times the memory of the numbers in them.
use rayon::prelude::*;

#[derive(Default)]
pub struct Lists {
    /// In order. The numbers of `keys[i]` are those from `starts[i]` to the start of the next.
    keys: Box<[u64]>,
    starts: Box<[u32]>,
    numbers: Box<[u32]>,
}

impl Lists {
    /// The numbers of a key are in ascending order, and as often as they are in `pairs`.
    pub fn of(mut pairs: Vec<(u64, u32)>) -> Lists {
        assert!(u32::try_from(pairs.len()).is_ok(), "more numbers than a start can tell");
        pairs.par_sort_unstable();
        let distinct = pairs.chunk_by(|a, b| a.0 == b.0).count();
        let (mut keys, mut starts, mut at) = (Vec::with_capacity(distinct), Vec::with_capacity(distinct), 0);
        for same in pairs.chunk_by(|a, b| a.0 == b.0) {
            keys.push(same[0].0);
            starts.push(at);
            at += same.len() as u32;
        }
        Lists { keys: keys.into(), starts: starts.into(), numbers: pairs.iter().map(|p| p.1).collect() }
    }
    pub fn get(&self, key: u64) -> &[u32] {
        let Ok(i) = self.keys.binary_search(&key) else { return &[] };
        let end = self.starts.get(i + 1).map_or(self.numbers.len(), |&n| n as usize);
        &self.numbers[self.starts[i] as usize..end]
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::collections::HashMap;

    #[test]
    fn each_key_has_the_numbers_that_a_map_has() {
        let (mut seed, mut map) = (7u64, HashMap::<u64, Vec<u32>>::new());
        let mut pairs = vec![];
        for n in 0..20_000 {
            seed = seed.wrapping_mul(6_364_136_223_846_793_005).wrapping_add(1);
            let key = if n % 50 == 0 { u64::MAX - u64::from(n % 3) } else { seed >> 50 };
            for _ in 0..=n % 2 {
                pairs.push((key, n));
                map.entry(key).or_default().push(n);
            }
        }
        pairs.reverse();
        let lists = Lists::of(pairs);
        assert!(map.iter().all(|(k, l)| lists.get(*k) == l));
        assert_eq!(lists.keys.len(), map.len());
        assert!((0..20_000).chain([u64::MAX]).filter(|k| !map.contains_key(k)).all(|k| lists.get(k).is_empty()));
        assert!(Lists::of(vec![]).get(0).is_empty());
    }
}
