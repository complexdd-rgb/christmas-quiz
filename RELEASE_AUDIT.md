# Release audit — 7 December 2026

- v0.9.1 Pages deployment and 64-screen Chromium checks passed. Ten existing rollback-only database regressions rerun successfully, including the 36-question family game with ten simulated contestants and 360 submissions.
- Supabase security advisor: two expected informational private-table RLS notices, no warnings/errors. Performance advisor: no findings.
- Corrected late score adjustment after tiebreaker qualification; a new rollback-only regression passed. Host can still correct the last answer during its paused reveal, before qualification.
- v0.9.2 guards delayed action responses after leaving/switching a session, retries state after an interrupted action instead of resending the answer, stops finished-room polling, and tolerates storage write failures. Added mocked Chromium recovery test. Deployment and new browser test status must be checked separately.
- Private question pack remains 36 questions across six rounds with source metadata on every question; twelve private reserve candidates (two per category) stored separately. No answer or access code belongs in GitHub.
- Targeted source rechecks carried out; full end-of-year editorial review, physical devices, audio, internet-loss rehearsal and actual simultaneous HTTPS load testing remain outstanding. No speed bonus added.
