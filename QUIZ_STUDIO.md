# Quiz Studio v0.4 preview

Open https://complexdd-rgb.github.io/christmas-quiz/studio.html after Pages deploys.

- Create a question with the guided form; JSON editor supports editing, deleting and reordering existing questions.
- Import an existing JSON array, review round counts and validation errors/warnings, export a pack locally.
- Supported question types: choice (including higher/lower), text, number, unique, ranked, draft and survey. Media support limited to two built-in demo pictures and two synthesised public-domain melodies. Real survey boards require genuine respondent counts, sample size and provenance; practice boards must be labelled fictional.
- Validation checks field structure, accepted answer maps and aliases, duplicate options, round grouping, and fact-check source presence. It is not a factual verification engine.
- The editor does not upload any data, store drafts automatically, or have database credentials. A separately authorised publishing step is required to load private packs into Supabase. Never commit a final answer pack to the public repository.
- If all family members are competing, don't give the final answer pack to the host. A separate contributor or assistant can privately prepare and upload it directly to the database in a later task.

Browser acceptance: add/import each type, confirm invalid maps and missing options block export, export a valid pack and re-import it; confirm no requests to the game API. Live publishing, custom media and final content remain pending.
