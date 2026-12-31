---
id: "FND-351746"
reason_code: "already-known"
authors: [6526666]
created: "2026-12-30T17:51:55Z"
note: "Withdrawn by its author before any review. A second look after filing showed that the missing bound on the block count ahead of the size arithmetic in p521_ecmult_gen_compute_table is already on record: FND-129939 reports it for 32-bit size_t and FND-158931 for 16-bit size_t, and GRV-211818 already notes that the unchecked product on line 19 is covered by those two findings. This record only moves the same root cause one multiplication earlier, and neither caller in the pinned tree can pass a block count that reaches it. Nothing new is left to review."
---

Withdrawn by the finder (`already-known`).
