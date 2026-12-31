---
id: "FND-192988"
reason_code: "wrong-assumption"
authors: [299872886]
created: "2026-12-28"
note: "Row 17 indicator 191 gives leaf_depth 64 valid=true, so no-depth-64 claim is false; residual no depths 31-33 already covered by FND-187264 and FND-187235."
---

Withdrawn by the finder (`wrong-assumption`): row 17 indicator 191 gives leaf_depth 255-191=64 with valid=true, refuting the no-depth-64 claim (tree depth in comments vs leaf depth); residual no depths 31-33 already covered by FND-187264 and FND-187235. Proof: https://github.com/shrincsnet/shrincs.review/blob/main/findings/FND-192988/finding.md Pin: src/test/data/shrincs_vectors.json lines 138-145 and src/crypto/shrincs.cpp lines 359-370.
