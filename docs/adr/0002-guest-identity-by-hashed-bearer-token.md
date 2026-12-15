# ADR 0002: Guest identity by a random bearer token stored hashed

- **Status:** accepted
- **Date:** `2026-12-05`
- **Deciders:** Project owner
- **Consulted:** wf design review
- **Informed:** —
- **Supersedes:** none
- **Related:** `artifacts/specs/fishing-web.md` FR1, FR3, FR25, NFR7, BR17; `artifacts/designs/fishing-web.md`
- **Glossary terms:** guest player, token

## Context and problem statement

Người chơi vào bằng tên, không mật khẩu (Q6); server phải giữ xu/đồ theo trình duyệt (Q9); mỗi token chỉ một phiên (Q31). Cần chọn dạng định danh và nơi lưu.

## Decision drivers

- Không PII, không mật khẩu (Q6).
- Lộ DB không được cho phép mạo danh (NFR7).
- Hai tab: phiên mới thắng (BR17).

## Considered options

1. Token ngẫu nhiên 256-bit (base64url), lưu SHA-256 trong DB, client giữ trong localStorage, gửi qua `Authorization: Bearer` và Socket.IO `auth.token`.
2. JWT ký bởi server, không lưu DB.
3. Cookie phiên HttpOnly.

## Decision outcome

Chosen option: **option 1**, because a long random token needs no secret key management, a SHA-256 hash in the DB cannot be replayed (driver 2), and a DB lookup makes "one active session per player" trivial (driver 3).

### Consequences

- Good: đơn giản, dễ học; thu hồi = xoá dòng.
- Bad: token trong localStorage đọc được bởi XSS — giảm thiểu bằng CSP chặt và không render HTML từ người dùng (chat/tên chỉ textContent).
- Neutral: mất trình duyệt là mất tài khoản (đã chấp nhận, Q9).

### Confirmation

Test: DB chỉ chứa hash 64 hex; grep log không có token; AC-FR3.2, AC-FR25.x pass.

## Pros and cons of the options

### Option 1 — random token, hashed

- Good, because không khoá ký, thu hồi được.
- Bad, because localStorage lộ trước XSS.

### Option 2 — JWT

- Good, because không cần tra DB.
- Bad, because không thu hồi được, vẫn phải tra DB để biết phiên hiện tại.

### Option 3 — HttpOnly cookie

- Good, because chống XSS đọc token.
- Bad, because thêm CSRF cho HTTP; Q9 đã chọn token trình duyệt; LAN qua IP không HTTPS làm cookie Secure khó.

## Revisit when

Có tài khoản thật (email/Google) hoặc triển khai cloud qua HTTPS.
