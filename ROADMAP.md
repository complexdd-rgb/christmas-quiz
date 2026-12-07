# Christmas Quiz — release roadmap

Goal: a dependable family quiz for Friday 25 December 2026, 6–10 people, individual/team options and an automated host who can also compete. Prioritize reliability over feature count. The dates are suggested milestones, not scheduled background work.

| Target | Milestone | Deliverable and acceptance criteria |
|---|---|---|
| 7 Dec | v0.1 local prototype (built) | Create room, join 10 clients, complete 15 questions, prevent early answer access and duplicate answers, show scores and final results. Automated API test passes. |
| 8–10 Dec | v0.2 GitHub and deployment | Separate repo; deploy a web client and isolated hosted backend. Confirm cost/quotas; test anonymous sessions, room membership, host privileges, server-only answers and scoring; prevent cross-room access. Keep LAN version as fallback. |
| 11–14 Dec | v0.3 gameplay | Add QR joining, durable reconnect, host pause/resume, tiebreaker, joker and manual marking. Add image round and unique-answer draft if core works. Verify every mode with 10 players. |
| 15–18 Dec | v0.4 Quiz Studio | Import/export structured quiz packs, validate questions/aliases, preview rounds, lock final pack. Never expose unrevealed answers to players. |
| 19–21 Dec | v0.5 content | Prepare 60–80 verified questions with a mixed difficulty, plus 10 spares. Round ideas: general, Christmas, pictures, 2026 events, music, film/TV, higher/lower, closest, draft, family. Use licensed media or host-supplied content; verify year review and family facts. |
| 22–23 Dec | release candidate | Full rehearsal on actual Wi-Fi, TV, Android and iOS; simulate network interruption, late answers, ties, server restart, invalid answers, expired sessions. Make backup answer sheets for host-only use. |
| 24 Dec | freeze | No optional feature changes. Confirm final pack and working links/backup. |

## Hosted architecture proposal (not yet implemented)

GitHub Pages frontend; separate Supabase project or other backend, with room/session authorization, questions and accepted answers in restricted storage, per-question deadline and a server-side transactional submit/score/reveal operation. Separate host controls from the player's credentials. Use server time, idempotent marking, membership checks and no browser secret keys. Verify current service limits and policies before provisioning. Use persisted room state so reconnects and restarts recover safely. Do not use the FPL or House Ranker databases for this game.

## Final event format

Prefer 8 rounds of 8–10 questions, ~60–90 minutes plus breaks. No speed-based scoring by default. One phone per player or one shared phone per team. Host operates the TV and joins from another device. Use a secret final pack that the host has not read if they want to compete fairly. Family facts and any Family Fortunes survey data must be supplied by participants or a trusted contributor; do not invent survey results. For a Pointless-style round, use a disclosed fixed rarity ranking or actual survey.

## Release gates

- 10 simultaneous clients: all answer once, no duplicate scores, no answer leakage, ties correctly handled.
- Mobile/TV readability; no reliance on colour alone; large buttons; adequate question times.
- Reconnect and loss-of-network recovery; test actual household Wi-Fi.
- Quiz pack fact-check and accepted spelling variants reviewed.
- Offline fallback and final backup ready before optional features.
