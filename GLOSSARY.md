# GLOSSARY

Shared language for humans and agents. Prefer these terms in code, tickets, and chat.

| Term | Meaning | Avoid saying |
|------|---------|--------------|
| **Discover** | Grilling + research until intent is clear | “just start coding” |
| **Grill** | Relentless clarifying interview | vague “any thoughts?” |
| **Spec** | Locked description of *what* to build | vague chat summary |
| **Profile** | How much SPEC a change needs: `lite` (one route, rule or behavior; lint only), `standard` (one feature: DESIGN + review), `full` (product/epic/sensitive surface: + STRIDE) | one template size for everything |
| **Design** | Technical answer to an approved SPEC: context, flows, data, contracts, security, test strategy (`artifacts/designs/<slug>.md`) | design decided while coding |
| **Spec lint** | the plugin's `spec_lint.py`: required sections filled, ids resolve, every FR has ACs and is traced to design, plan, tickets and tests | "looks complete" |
| **Artifact review** | Independent reviewer agents (requirements, design, plan) applying rubric rules (`RQ-*`, `DS-*`, `PL-*`) before approval; result in `<slug>-spec-review.md` | the author reviewing their own SPEC |
| **Accepted finding** | A review blocker the user chose to keep, typed as `accept finding: R<n> <reason>` and logged by the hook | an agent waving a blocker through |
| **Scope lock** | Explicit in/out + assumptions | “we’ll see later” |
| **Plan** | Ordered implementation steps with verification | wish list |
| **Ticket** | Tracer-bullet work item with blocking edges | mega-task |
| **Ready frontier** | Tickets whose blockers are all done | random pick from backlog |
| **Slice** | Smallest vertical deliverable that can be verified | huge PR |
| **Seam** | Clean module boundary you design/test against | “utils dump” |
| **Deep module** | Lots of behavior behind a small interface | shallow wrapper soup |
| **Wayfinder** | Decision map for work bigger than one session | one giant PLAN |
| **Prototype** | Disposable probe to answer a design question | shipping the spike |
| **Standards review** | Diff vs coding standards / smells | “LGTM” |
| **Spec review** | Diff vs originating Spec/tickets | style-only review |
| **Evidence** | Command output / test result proving a claim | “should work” |
| **Acceptance evidence** | Each acceptance criterion mapped to a command, exit code, or named waiver | a green suite with no link to the spec |
| **Ship** | Commit and/or open a pull request after verify. Code is in git | “users have it” |
| **Release** | Make a verified change available to its audience, with rollback named | calling a commit a release |
| **Sensitive surface** | Auth, PII, payment, upload, multi-tenant isolation, or a public API contract | “we’ll security-review later” with no note |
| **Integration verify** | Verify run on the merged integration tree | a green worktree that was never merged |
| **Worktree race** | Parallel agents, isolated checkouts, pick winner | shared dirty tree |
| **Handoff** | Compact artifact for the next agent/session | “continue somehow” |
| **Current task** | The slug in `artifacts/.wf/current`; hooks and `/wf:status` read it | "the thing we were doing" |
| **Edit gate** | PreToolUse hook that denies code edits until the current task has discovery + an approved SPEC, or a bug root cause | a rule nobody enforces |
| **Done gate** | Stop hook that sends an unverified "done" back to `verify` once | "should work" |
| **Gate waiver** | `skip grill: …` or `skip gate: …` typed by the user; the hook logs it, the agent cannot write it | an agent-written waiver |
| **Entry skill** | A skill the user types as `/wf:<name>`; Claude does not load it on its own | a phase skill hidden behind a slash |
| **Run log** | Append-only audit of slash + skill + outcome | invisible freestyle chat |
| **Skip-grill waiver** | User-typed `skip grill: …` recorded in research | silent assumptions |
| **ADR** | Architecture Decision Record | tribal memory only |
| **Retro** | Improve agent harness after a session | ignore friction |
| **Tidy** | Refactor while green; no new behavior | drive-by rewrite |

## Project-specific terms

_Add terms as you discover them. Keep definitions one sentence._

| Term | Meaning | Notes / ADR |
|------|---------|-------------|
| Bản đồ hồ (lake map) | Bản đồ hồ duy nhất của MVP; mọi phòng dùng chung bản đồ này | không gọi là "hồ" trần |
| Phòng (room) | Một phiên realtime ≤ 8 người trên bản đồ hồ, hiện là "Phòng #n — x/8" | "hồ #1" |
| Chỗ ngồi (seat) | Một trong 8 vị trí câu cố định của phòng | |
| Giỏ (basket) | Cá đã câu chưa bán của một người chơi, sức chứa mặc định 20 | inventory |
| Bản ghi câu (catch record) | Bản ghi vĩnh viễn mỗi con cá lên bờ; nguồn bảng xếp hạng; không xoá khi bán | |
| Độ căng (tension) | Lực kéo dây hiện tại do server tính; vượt sức chịu của dây thì đứt | |
| Sức chịu dây (line strength) | Ngưỡng độ căng của dây: 3 / 6 / 12 kg | |
| Cửa sổ giật (strike window) | Khoảng thời gian sau khi phao nhúng mà cú giật làm cá dính câu | |
| Làn (lane) | Dải dọc 160 px cố định của một ghế trong cảnh phòng câu; nhân vật, cần, dây, phao của ghế đó không ra khỏi làn | |
| Vùng gần / giữa / xa | Khoảng cách phao: < 10 m, 10–20 m, ≥ 20 m; vùng xa có cá hiếm và nặng hơn | |
| Luật người mới | Quy tắc riêng cho người chưa từng có cá trong giỏ: cá cắn sau 3 s, cá thường ≤ 1 kg, không đứt dây | |
| Sổ tay cá (fish log) | Trang liệt kê 8 loài: bóng đen nếu chưa câu được, kỷ lục và số con nếu đã câu | bảng xếp hạng |
| Phản ứng (reaction) | "Vỗ tay", "Wow", "Ghen tị" gửi trong 10 s sau thông báo cá hiếm của người khác | chat |
| Trạng thái câu | Idle → Charging → Waiting → Bite → Fighting → (Saving khi DB lỗi lúc lưu cá) → Idle, do server giữ | |
| Mồi cơ bản / thường / xịn | Ba loại mồi; cơ bản miễn phí vô hạn, hai loại sau tiêu hao, tăng tỉ lệ cá hiếm | |
| Tổng xu (lifetime earned) | Tổng xu từng kiếm được từ bán cá; mua đồ không làm giảm | "xu đang có" |
| Xu (coins) | Số dư xu hiện tại để mua đồ | tiền thật |
| Độ hiếm | thường / khá / hiếm / huyền thoại; hiếm và huyền thoại được thông báo trong phòng | |
| Thẻ người chơi | Thẻ hiện khi bấm chuột vào một người trong phòng: tên, cá to nhất, đồ đang dùng, thành tích, nút phản ứng (FR47) | — |
| Lớp phủ | Bảng cửa hàng / xếp hạng / sổ tay / cài đặt mở từ nút HUD trên, nằm trên cảnh phòng câu mà không rời màn hình (FR46) | trang, màn riêng |
