# AI BRIEF — NAZEER — Flutter Citizen App

**Paste this whole file to Claude Code in App Studio, then say: "Build this step by step. Start with step 1."**

---

## What we're building (hackathon: CivicFix)
A city complaint app. A citizen reports a problem (pothole / garbage / streetlight) with a photo + location. The system auto-classifies it, routes it to the right team, and the citizen watches the status update live. 24-hour hackathon. Keep it **simple, clean, and working**.

**Your part = the Citizen app (the "face" the public uses).** A person opens it, reports a problem, and sees the live status.

Teammates: Anas = Serverpod backend (you call his functions) · Ibrahim = staff dashboard · Syed = the n8n brain. You only talk to **Anas's backend**.

---

## THE DATA CONTRACT (match this exactly — it's how the apps and backend connect)

A **Complaint** = { id, type, description, photoUrl?, lat, lng, area?, status, team?, createdAt, updatedAt }
- `type`: pothole / garbage / streetlight / other
- `status`: received → routed → in_progress → escalated → resolved

**Backend functions you use (from Anas's Serverpod):**
- `submitComplaint(description, lat, lng, {photoUrl})` → returns the saved Complaint (starts at `received`).
- Live updates: subscribe so you see the status change to `routed` etc. in real time (if streaming isn't ready, poll `listComplaints()` every 3s and show your complaint's status).

---

## Step-by-step (tell the AI to do these in order)

1. **Report screen (the main screen):**
   - A text box for **description** ("Describe the problem").
   - A **"Use my location"** button that gets the phone's GPS (use the `geolocator` package) and shows the lat/lng (or a small map pin).
   - An **optional photo** button (use `image_picker`). For the hackathon, a photo is optional — if it's fiddly, skip the upload and just keep the button.
   - A big **"Report"** button.
2. **Submit:** on Report, call Anas's `submitComplaint(description, lat, lng)`. Show a success state: **"✅ Received — we're routing it."**
3. **Live status:** after submitting, show the complaint's **status updating live** — `Received → Routed to <team>`. Subscribe to the backend's live stream for that complaint (or poll every 3s). This "it updated by itself" moment is important for the demo.
4. **A simple "My reports" list** (optional, if time): show the citizen's past complaints and their statuses.
5. **Polish:** loading spinner while submitting, a friendly error message if the backend is unreachable, empty-state text. No blank or crashing screens.

## How to connect to the backend
- Anas deploys the Serverpod backend and gives you the **client package / URL**. App Studio generates a Dart client for his endpoints — use that `client.complaint.submitComplaint(...)`.
- If his backend isn't ready yet, **mock it first**: make `submitComplaint` just return a fake Complaint so you can build the UI, then swap in the real call.

## Done when (your acceptance)
- You can type a problem, grab location, hit Report, and see "Received".
- A moment later the status changes **by itself** to "Routed to Roads/Sanitation/Electricity" (live).
- Loading and error states look clean.

## Rules
- Free only (OpenStreetMap, not Google Maps). Synthetic data only.
- Keep the UI simple and tidy — judges see this screen first.
- Work in the `flutter/` folder on branch `feat/flutter-citizen`, merge small and often.
