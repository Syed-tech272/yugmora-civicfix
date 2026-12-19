# CivicFix — Yugmora 2026 (24h hackathon)

A city complaint router: a citizen reports a problem (pothole / garbage / streetlight) with a photo + location; the system auto-classifies it, routes it to the right team, shows it live on a staff dashboard, and escalates if nobody acts.

**Stack:** Flutter (apps) · Serverpod/Dart (live backend + Postgres) · **n8n (core logic / the brain)** · Gemini free tier · OpenStreetMap/Nominatim · Telegram/Gmail. All free, synthetic data only.

## Repo layout
- `flutter/` — citizen app + staff dashboard + hotspot map
- `serverpod/` — Dart backend (data + real-time + the n8n bridge)
- `n8n/` — the automation workflow (`workflow.json`, no credentials)
- `docs/` — roadmap, work-split Excel, and the per-person **AI briefs** (`docs/ai-briefs/`)

## Start here
Open **`docs/ai-briefs/README-START-HERE.md`** — each person has their own brief to paste into their AI.

## Branches
`main` is always-working. Work on `feat/*` branches and open Pull Requests. Merge small and often.
