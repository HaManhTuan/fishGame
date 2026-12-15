# ADR 0003: Phaser 4 for client rendering

- **Status:** accepted
- **Date:** `2026-12-05`
- **Deciders:** Project owner
- **Consulted:** wf research (`artifacts/research/fishing-web-experience-research.md`)
- **Informed:** —
- **Supersedes:** phiên bản "Phaser 3" trong Q8 (stack vẫn là Phaser + Node/Socket.IO + PostgreSQL)
- **Related:** `artifacts/specs/fishing-web.md` Constraints, NFR1, FR35, FR41, FR44; `artifacts/designs/fishing-web.md` mục "Trải nghiệm phòng câu"
- **Glossary terms:** phòng, làn

## Context and problem statement

Q8 chọn Phaser và lúc đó ghi là Phaser 3. Research trải nghiệm cho thấy cảm giác "giống thật" dựa nhiều vào mặt nước có phản chiếu và gợn, tức là cần shader hoặc filter. Phaser 4.0.0 phát hành ngày 2026-04-10. Bản này thay pipeline của Phaser 3 bằng render node và gộp FX với mask thành hệ Filter dùng được cho mọi object và camera. Phaser khuyên dự án mới không nên bắt đầu với Phaser 3. Repo hiện chưa có code nào.

## Decision drivers

- Một Filter nước rẻ và dễ viết, vì NFR1 đòi ≥ 55 FPS trên GPU tích hợp.
- Không phải chuyển phiên bản lớn giữa chừng dự án.
- Tài liệu và ví dụ đủ để người học dùng được.

## Considered options

1. Phaser 4 (≥ 4.0, Filter API).
2. Phaser 3.90 (FX/pipeline cũ).

## Decision outcome

Chosen option: **option 1** (Q52). Chưa có code nên không tốn chi phí chuyển đổi. Filter áp được trực tiếp cho lớp nước (driver 1), và Phaser 3 đã ở trạng thái legacy (driver 2).

### Consequences

- Good: nền tảng hiện hành, Filter thống nhất, có hướng dẫn migration.
- Bad: ít ví dụ và hỏi đáp cộng đồng hơn Phaser 3; một số bài hướng dẫn cũ không dùng được. Giảm thiểu bằng cách bám docs chính thức và migration guide 4.x.
- Neutral: kiến trúc (mô phỏng thuần trong `packages/shared`, ADR 0001) không phụ thuộc engine.

### Confirmation

`apps/client/package.json` khoá `phaser@^4`; WaterLayer dùng Filter API; đo NFR1 bằng telemetry trong buổi chơi thử 8 client.
