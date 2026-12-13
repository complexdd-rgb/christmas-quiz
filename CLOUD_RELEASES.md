# Cloud release notes

## 13 December 2026 — Gateway recovery hotfix
- Observed HTTP 526 from Supabase REST gateway in live logs; old handler misreported non-JSON upstream failure as invalid request.
- Edge function v4 uses a parameterized direct Postgres fallback only on 526, with TLS verification, bounded connection pool, transaction-local service_role and statement timeout. Other upstream failures are not blindly retried. No private data or credentials added to the repository.
- Restricted-role database room creation passed. New public HTTPS smoke workflow verifies demo create/join/state without disclosing session tokens. End-to-end status must be confirmed separately.

## v0.9.2 — Release reliability audit
- Protect against late network action responses after leaving a room. Recover server state after an interrupted action rather than blindly retrying a submission. Stop polling after final results. Storage failures do not block recovery.
- Prevent late host score corrections after tiebreak qualification. Added database and browser recovery regressions.
- See RELEASE_AUDIT.md for verified checks and outstanding release gates. Private content and equal scoring remain unchanged.

## v0.9.1 — Final 720p fit
- Browser measurements of v0.9 found minor vertical overshoot in the 720p lobby and round break; compact spacing corrected. Full leaderboard and honours are expandable on the television finale so the champion and podium remain the focus. Phone results remain expanded.
- Chromium layout checks now require every sampled TV stage, including the finale, to fit the viewport. No private questions or game engine changes.

## v0.9 — Alignment and usability polish
- Consistent spacing, centered question headings, equal-height answer cards with centered labels, symmetric TV metadata and a truly circular centered timer. Dedicated picture/answer layouts, three-column TV lobby, two-column round recap, tie-aware center podium and compact awards disclosure.
- Mobile preview toggle and sample scenarios for ten participants, long names, picture and numerical questions. Screen reader phase announcements replace the entire-stage live region. Focus and reconnect handling refined; private content and scoring untouched.
- Responsive layout includes small phones, 720p TV and wide screens. Physical television/audio rehearsal remains required.

## v0.8.1 — Family pack formats and commemorative results
- Private 36-question family pack revised in place (same code; prior version archived privately). Adds authentic missing headline, chronology challenge, zoomed illustration and an original synthesis of a public-domain melody. No answer bank or final clues in GitHub.
- Explicit visual question-format labels, automatic host audio attempt when sound effects are enabled (manual replay always available), and downloadable SVG commemorative card for each player or champion.
- Final factual review and TV/phone/speaker rehearsal still outstanding.

## v0.8 — Broadcast automation, competition and recovery
- Optional server-timed five-second opening and twelve-second round breaks, manual continue and pause controls. Mystery final hides standings and running totals server-side; no scoring-rule changes.
- Post-reveal aggregate answer distributions, leaderboard movement, scoring streaks, final statistics, category champions, comeback/streak awards and locally downloadable text results. Host can remove a lobby player and correct the current question award while paused at its reveal or break; changes are audited.
- Animated round cards, circular countdown, staggered podium and confetti, optional local English speech synthesis and audio test via the sound/voice toggles. No remote voice service required. Reduced motion respected.
- Visible connection status, eight-second request timeout, immediate retry on network return/visible tab, best-effort screen wake lock; same-device session recovery retained. Standalone downloadable 15-question emergency demo supports manual scoring offline. No final answers in public files.
- SQL tests pass. Real-browser timing, sound, screen wake and physical-device rehearsal still required.

## v0.5 — Show edition
- Premium evergreen, champagne-gold and burgundy visual system; TV-first typography, lettered answer cards, live lobby, visual answer-lock count, interpolated countdown and urgent styling, highlighted answers, next-round and final podium screens.
- Optional original host-only sound cues (off until clicked); no countdown sounds on music questions. Reduced-motion support and mobile responsive styling.
- Offline sample preview (`?preview=1`) cycles lobby, question, reveal, round break and final without real answers or backend calls. Private pack setup defaults to 30s/12s and joker off.
- Supabase rules and private packs unchanged. Physical-device visual/audio rehearsal remains required.

