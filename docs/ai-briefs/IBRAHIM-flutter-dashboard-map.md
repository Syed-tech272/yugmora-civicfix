# AI BRIEF — IBRAHIM — Flutter Staff Dashboard + Hotspot Map

**Paste this whole file to Claude Code in App Studio, then say: "Build this step by step. Start with step 1."**

---

## What we're building (hackathon: CivicFix)
A city complaint app. Citizens report problems; the system auto-classifies and routes them. **Your part = the Staff Dashboard** — what city staff see: a **live list** of complaints that pops up in real time, and a **hotspot map** with a pin per complaint. This is the screen that makes judges say "whoa, it's live." 24-hour hackathon — **simple, clean, working**.

Teammates: Anas = Serverpod backend (you read his data) · Nazeer = citizen app · Syed = n8n brain. You also **own GitHub + the demo** (see end).

---

## THE DATA CONTRACT (match exactly)

A **Complaint** = { id, type, description, photoUrl?, lat, lng, area?, status, team?, createdAt, updatedAt }
- `type`: pothole / garbage / streetlight / other
- `status`: received / routed / in_progress / escalated / resolved
- `team`: Roads / Sanitation / Electricity

**Backend functions you use (from Anas's Serverpod):**
- `listComplaints()` → all complaints, newest first.
- Live updates: subscribe so a new/updated complaint appears **without refreshing** (if streaming isn't ready, poll `listComplaints()` every 3s).

---

## Step-by-step (tell the AI to do these in order)

1. **Live complaint list:**
   - A scrolling list, newest on top. Each row shows: **type icon, description, team, status, time, area**.
   - Colour the status (received = grey, routed = blue, escalated = red, resolved = green).
   - It must **update live** — a new complaint appears on top with no refresh (subscribe to Anas's stream, or poll every 3s).
2. **Hotspot map:**
   - Use the **`flutter_map` package with OpenStreetMap tiles** (FREE, no API key — do NOT use Google Maps).
   - Put a **pin for each complaint** at its lat/lng. Tapping a pin shows its type + status.
   - Bonus: colour pins by status, or cluster nearby ones ("hotspot").
3. **Simple filters** (optional, if time): filter the list by team or status.
4. **Polish:** loading state, empty state ("No complaints yet"), reconnect if the stream drops. No blank/crashing screens.

## How to connect
- Anas gives you the Serverpod client / URL. Use `client.complaint.listComplaints()` and his live stream.
- If his backend isn't ready, **mock it**: feed the list + map some fake complaints so you can build the UI, then swap in the real data.
- `flutter_map` + OpenStreetMap tile URL: `https://tile.openstreetmap.org/{z}/{x}/{y}.png` (free). Center the map on your city.

## Done when (your acceptance)
- The dashboard shows complaints and **a new one appears live** when someone reports (no refresh).
- The map shows a pin per complaint at the right spot.
- Status colours + clean empty/loading states.

---

## You ALSO own: GitHub + the demo
- **GitHub (Hour 0):** create the repo, make folders `flutter/ serverpod/ n8n/ docs/`, add a `.gitignore` (ignore `.env`, build dirs, credentials), invite everyone. Protect `main`; everyone works on `feat/*` branches and you merge their Pull Requests — **small and often**.
- **Demo (Hour 21+):** rehearse the 3-minute script (in the Excel), make synthetic demo data, and **record a backup video** in case the venue wifi dies.

## Rules
- Free only (OpenStreetMap, not Google Maps). Synthetic data only.
- Work in the `flutter/` folder on branch `feat/flutter-dashboard`.
