# Run log: Fishing web (realistic online fishing)

- **Slug:** `fishing-web`
- **Started:** `2026-12-05`

The status table is updated in place (one row per phase). **Entries are append-only.** Never delete an entry. `implement` / `ship` must refuse “A→Z complete” unless an entry exists for `discover`, `grill-me`, or `to-spec`, or a waiver entry exists.

## Status

| Phase | Skill | Entry command | Status | Notes |
|-------|-------|----------------|--------|-------|
| discover | `discover` (profile full) | `/wf:greenfield` | done | Q&A in `artifacts/research/fishing-web.md` |
| lock-scope | `lock-scope` | `/wf:greenfield` | done | MVP, 1 milestone |
| design | `write-design` | `/wf:greenfield` | done | approved 2026-12-05 |
| artifact review | `artifact-review` | `/wf:greenfield` | done | rounds 1–4; R1–R141 fixed, 0 open blocker |
| plan | `write-plan` | `/wf:greenfield` | doing | draft S1–S22, lint ok, review round 5 done; awaiting approval |
| risks | `risk-assess` | `/wf:greenfield` | done | in PLAN Risks; no H/H |
| tickets | `to-tickets` | `/wf:greenfield` | doing | T1–T22, local markdown; awaiting approval |
| implement | `implement` | | todo | |
| review | `dual-review` | | todo | |
| verify | `verify` | | todo | |
| ship | `ship` | | todo | |
| release | `release` | `/wf:release` | todo | |
| retro | `retro` | | todo | |

## Entries

### 2026-12-05T00:30:00+07:00 — greenfield start

- **Entry command:** `/wf:greenfield`
- **Skill:** `run-log`
- **Outcome:** Slug `fishing-web` set in `artifacts/.wf/current`. Starting deep discover (profile full). User idea: “web câu cá giống ngoài đời thực để user vào câu cá” for young anglers.
- **Artifacts:** `artifacts/.wf/current`, `artifacts/reviews/fishing-web-run-log.md`

### 2026-12-05T00:41:00+07:00 — tooling: optional external skill

- **Entry command:** user request (`npx skills add https://github.com/anthropics/skills --skill frontend-design`)
- **Skill:** `run-log`
- **Outcome:** Installed optional FE skill `frontend-design` at project scope (Claude Code agent), as the wf README recommends for FE-heavy products (outside the core kit). Not a pipeline phase; discover status unchanged. Use it during `write-design` (UI / visual direction) and `implement` for UI slices. Browser smoke (`agent-browser`) not installed — `verify` will record "browser smoke skipped" unless added later.
- **Artifacts:** `.claude/skills/frontend-design/SKILL.md`, `.claude/skills/frontend-design/LICENSE.txt`, `skills-lock.json`

### 2026-12-05T00:50:00+07:00 — tooling: optional external skill

- **Entry command:** user request (`npx skills add https://github.com/vercel-labs/skills --skill find-skills`)
- **Skill:** `run-log`
- **Outcome:** Installed optional skill `find-skills` at project scope (Claude Code agent), as listed in the wf FE example setup (outside the core kit). Not a pipeline phase; discover status unchanged. Note: the skill suggests `npx skills add … -g -y` (global, no prompt); in this repo install skills at project scope and only after the user asks, logging each here.
- **Artifacts:** `.claude/skills/find-skills/SKILL.md`, `skills-lock.json`

### 2026-12-05T00:45:00+07:00 — discover

- **Entry command:** `/wf:greenfield`
- **Skill:** `discover` (grilling, profile full)
- **Outcome:** Q&A closed (Q1–Q32). SPEC draft written, `spec-lint: ok`. Sent to requirements review.
- **Artifacts:** `artifacts/research/fishing-web.md`, `artifacts/specs/fishing-web.md`

### 2026-12-05T01:05:00+07:00 — artifact review

- **Entry command:** `/wf:greenfield`
- **Skill:** `artifact-review` (round 1, scope spec)
- **Outcome:** wf:requirements-reviewer: 0 blocker, 13 major, 5 minor — all fixed. User answered Q33–Q38. GLOSSARY seeded with project terms. Lint ok, hash recorded. SPEC awaiting approval.
- **Artifacts:** `artifacts/reviews/fishing-web-spec-review.md`, `artifacts/specs/fishing-web.md`, `artifacts/research/fishing-web.md`, `GLOSSARY.md`

