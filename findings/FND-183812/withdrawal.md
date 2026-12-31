---
id: FND-183812
reason_code: wrong-assumption
authors: [299872886]
created: "2026-12-28"
note: "Reviewers right. FND-183812 claimed (2^521-n)/n about 0.000122, about 1 in 8192 of the kept range wraps. Pinned schnorr.py lines 61-65 define P-521 order N and lines 86-92 hash three times, join, reduce mod 2^521 then mod N; 07-rules.md line 27 agrees. In fact 2^521-n is a 259-bit number, so (2^521-n)/n is about 9.6e-80, about 2^-262.5, not 2^-13: the quantified claim is wrong by about 249 bits (REV-032133, REV-032143, REV-032233 valid-narrower; REV-032134, REV-032237 invalid). Text and code agree, no discrepancy or defect remains. Withdraw wrong-assumption."
---

FND-183812 is withdrawn (wrong-assumption). Reviewers right. FND-183812 claimed (2^521-n)/n about 0.000122, about 1 in 8192 of the kept range wraps. Pinned schnorr.py lines 61-65 define P-521 order N and lines 86-92 hash three times, join, reduce mod 2^521 then mod N; 07-rules.md line 27 agrees. In fact 2^521-n is a 259-bit number, so (2^521-n)/n is about 9.6e-80, about 2^-262.5, not 2^-13: the quantified claim is wrong by about 249 bits (REV-032133, REV-032143, REV-032233 valid-narrower; REV-032134, REV-032237 invalid). Text and code agree, no discrepancy or defect remains. Withdraw wrong-assumption.
