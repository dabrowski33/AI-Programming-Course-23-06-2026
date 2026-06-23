# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

@AGENTS.md

## Claude Code Instructions

- Use Context7 MCP (`resolve-library-id` + `query-docs`) for any library used in the project.
- Use proactively below sub-agents:
  - fe-developer
  - be-developer
  - qa-engineer

## Project Overview

Course repository for "AI w Programowaniu: Od Pomysłu do MVP" — a dedicated training for NBP (Narodowy Bank Polski). The application is a **multimodal AI assistant** built live during the course. Domain, tech stack, and architecture are decided by the group through: research → PRD → ADR → implementation with agents.

**Primary demo stack:** TypeScript/Node.js (Next.js, Vercel AI SDK).
**Java is a candidate main backend language** for this NBP edition (Spring Boot, Spring AI).
All user-facing text must be in **Polish**.

## Repository Structure

```
app/                 Application built during the course (start: empty scaffold)
assets/              Design tokens, logo, favicon
docs/                PRD, ADR, design system (created during the course)
  PRD-Product-Requirements-Document.md
  ADR/
  design-guidelines.md
course-materials/    Course notes, scripts, examples, research
.claude/agents/      Sub-agent definitions (be-developer, fe-developer, qa-engineer)
.agents/skills/      Custom skills (ai-sdk, create-adr, write-a-prd, playwright-best-practices, …)
```

## Key Docs (load when needed)

- `docs/PRD-Product-Requirements-Document.md` — requirements and acceptance criteria
- `docs/ADR/` — Architecture Decision Records
- `docs/design-guidelines.md` — design system and tokens

These files are created during the course and may not yet exist. Check before loading.

## MCP Servers

- **context7** — library docs (`resolve-library-id` + `query-docs`). Connected via global Claude config.
- **playwright** — browser automation for QA. Connected via user-level Claude config.

## Environment Setup

Copy `.env.example` to `.env` and set:
- `OPENAI_API_KEY` or `OPENROUTER_API_KEY` (required for AI features)
- `CONTEXT7_API_KEY` (required for Context7 MCP)

## Sub-Agents

| Agent | When to use | Commit prefix |
|---|---|---|
| `be-developer` | Backend code, APIs, AI integrations | `Backend:` |
| `fe-developer` | Frontend code, UI components | `Frontend:` |
| `qa-engineer` | E2E tests, Playwright, QA smoke tests | `QA:` |

All agents: read `docs/` before starting, follow TDD rules from `AGENTS.md`, do not push without explicit request.

## Verification Commands

Stack-specific commands are decided via ADR. Typical TypeScript project:

```bash
npm test        # unit/integration tests
npm run lint    # ESLint
npm run build   # production build
```

For Java: `mvn test` / `./gradlew test`. Always start the app before committing — tests passing ≠ app working.

## Maven Dependency Security Hook

A `PostToolUse` hook fires automatically on every `pom.xml` edit. It extracts any
newly added `<dependency>` coordinates and injects a security research mandate —
Claude must check OSV/NVD/CVE records and confirm the dependency is safe before continuing.

Hook script: `.claude/hooks/check-maven-dependency-security.ps1`
