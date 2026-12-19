# AI BRIEF — ANAS — Serverpod Backend (Dart)

**Paste this whole file to Claude Code in App Studio, then say: "Build this step by step. Start with step 1."**

---

## What we're building (hackathon: CivicFix)
A city complaint app. A citizen reports a problem (pothole / garbage / streetlight) with a photo + location. The system auto-classifies it, routes it to the right team, shows it live on a staff dashboard, and escalates if nobody acts. 24-hour hackathon. Keep everything **simple, free, and working** over fancy.

**Your part = the Serverpod backend (the "memory + live messenger").** You store complaints in the database and push live updates to the apps. You also call the "n8n" automation (the brain) when a new complaint arrives.

Three teammates:
- You (Anas) = Serverpod backend ← **this doc**
- Nazeer = Flutter citizen app (calls your `submitComplaint`)
- Ibrahim = Flutter staff dashboard (reads your `listComplaints` + live stream)
- Syed = the n8n automation (you POST to his webhook; he posts back to you)

---

## THE DATA CONTRACT — build EXACTLY this (all 4 people rely on it)

A **Complaint** has these fields:
| field | type | notes |
|---|---|---|
| id | int | auto |
| type | String | one of: `pothole`, `garbage`, `streetlight`, `other` |
| description | String | the citizen's text |
| photoUrl | String? | optional |
| lat | double | location |
| lng | double | location |
| area | String? | filled later (from geocode) |
| status | String | one of: `received`, `routed`, `in_progress`, `escalated`, `resolved` |
| team | String? | `Roads`, `Sanitation`, `Electricity` |
| createdAt | DateTime | |
| updatedAt | DateTime | |

**Endpoints you must expose:**
- `submitComplaint(description, lat, lng, {type, photoUrl})` → saves with `status:"received"`, then calls the n8n webhook, returns the saved Complaint.
- `listComplaints()` → all complaints, newest first.
- **Live updates:** the apps must receive a complaint's change the moment it happens (use a Serverpod streaming endpoint; if you run low on time, polling every 3 seconds is an acceptable fallback).

**n8n contract:** you POST `{ "id", "description", "lat", "lng" }` to Syed's n8n webhook URL (he gives it to you). n8n later calls your endpoint back with `{ id, type, team, area, status:"routed" }` — you update that complaint and push the change to the apps.

---

## Step-by-step (tell the AI to do these in order)

1. **Create the Complaint model** (a Serverpod model file, e.g. `complaint.spy.yaml`) with the fields above, then run `serverpod generate` and apply the DB migration.
2. **Create a ComplaintEndpoint** with:
   - `submitComplaint(...)` → build a Complaint (status `received`, timestamps now), insert it with `Complaint.db.insertRow`, then POST to the n8n webhook URL (read it from an env var `N8N_WEBHOOK_URL`), and return the saved row. Don't let a webhook failure break the save — wrap it in try/catch.
   - `listComplaints()` → `Complaint.db.find(... orderBy createdAt desc)`.
   - An **endpoint for n8n to call back** (e.g. `applyRouting(id, type, team, area)`) that updates the complaint to `status:"routed"` and the given fields.
3. **Live updates:** add a Serverpod **streaming** endpoint so the dashboard and citizen app get a complaint's updates in real time. (If streaming is fighting you near the deadline, switch to a simple `listComplaints()` poll every 3s on the client — say so to the team.)
4. **Deploy to Serverpod Cloud** so the phones and n8n can reach it over the internet. Share the public URL with the team.
5. **Seed a few fake complaints** for the demo (synthetic data only — no real people).

## Done when (your acceptance)
- A test can call `submitComplaint`, see it saved, and `listComplaints` returns it.
- When n8n calls back, the complaint flips to `routed` with a `team`, and the apps see the change live.
- The backend is live on Serverpod Cloud at a URL the team can use.

## Rules
- Free only. No Google Maps API, no paid services. Synthetic data only.
- Keep it minimal — one clean flow beats five half-features.
- Commit to the `serverpod/` folder on a branch `feat/serverpod`, merge small and often.
