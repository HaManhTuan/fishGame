# ADR 0001: Server-authoritative fishing simulation in a shared TypeScript package

- **Status:** accepted
- **Date:** `2026-12-05`
- **Deciders:** Project owner
- **Consulted:** wf design review
- **Informed:** —
- **Supersedes:** none
- **Related:** `artifacts/specs/fishing-web.md` FR8, FR10, FR11, FR31, FR32, NFR2, NFR5; `artifacts/designs/fishing-web.md`
- **Glossary terms:** trạng thái câu, độ căng, cửa sổ giật, phòng

## Context and problem statement

Kết quả câu (loài, cân nặng, độ căng, đứt dây) quyết định xu và bảng xếp hạng, nên client không được tin (Q21). Đồng thời game phải mượt (≥ 55 FPS, phản hồi < 150 ms, Q16). Cần chọn nơi chạy mô phỏng câu cá và cách client vẽ mượt giữa các bản cập nhật.

## Decision drivers

- FR11 / NFR5: server tính mọi kết quả, client chỉ gửi input.
- NFR2: round-trip p95 < 150 ms trên LAN; vẽ ở 60 FPS khi server chỉ gửi 20 Hz.
- Dự án để học: một ngôn ngữ, một chỗ chứa luật game, dễ test.

## Considered options

1. Mô phỏng thuần (pure functions + RNG có seed) trong `packages/shared`, server chạy thật ở 20 Hz, client dùng cùng code chỉ để dự đoán hình ảnh.
2. Mô phỏng chỉ trên server, client chỉ nội suy snapshot.
3. Client tự mô phỏng, server kiểm tra hợp lệ sau.

## Decision outcome

Chosen option: **option 1**, because it is the only one that keeps authority on the server (driver 1) while letting the client render tension and line motion smoothly between 20 Hz snapshots (driver 2), and the pure module is unit-testable with a fixed seed (driver 3).

### Consequences

- Good: luật câu cá nằm một chỗ; test đơn vị không cần mạng; client mượt.
- Bad: client có thể đọc code mô phỏng — chấp nhận được vì RNG seed và kết quả chỉ ở server; client không bao giờ nhận seed.
- Neutral: server tick 20 Hz cố định cho mỗi phòng.

### Confirmation

Test tích hợp thông điệp giả mạo (AC-FR8.2, AC-FR11.1–3) phải pass; lint rule: `apps/server` không import gì từ `apps/client`; `packages/shared/sim` không import I/O.

## Pros and cons of the options

### Option 1 — shared pure sim

- Good, because authority + smoothness + testability.
- Bad, because cần kỷ luật giữ module thuần.

### Option 2 — server-only, client interpolates

- Good, because đơn giản nhất.
- Bad, because thanh độ căng trễ 50–100 ms, cảm giác "dính".

### Option 3 — client sim, server validates

- Good, because phản hồi tức thì.
- Bad, because không thể kiểm chứng RNG phía client; vi phạm Q21.

## Revisit when

Có chế độ chơi qua Internet với độ trễ > 150 ms, hoặc cần replay/anti-cheat thống kê.
