# SYED — n8n Workflow (the BRAIN) — build spec

You know n8n cold, so this is the skeleton + the contract, not hand-holding. The n8n workflow is **30% of the score (workflow quality + error handling)** — make it visibly robust.

## Contract
- **Serverpod → you:** POST to your Webhook with `{ "id", "description", "lat", "lng" }`.
- **You → Serverpod:** call Anas's callback endpoint (e.g. `POST /applyRouting`) with `{ "id", "type", "team", "area", "status":"routed" }`.
- Teams: `pothole → Roads`, `garbage → Sanitation`, `streetlight → Electricity`, else `other → Roads`.

## Main workflow (new complaint)
1. **Webhook (trigger)** — POST, receives `{id, description, lat, lng}`.
2. **Gemini classify (HTTP Request, FREE tier)** — prompt: *"Classify this civic complaint as exactly one of: pothole, garbage, streetlight, other. Reply with only the word. Text: {{description}}"*. Set `onError: continueRegularOutput`.
3. **Set/Code — map type → team** (the table above). Default to `other/Roads` if the AI is unsure.
4. **Nominatim reverse geocode (HTTP Request, FREE, no key)** — `GET https://nominatim.openstreetmap.org/reverse?format=json&lat={{lat}}&lon={{lng}}` with a **User-Agent header** (required), e.g. `CivicFix-Hackathon/1.0`. Pull a short `area` (suburb/city). `onError: continue` → area = "Unknown".
5. **De-dup (Supabase/Postgres or Serverpod query)** — look for a recent complaint of the same `type` within ~150 m and ~30 min. If found → mark this one merged, skip routing. (Reuse your WATI dedup pattern.)
6. **HTTP Request → Serverpod callback** — `POST applyRouting` with `{id, type, team, area, status:"routed"}`. `retryOnFail: true`.
7. **Error handling everywhere:** every HTTP node = Continue-on-fail + a fallback branch that logs and still routes with a safe default. The workflow must **never crash**. Show this in the demo (force a fail, watch it recover).
8. **Human approval (rule):** if an action is risky/irreversible (e.g. auto-closing or notifying the public), route to a **manual approval** step (an n8n Wait + a "approve" webhook, or a Telegram button) before doing it.

## Escalation workflow (separate, scheduled)
- **Schedule trigger** every few minutes → query complaints with `status = received/routed` older than N minutes with no progress → set `status: escalated` and **notify the team (Telegram/Gmail, FREE)**. Reuse your WATI timeout-auto-assign pattern.

## Stretch (if time)
- Telugu/Hindi: ask Gemini to also classify messages written in Telugu/Hindi (it handles them).
- "Trending" feed: count complaints by type/area for the dashboard.

## Deliverable
- Export **`workflow.json` WITHOUT credentials** into the `n8n/` folder. Each workflow needs ≥1 trigger, ≥1 external service, ≥1 decision branch, error handling — this spec already has all four.

## Free services used
- Gemini API (free tier) · Nominatim/OpenStreetMap (free) · Telegram or Gmail (free). **No Google Maps, no paid APIs.** Synthetic data only.