## v0.4.1 — Private publishing and media
- Admin-only database publisher validates question structure, rejects malformed maps and survey counts, generates a random access code stored as a hash, and supports a pack-specific secret tiebreaker.
- Private packs may include small validated SVG illustrations and public-domain melody note sequences. Only the current clue is sent to a game client. No final media or answer pack needs to be committed to GitHub.
- Studio JSON import/export accepts the new fields; guided arbitrary-media upload is not implemented. Final pack still requires editorial review and device testing.

## v0.4 — Configurable games and private pack access
- Demo round picker, optional joker and tiebreaker, configurable answer reveal time. Private packs open using a 128-bit random code; the database stores its SHA-256 digest and never sends the pack answers or code to game clients. Pack provisioning remains a separate admin-only operation, not a public Studio upload.
- Host view, fullscreen button, question progress, round numbers, next-round preview, tie-aware leaderboard and podium. Earlier demo packs still available.
- SQL integration tests passed for private pack access and game settings. Real-device presentation and private-pack creation workflow require rehearsal.

## v0.3.5 — Music and survey rounds
- Full variety demo has 27 questions; earlier packs remain selectable.
- Two original, browser-synthesised excerpts of public-domain melodies (Jingle Bells, 1857; Silent Night, 1818). No commercial recordings, autoplay or external media service. Playback is initiated by a user and stops when the question changes or game pauses.
- Survey scoring converts an accepted answer's respondent count to a percentage of the sample, rounded to points. Example board is explicitly fictional. Actual Family Fortunes packs require genuine survey provenance.
- Quiz Studio supports survey counts, aliases and sample-size validation; supports two demo audio clues and two demo flags. Final publication and arbitrary media upload not implemented.
- Music melody references: https://playinstrumentsonline.com/songs/jingle-bells and https://playinstrumentsonline.com/songs/silent-night (public-domain tunes, newly synthesised here).
- Music metadata and survey scoring/secrecy tests passed; actual audio playback, browser/device rehearsal pending.

## v0.3.4 — True turn-based draft and picture clues
- 24-question expanded demo selectable; 15- and 20-question packs remain available.
- Draft rounds rotate starting order, give each participant a timed turn, reject claimed answers (including aliases), and reveal individual scores after all picks or timeouts. Previous picks visible, not correctness until reveal.
- Two original SVG flag-identification clues. No external image service.
- Unrevealed payload uses an explicit allowlist, so additional private metadata will not be transmitted to players.
- Database draft tests and old-pack regression tests passed. Browser and actual-phone checks pending.

## v0.3.3 — Advanced demo and game controls
- New 20-question advanced demo, classic 15-question pack remains selectable.
- Host-only pause/resume for question and reveal timers; answers locked during pause.
- Same-device saved session recovery via localStorage; explicit forget option. Room expiry remains 24 hours. No cross-device recovery yet.
- One double-points joker per player/team, activated before submitting on the first question of a round; applies to the whole round.
- Conditional closest-number tiebreaker for tied leaders only; one extra point to nearest, joint winners if equally close or nobody answers.
- Unique-answer round: valid answers selected by exactly one player earn 100. Duplicate normalized answers score zero. This is a simultaneous draft-inspired mode, not a turn-based draft.
- Rare-answer round: fixed editorial point weights (not survey statistics). Two emoji film puzzles. Real photo/audio and actual surveys not added yet.
- Database regression and advanced rollback tests passed. Website/browser and actual-device validation outstanding.
- Backend migration recorded in supabase/advanced_gameplay_v03.sql. Gateway version 2. Demo answers only in repo; final pack must stay private.

## v0.3.1 — QR joining
- Host lobby generates a QR locally, pointing at the current public website with only the room code in the URL. No session tokens in shared links or third-party QR service.
- Scanned links prefill the room code and show the join-only screen. Manual joining remains available.
- Copy join link, player count, and start disabled until at least one player joins.
- No change to the Supabase game engine.

QR library: qrcode-generator by Kazuhiko Arase, MIT, vendored from js/dist/qrcode.js (upstream Git blob df13f829bf41f36b82f0ed85751ed3b4c39cfeb8). License included alongside the source.

Manual acceptance: create a fresh room on desktop; scan QR on Android/iOS; confirm code prefilled and join; copy link and open on second phone; verify both names appear, then start and finish a test question. Test manual room-code fallback. Browser tests pending.
