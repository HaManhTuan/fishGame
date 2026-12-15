# Handoff: Fishing web — câu cá online nhiều người, giống thật

- **Slug:** `fishing-web`
- **From session:** Claude Code (Opus), `/wf:greenfield` session 2026-12-05 → 2026-12-15
- **Date:** `2026-12-15`
- **Branch:** `main` (remote `origin` = `https://github.com/HaManhTuan/fishGame.git`)
- **SHA:** `f6b0841` (handoff này được commit ngay sau SHA đó)

The next agent starts with this file (`/wf:status` points at it). The next action is one command or one skill, not “continue somehow”.

## Goal

Web game câu cá 2D nhiều người, "giống ngoài đời thật", cho người chơi trẻ trong LAN: vào bằng tên khách, tối đa 8 người một phòng nhìn từ sau lưng, câu hoàn toàn bằng bàn phím (Space gồng/quăng/giật/cuốn), mọi thứ trên một màn hình 16:9 với HUD trên cùng, bán cá mua đồ, xếp hạng, sổ tay cá, hồ có sinh vật sống động. Chạy bằng một lệnh `docker compose up`. Đây cũng là dự án học của chủ dự án nên code cần dễ hiểu.

## Done

- Discover đầy đủ: Q1–Q80 trong `artifacts/research/fishing-web.md`; research trải nghiệm có trích nguồn trong `artifacts/research/fishing-web-experience-research.md`.
- SPEC approved (FR1–FR49, FR29/FR30 Won't; BR1–BR20; NFR1–NFR10), bản sửa tới review vòng 4 approved 2026-12-05.
- DESIGN approved 2026-12-05; ADR 0001 (mô phỏng server-authoritative trong `packages/shared`), 0002 (token khách băm SHA-256), 0003 (Phaser 4) accepted.
- Artifact review vòng 1–4 (SPEC + DESIGN): R1–R141 fixed, hash khớp.
- PLAN S1–S22 (M0–M3) + Risks, TICKETS T1–T22; plan review vòng 5 + một lượt xác nhận: R142–R190, còn 2 minor để mở (R180, R189). `spec-lint: ok (plan, tickets)`.
- Prototype canvas bố cục cảnh hồ: `artifacts/prototypes/lake-scene/index.html` (chỉ tham khảo, không phải code sản phẩm).
- Push toàn bộ lên GitHub `main` @ `f6b0841`, có `README.md` hướng dẫn cài plugin wf.

## Not done

- PLAN + TICKETS **chưa được chủ dự án duyệt** (`**Status:** draft` trong `artifacts/plans/fishing-web.md`). Dừng vì đang chờ người dùng.
- Câu hỏi PQ7 chưa có trả lời: có laptop tham chiếu (4 nhân, 8 GB, GPU tích hợp, Chrome) và máy LAN thứ hai cho S1/S20 không; nếu không, đề xuất đo S1 trên máy người dùng và ghi là tạm.
- Chưa có code, chưa có `artifacts/reviews/fishing-web-verify.md`.

## Artifacts

| Kind | Path | Status |
|------|------|--------|
| Research | `artifacts/research/fishing-web.md` | has Q&A (Q1–Q80) |
| Spec | `artifacts/specs/fishing-web.md` | approved |
| Design | `artifacts/designs/fishing-web.md` | approved |
| Plan | `artifacts/plans/fishing-web.md` | draft (reviewed, awaiting approval) |
| Tickets | `artifacts/tickets/fishing-web.md` | ready frontier: T1, T2 |
| Verify | `artifacts/reviews/fishing-web-verify.md` | missing |
| Release | `artifacts/reviews/fishing-web-release.md` | missing |

## Commands already run

| Command | Exit | What it proved |
|---------|------|----------------|
| `python3 <wf>/scripts/spec_lint.py fishing-web --only spec,design` | 0 | SPEC, DESIGN lint ok |
| `python3 <wf>/scripts/spec_lint.py fishing-web --hash --only spec,design` | 0 | hash `efd85731…` (SPEC), `d8408153…` (DESIGN) khớp bảng Reviewed artifacts |
| `python3 <wf>/scripts/spec_lint.py fishing-web --only plan,tickets` | 0 | PLAN + TICKETS lint ok |
| `git push -u origin main` | 0 | repo trên GitHub có commit `f6b0841` |

(`<wf>` = thư mục cài plugin, ví dụ `~/.claude/plugins/cache/wfendtoend/wf/2.0.1`.)

## Decisions the next agent must not reopen

- Stack: TypeScript pnpm monorepo, Fastify + Socket.IO + PostgreSQL 16, Vite + Phaser 4 + HTML overlay — Q8, Q52, ADR 0001–0003.
- Server-authoritative 20 Hz, client chỉ dự đoán hình — ADR 0001.
- Camera cố định nhìn từ sau lưng, 8 làn 160 px, không zoom — Q42, Q58, FR35.
- Một màn hình 16:9, HUD trên, lớp phủ bên phải không chiếm phím câu — Q70, Q75, Q77, FR46, BR20.
- Câu chỉ bằng bàn phím; chuột chỉ cho menu và bấm nhân vật xem thẻ — Q71, FR27, FR47.
- Dáng nhân vật gắn với người chơi, lưu DB — Q76, FR49.
- Không dùng Rive (người dùng bỏ ý, 2026-12-05) — PLAN Won't do.
- PQ1–PQ6 (chia lại test giữa ticket, tách T19/T21/T22, S13 trước S16/S21/S22, thông báo muộn ở S16, p95 tự động) — `artifacts/reviews/fishing-web-spec-review.md`.

## Open blockers

- Duyệt PLAN + TICKETS của chủ dự án.
- Trả lời PQ7 (phần cứng đo) — không chặn T2, chỉ ảnh hưởng cách ghi kết quả T1.

## Next concrete action

1. Đọc `artifacts/plans/fishing-web.md` và `artifacts/tickets/fishing-web.md` (mục Ready frontier).
2. Hỏi chủ dự án (tiếng Việt) duyệt PLAN + TICKETS và trả lời PQ7. Khi duyệt: đặt `**Status:** approved` + mục Approval trong PLAN, cập nhật bảng Status trong run-log (plan, tickets → done), thêm một entry run-log.
3. Chạy skill `wf:implement` cho T2 (khung monorepo, compose, migration `0001_init`, bộ test). Song song (worktree riêng, `wf:parallel-worktrees`) có thể làm T1 (spike `spikes/water-filter`, `pnpm i --ignore-workspace`).
4. Dừng phiên khi T2 xanh: `pnpm -F @fish/server test:int -- migrate` và `pnpm -F @fish/client test:e2e -- smoke` exit 0, `docker compose up --build` mở được từ máy khác trong LAN, `wf:dual-review` xong, ghi bằng chứng vào `artifacts/reviews/fishing-web-verify.md`.

## Pitfalls

- Người dùng viết tiếng Việt; trả lời bằng tiếng Việt. Mọi UI/menu phải dùng skill `frontend-design` (điều kiện duyệt SPEC).
- Hook edit gate đọc cột Status của bảng Findings: ô phải đúng chữ `fixed`/`accepted`/`open`, ghi chú để ở cột khác (R142 từng chặn vì ô ghi thêm chữ).
- Mọi sửa SPEC/DESIGN (trừ dòng Status và mục Approval) làm hash cũ mất hiệu lực → edit gate chặn code; phải chạy `/wf:review-spec` lại.
- PLAN/TICKETS đánh số không liên tục theo thứ tự làm: S21, S22 (T21, T22) tách ra từ S19 và làm trước S20. Thứ tự đúng nằm ở mục Order & critical path.
- Luật trong `.gitignore` ở gốc repo: chỉ `*.md`, `artifacts/.wf/current` và `artifacts/prototypes/**/*.html` được commit trong `artifacts/`.
- Prototype canvas dùng số đo và màu tham khảo, không phải nguồn sự thật — DESIGN mới là nguồn.
- Spike S1 nằm ngoài workspace pnpm; cài bằng `--ignore-workspace`.
- Fight timeout có hai câu khác nhau: "Cá đã thoát" (60 s) và "Cá đã chạy mất" (giật hụt) — không gộp.

## Do not

- Dump the chat into this file.
- Start a new slice while a blocker above is open.
- Call ship a release.