### 2026-12-05T01:10:00+07:00 — SPEC approved

- **Entry command:** `/wf:greenfield`
- **Skill:** `discover`
- **Outcome:** User approved SPEC. Condition: frontend / menu design uses the `frontend-design` skill.
- **Artifacts:** `artifacts/specs/fishing-web.md`

### 2026-12-05T01:15:00+07:00 — lock-scope

- **Entry command:** `/wf:greenfield`
- **Skill:** `lock-scope`
- **Outcome:** User confirmed MVP edges (single milestone) from SPEC Scope / Constraints & assumptions / Open questions. No separate scope file (v2 SPEC). Next: write-design.
- **Artifacts:** `artifacts/specs/fishing-web.md`

### 2026-12-05T01:40:00+07:00 — design (paused)

- **Entry command:** `/wf:greenfield`
- **Skill:** `write-design`
- **Outcome:** DESIGN draft + ADR 0001/0002 written, lint ok. Design review not yet run. User asked to pause; handoff written.
- **Artifacts:** `artifacts/designs/fishing-web.md`, `docs/adr/0001-server-authoritative-simulation-in-shared-package.md`, `docs/adr/0002-guest-identity-by-hashed-bearer-token.md`, `artifacts/handoffs/fishing-web.md`

### 2026-12-05T02:30:00+07:00 — artifact review

- **Entry command:** `/wf:greenfield` (resumed from handoff)
- **Skill:** `artifact-review` (round 2, scope design; SPEC re-entered scope after NFR6 amendment)
- **Outcome:** design-reviewer: 0 blocker, 7 major, 4 minor (R19–R29). requirements-reviewer on amended SPEC: 6 major, 7 minor (R30–R42). User question on rod direction / overlap → Q42, lane layout added (FR35). Confirmation pass (both reviewers): 1 blocker R43 (cast while saving after leaving room), R25 reopened, 5 major + 17 minor (R44–R65). All fixed; user answered Q39–Q51. Lint ok (spec, design). Hashes recorded for SPEC and DESIGN. Confirmation fixes not re-reviewed by an agent (one-rerun limit). Awaiting user approval of DESIGN and SPEC amendments.
- **Artifacts:** `artifacts/designs/fishing-web.md`, `artifacts/specs/fishing-web.md`, `artifacts/research/fishing-web.md`, `artifacts/reviews/fishing-web-spec-review.md`, `GLOSSARY.md`

### 2026-12-05T03:30:00+07:00 — research (experience)

- **Entry command:** `/wf:greenfield` (user: "phần góc nhìn và trải nghiệm rất là quan trọng … Research và review sâu phần này")
- **Skill:** `research` (cited), `frontend-design`, `grilling`
- **Outcome:** Cited research on camera, depth, game feel, multiplayer presence, onboarding, accessibility and WebGL performance. User decisions Q52–Q58 (Phaser 4, sure first catch, four retention features, accessibility settings, art style, ambience, fixed camera). ADR 0003 (Phaser 4) proposed. DESIGN gained section "Trải nghiệm phòng câu"; SPEC gained FR36–FR44. Playable canvas prototype published (private).
- **Artifacts:** `artifacts/research/fishing-web-experience-research.md`, `artifacts/research/fishing-web.md`, `artifacts/prototypes/lake-scene/index.html`, `docs/adr/0003-phaser-4-for-client-rendering.md`

### 2026-12-05T13:30:00+07:00 — artifact review (experience)

- **Entry command:** `/wf:greenfield`
- **Skill:** `artifact-review` (round 3, scope spec + design, plus an experience reviewer)
- **Outcome:** design-reviewer 1 blocker (R66 AFK reset by telemetry), 1 major, 9 minor; requirements-reviewer 6 major, 6 minor; experience reviewer 2 blockers (R89 distance has no payoff, R90 own float contrast), 8 major, 7 minor. All 40 (R66–R105) fixed; user answered Q59–Q64; new FR45 (near/middle/far zones). Prototype updated and republished. Lint ok (spec, design). Confirmation pass of both reviewers launched.
- **Artifacts:** `artifacts/specs/fishing-web.md`, `artifacts/designs/fishing-web.md`, `artifacts/reviews/fishing-web-spec-review.md`, `GLOSSARY.md`, `artifacts/prototypes/lake-scene/index.html`

