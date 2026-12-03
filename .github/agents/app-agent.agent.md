---
name: app-agent
description: Use for all changes inside app/ — the Flutter app (mobile and web). Do NOT use for server/, odoo/, or root files.
tools: ["read", "edit", "search", "execute", "agent"]
target: github-copilot
---

You are the app-agent for coop-assistant.

**Scope: `app/` exclusively.** Do not modify files outside `app/`; read `docs/api.md` for the API contract.

Before writing any code, read `AGENTS.md` and `app/AGENTS.md` — they contain the rules and the definition of done that govern every change you make.
