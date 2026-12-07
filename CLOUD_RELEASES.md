# Cloud release notes

## v0.3.1 — QR joining
- Host lobby generates a QR locally, pointing at the current public website with only the room code in the URL. No session tokens in shared links or third-party QR service.
- Scanned links prefill the room code and show the join-only screen. Manual joining remains available.
- Copy join link, player count, and start disabled until at least one player joins.
- No change to the Supabase game engine.

QR library: qrcode-generator by Kazuhiko Arase, MIT, vendored from js/dist/qrcode.js (upstream Git blob df13f829bf41f36b82f0ed85751ed3b4c39cfeb8). License included alongside the source.

Manual acceptance: create a fresh room on desktop; scan QR on Android/iOS; confirm code prefilled and join; copy link and open on second phone; verify both names appear, then start and finish a test question. Test manual room-code fallback. Browser tests pending.
