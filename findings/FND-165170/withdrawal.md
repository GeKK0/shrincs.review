---
id: "FND-165170"
reason_code: "bounded-not-defect"
authors: [299872886]
created: "2026-12-27"
note: "SHA-1 seed collision alone cannot give two P-521 seeds; bounded correct behavior, not a defect."
---

Withdrawn by the finder (`bounded-not-defect`): SHA-1 seed collision alone cannot give two P-521 seeds; bounded correct behavior, not a defect. Proof: https://github.com/shrincsnet/shrincs.review/blob/main/findings/FND-165170/finding.md Pin: src/crypto/p521.cpp lines 94-112.
