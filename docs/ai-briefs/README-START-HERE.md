# CivicFix — START HERE (team)

Each person opens **their own file** and pastes it into **their Claude Code** (in App Studio for the Flutter/Serverpod people; a browser chat for Syed's n8n). Then say: *"Build this step by step."*

| Person | Your file | Where you work |
|---|---|---|
| **Syed** | `SYED-n8n-workflow.md` | n8n (browser) — the brain |
| **Anas** | `ANAS-serverpod-backend.md` | App Studio — Serverpod/Dart |
| **Nazeer** | `NAZEER-flutter-citizen-app.md` | App Studio — Flutter |
| **Ibrahim** | `IBRAHIM-flutter-dashboard-map.md` | App Studio — Flutter + owns GitHub/demo |

## The ONE thing everyone must agree on first (Hour 0, 15 minutes)
The **Complaint** shape — if everyone uses these exact names, the parts snap together:

```
Complaint = {
  id, type, description, photoUrl?, lat, lng, area?, status, team?, createdAt, updatedAt
}
type   = pothole | garbage | streetlight | other
status = received | routed | in_progress | escalated | resolved
team   = Roads | Sanitation | Electricity
```

Flow: **citizen app → Serverpod (saves, status "received") → n8n (classify + route) → Serverpod (status "routed") → both apps update live.**

## Rules (from the organizers)
- **n8n runs the core logic** (not just a final notification).
- Each workflow: ≥1 trigger, ≥1 external service, ≥1 decision, error handling.
- A **human approves** anything risky/irreversible.
- **Synthetic data only** — no real personal data.
- Submit: `workflow.json` (no credentials) + GitHub repo + 3-min demo.
- **Free only:** Gemini free tier, OpenStreetMap/Nominatim, Telegram/Gmail. No Google Maps, no paid APIs.

## Golden rule
**Working end-to-end happy path by Hour 10.** Everything after = make it robust + impressive. Merge to GitHub small and often. One clean flow beats five half-features.

## If someone's blocked waiting on another part
**Mock it.** Build your screen/endpoint against fake data first, then swap in the real call when the other person's part is ready. Nobody sits idle.
