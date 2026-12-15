# fishGame — câu cá online nhiều người, giống thật

Web game câu cá 2D nhiều người chơi, chạy trong mạng LAN bằng một lệnh `docker compose up`. Người chơi vào bằng tên khách, ngồi chung phòng tối đa 8 người, quăng câu và kéo cá hoàn toàn bằng bàn phím, bán cá lấy xu để mua cần, dây, mồi tốt hơn.

Stack đã chốt: TypeScript pnpm monorepo (`packages/shared`, `apps/server` Node 22 + Fastify + Socket.IO + PostgreSQL 16, `apps/client` Vite + Phaser 4 + HTML overlay). Server quyết mọi kết quả ở 20 Hz.

## Trạng thái hiện tại

Dự án mới xong phần tài liệu, **chưa có dòng code nào**.

| Giai đoạn | Trạng thái |
|-----------|------------|
| SPEC (yêu cầu) | đã duyệt |
| DESIGN (thiết kế kỹ thuật) + ADR 0001–0003 | đã duyệt |
| PLAN (22 bước) + TICKETS (T1–T22) | đã review 2 lượt, **chờ chủ dự án duyệt** |
| Implement | chưa bắt đầu; ticket làm được ngay: T1 (spike nước Phaser 4), T2 (khung monorepo) |

Nguồn sự thật cho trạng thái là bảng Status trong `artifacts/reviews/fishing-web-run-log.md`.

## Dự án dùng workflow wfendtoend

Mọi việc đi theo plugin Claude Code `wf` (marketplace [`HaManhTuan/wfendtoend`](https://github.com/HaManhTuan/wfendtoend)). Plugin có hook chặn sửa code khi chưa có SPEC/DESIGN được duyệt và review còn hiệu lực, và chặn báo "xong" khi chưa có bằng chứng `verify`.

### Cài đặt (lần đầu)

Plugin `wf` **không nằm trong repo này**: nó được cài riêng từ repo public `HaManhTuan/wfendtoend`. Chưa cài thì sẽ không có lệnh `/wf:…` nào.

1. Cài [Claude Code](https://docs.claude.com/en/docs/claude-code) (cần lệnh `claude` trong terminal, kể cả khi dùng bản VS Code).
2. Clone repo, rồi ở thư mục gốc chạy:
   ```bash
   ./scripts/setup-wf.sh
   ```
   Script thêm marketplace `wfendtoend` và cài `wf@wfendtoend`. Cách tay, gõ trong Claude Code:
   ```
   /plugin marketplace add HaManhTuan/wfendtoend
   /plugin install wf@wfendtoend
   ```
3. Khởi động lại Claude Code (thoát CLI, hoặc Reload Window trong VS Code), mở repo, chạy `/wf:status` để xem task hiện tại (`fishing-web`, đặt trong `artifacts/.wf/current`) và bước tiếp theo.
4. Skill dự án (`frontend-design`, `find-skills`) đã nằm trong `.claude/skills/`. Mọi phần giao diện phải dùng skill `frontend-design` (điều kiện khi duyệt SPEC).

### Làm tiếp từ đâu

- Đọc theo thứ tự: `artifacts/specs/fishing-web.md` → `artifacts/designs/fishing-web.md` → `artifacts/plans/fishing-web.md` → `artifacts/tickets/fishing-web.md`.
- Sau khi PLAN và TICKETS được duyệt: làm từng ticket theo pipeline wf (`implement` với `tdd` → `dual-review` → `verify` → `ship`). Mỗi giai đoạn ghi một mục vào run-log.
- Đổi người hoặc hết context: `/wf:handoff`.

## Bản đồ tài liệu

| Nội dung | Đường dẫn |
|----------|-----------|
| Hỏi đáp với chủ dự án (Q1–Q80) | `artifacts/research/fishing-web.md` |
| Research trải nghiệm (góc nhìn, cảm giác, giữ chân) | `artifacts/research/fishing-web-experience-research.md` |
| Yêu cầu FR/NFR/BR + AC | `artifacts/specs/fishing-web.md` |
| Thiết kế kỹ thuật, hợp đồng API/socket, test strategy | `artifacts/designs/fishing-web.md` |
| Kế hoạch S1–S22 + rủi ro | `artifacts/plans/fishing-web.md` |
| Ticket T1–T22 + test case | `artifacts/tickets/fishing-web.md` |
| Kết quả review (R1–R190) | `artifacts/reviews/fishing-web-spec-review.md` |
| Nhật ký các giai đoạn | `artifacts/reviews/fishing-web-run-log.md` |
| Quyết định kiến trúc | `docs/adr/` |
| Thuật ngữ | `GLOSSARY.md` |
| Bản phác cảnh hồ (canvas một file, chỉ tham khảo bố cục) | `artifacts/prototypes/lake-scene/index.html` |

## Quy ước

- Tài liệu và trao đổi bằng tiếng Việt; tên code, API, file bằng tiếng Anh.
- Thuật ngữ mới thêm vào `GLOSSARY.md`; quyết định khó ghi thành ADR mới trong `docs/adr/`.
- Không commit `.env` hay bí mật; DB chỉ lưu SHA-256 của token khách.
