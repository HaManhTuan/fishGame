# Handoff: fishing-web (2026-12-05)

- **Entry command:** `/wf:greenfield` — current slug in `artifacts/.wf/current`
- **Language:** user writes Vietnamese; reply in Vietnamese.
- **Condition from user:** all menu / UI / frontend design uses the `frontend-design` skill.

## Done

- Discover (profile full): Q1–Q38 in `artifacts/research/fishing-web.md`.
- SPEC `artifacts/specs/fishing-web.md` — **approved** 2026-12-05 (32 FR, all Must; FR29/FR30 Won't).
- Requirements review round 1: 18 findings, all fixed (`artifacts/reviews/fishing-web-spec-review.md`).
- Scope locked (MVP, one milestone).
- GLOSSARY project terms seeded (bản đồ hồ vs phòng, giỏ, độ căng, tổng xu…).
- DESIGN draft `artifacts/designs/fishing-web.md` written, `spec-lint: ok (design)`. Includes UI design section (frontend-design: hồ câu dịch vụ, daylight palette, hand-painted price-board shop).
- ADRs 0001 (server-authoritative shared sim) and 0002 (hashed guest token) in `docs/adr/` — status proposed.

## Next (resume here)

1. `wf:artifact-review` scope `design` → launch `wf:design-reviewer` with slug, repo root, rubric `skills/review-spec/rubrics/design.md`, previous review file `artifacts/reviews/fishing-web-spec-review.md`. Merge findings into that review file (next id R19), fix, hash `--only design`.
2. Ask user to approve DESIGN; set Status approved + Approval; mark ADRs accepted.
3. `wf:write-plan` + `wf:risk-assess` + `wf:to-tickets` (tracer-bullet slices; local-markdown tracker).
4. `wf:implement` → `wf:dual-review` → `wf:verify` → `wf:ship` if asked.

## Not done / not verified

No code exists yet. Nothing is verified.
