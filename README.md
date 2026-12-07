# The Big Christmas Quiz — v0.1

An automated, browser-based family quiz for 6–10 people. Supports individual play (one phone per person) or teams (one phone per team). A laptop/TV hosts the room, and its operator can join as a player from a separate phone without seeing the answers early.

## Run on Windows

1. Extract the ZIP. Install Python 3.10 or newer from python.org if it is not installed.
2. Double-click `START_WINDOWS.bat` (or open a terminal in the extracted folder and run `py -3 server.py`). Keep the server window open.
3. Open `http://localhost:8765` in a laptop browser. Select a mode and timer, create a room and connect the laptop to the TV.
4. Connect the phones to the same trusted home Wi-Fi. Enter the **Phones** URL printed in the server window on each phone, then enter the six-digit room code and a unique name. If Windows asks about firewall access, allow only private networks. Guest Wi-Fi/client isolation may block communication.
5. Start the quiz. After everyone submits or time expires, answers and scores are revealed for eight seconds. The game advances automatically within a round; press Start next round when ready. The laptop operator can compete on a separate phone.
6. Keep the server running until the quiz ends. Stop it with Ctrl+C.

macOS/Linux: `python3 server.py` from the project folder.

## Rules

- Each correct answer earns 100 points; no speed bonus.
- Closest-wins questions award 100 points to the nearest guess; all equally close guesses receive points.
- Text answers use case/punctuation normalization and explicit accepted aliases. No AI fuzzy marking yet.
- One locked submission per scoring entry per question. No late joins after a room starts.
- Tied final scores are joint winners in this version.
- The test pack contains 15 demonstration questions, not the secret Christmas Day final quiz.

## Files

- `server.py`: standard-library HTTP server, room state, timing and server-side scoring.
- `web/`: browser client (HTML/CSS/JavaScript).
- `questions.json`: server-only question pack and answers. Never serve or publish a secret final pack in a public repository. Replace it before running the final event; restart to load changes.
- `test_quiz.py`: HTTP integration test for 10 simulated players and a timeout case.
- `ROADMAP.md`: product plan, implementation priorities and release checklist.

## Testing and limitations

Run `python -m unittest -v test_quiz.py` (or `py -3 -m unittest -v test_quiz.py` on Windows). `node --check web/app.js` is an optional JavaScript syntax check.

The server is intended for trusted local Wi-Fi only: HTTP without TLS, session tokens and rooms stored in memory, no permanent database. Refresh the same browser tab to reconnect; closing the tab or stopping the server can lose access/state. Players cannot rejoin with just a name. Do not port-forward or expose this server publicly. Real device and TV testing are outstanding. The room-code join works but there is no QR code yet. Team mode means one submission device per team, not multiple linked phones. A host device is still needed for room creation and round breaks. The current frontend expects this local server; it cannot yet be deployed on GitHub Pages alone.

## GitHub publication

The starter project is now in its own private repository, `complexdd-rgb/christmas-quiz`. Keep the FPL Draft Challenge unchanged. Do not upload final answer files to a public repository or copy secret backend credentials into the browser. GitHub Pages + a hosted backend is a separate development milestone.
