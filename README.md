# Team workflow app (snapshot)

**Read-only snapshot, archived, not maintained, not the live repository.**
Seed data, content libraries, sample media, branding assets and deployment configuration were removed, so this tree
is not runnable as-is. It is published to show the architecture and code style.

## What it does

A multi-tenant web, voice and SMS application for small teams that have a lead and several members:

* **Leader dashboard**: the lead sees each member, assigns study units and audio topics, and sends items to a team feed.
* **Audio generation**: scripts are drafted by an LLM, voiced with a text-to-speech provider, stitched into an episode,
  and published through a private per-team RSS feed.
* **Voice and SMS line**: one telephone number handles voicemail capture and a call-or-text agent that answers with a
  short outline by text or email.
* **Self-check forms** whose raw answers stay on the device.
* **Human approval**: every AI output is shown as a draft with Approve, Edit and Discard actions.

## Architecture

```
Browser (Preact SPA) -> web Worker (API, auth, audio, feeds) -> Postgres (RLS per tenant and role) + object storage
Phone / SMS (Twilio) -> call Worker (signature check, agent tools, TTS) -> Postgres
AI clients -> mcp-server Worker (tool surface)
Expo app (mobile)
```

## Stack

Cloudflare Workers, TypeScript, Preact and Vite, Supabase (Postgres with row-level security, auth, storage),
ElevenLabs (text to speech), Twilio (voice and SMS), Anthropic Claude, Expo (mobile), pnpm workspace, `node --test`
with PGlite for database policy tests.

## Layout

| Path | Purpose |
|---|---|
| `web/` | Web app and its Worker API |
| `call/` | Voice and SMS Worker |
| `mcp-server/` | MCP tool server |
| `mobile/` | Expo app |
| `packages/shared/` | Shared types and logic |
| `supabase/` | Migrations and RLS policies |
| `tests/` | Test suites |

## Notes

* Identifiers and UI copy keep some of the original domain vocabulary.
* Test counts and status of the original project are not claimed for this snapshot.
* Published as a single commit; no issues or pull requests are monitored.