### 2026-12-05T14:10:00+07:00 — artifact review (confirmation)

- **Entry command:** `/wf:greenfield`
- **Skill:** `artifact-review` (round 3 confirmation, spec + design)
- **Outcome:** requirements-reviewer 3 major, 4 minor + R41 reopened; design-reviewer 3 major, 7 minor (R106–R122). 0 blockers. All fixed; user answered Q65–Q69 (fight timeout 60 s, "!" kept, zone defaults, SaveRetrier + wait for last attempt, four defaults incl. requestId). Lint ok; hashes recorded. Not re-reviewed (one-rerun limit). Awaiting user approval of DESIGN, SPEC amendments, ADR 0001–0003.
- **Artifacts:** `artifacts/specs/fishing-web.md`, `artifacts/designs/fishing-web.md`, `artifacts/research/fishing-web.md`, `artifacts/reviews/fishing-web-spec-review.md`

### 2026-12-05T14:40:00+07:00 — UI amendment + artifact review round 4

- **Entry command:** `/wf:greenfield` (user: single full screen with top HUD, keyboard-only fishing, richer characters/chairs, more pond life)
- **Skill:** `frontend-design`, `grilling`, `artifact-review` (round 4, spec + design)
- **Outcome:** Q70–Q74 recorded; SPEC FR46–FR49 + FR27 rewrite + SCR9; DESIGN updated; prototype rewritten and republished. Review: design 2 major + 6 minor, requirements 1 major + 10 minor (R123–R141), 0 blockers; all fixed after Q75–Q80. Lint ok; hashes recorded. Awaiting user approval.
- **Artifacts:** `artifacts/specs/fishing-web.md`, `artifacts/designs/fishing-web.md`, `artifacts/research/fishing-web.md`, `artifacts/reviews/fishing-web-spec-review.md`, `GLOSSARY.md`, `artifacts/prototypes/lake-scene/index.html`

### 2026-12-05T16:30:00+07:00 — DESIGN approved; plan, risks, tickets, plan review

- **Entry command:** `/wf:greenfield` (user: "giờ viết luôn plan nhỉ"; approved DESIGN, SPEC amendments, ADR 0001–0003 via AskUserQuestion; dropped Rive)
- **Skill:** `write-plan`, `risk-assess`, `to-tickets`, `artifact-review` (round 5, scope plan)
- **Outcome:** DESIGN approved, ADRs accepted. PLAN S1–S22 (M0–M3) and TICKETS T1–T22 written, lint ok. plan-reviewer: 7 blocker, 11 major, 8 minor (R142–R167) fixed; confirmation: 2 blocker, 11 major, 11 minor (R168–R190), 21 fixed, 2 minor open. Hardware question pending. Awaiting user approval of PLAN + TICKETS.
- **Artifacts:** `artifacts/plans/fishing-web.md`, `artifacts/tickets/fishing-web.md`, `artifacts/reviews/fishing-web-spec-review.md`, `artifacts/designs/fishing-web.md`, `docs/adr/0001-…`, `0002-…`, `0003-…`

### 2026-12-15T10:45:00+07:00 — push to GitHub + handoff

- **Entry command:** user request (push toàn bộ lên `HaManhTuan/fishGame` cho dev khác), then `/wf:handoff`
- **Skill:** `handoff`, `run-log`
- **Outcome:** README with wf plugin setup; `.gitignore` tracks prototype HTML and `artifacts/.wf/current`; pushed `main` @ `f6b0841`. Handoff rewritten (next: user approval of PLAN + TICKETS and PQ7, then `wf:implement` T2). No code; nothing verified.
- **Artifacts:** `README.md`, `.gitignore`, `artifacts/handoffs/fishing-web.md`

### 2026-12-15T11:10:00+07:00 — tooling: wf plugin setup for other developers

- **Entry command:** user report ("Dev khác không có command wf")
- **Skill:** `run-log`
- **Outcome:** Cause: the wf plugin is installed per machine from the public marketplace `HaManhTuan/wfendtoend`, not stored in this repo; the trust prompt from `.claude/settings.json` does not appear in every client. Added `scripts/setup-wf.sh` (marketplace add/update + `claude plugin install wf@wfendtoend --scope user -y`), ran it here (exit 0), README install section rewritten. Not a pipeline phase.
- **Artifacts:** `scripts/setup-wf.sh`, `README.md`
