# PLAN: Fishing web — câu cá online nhiều người, giống thật

- **Slug:** `fishing-web`
- **Template:** v2
- **Status:** draft
- **Owner:** Project owner
- **SPEC:** `artifacts/specs/fishing-web.md`
- **DESIGN:** `artifacts/designs/fishing-web.md`

## Objective [L S F]

Giao toàn bộ MVP của SPEC: FR1–FR28 và FR31–FR49 (FR29, FR30 là Won't), BR1–BR20, NFR1–NFR10. Kết quả là một web câu cá nhiều người, chạy bằng một lệnh `docker compose up` trong LAN, theo đúng kiến trúc của DESIGN và ADR 0001–0003.

## Inputs [L S F]

| Input | Path | Status |
|-------|------|--------|
| SPEC | `artifacts/specs/fishing-web.md` | approved (bản sửa tới vòng review 4 đã duyệt 2026-12-05) |
| DESIGN | `artifacts/designs/fishing-web.md` | approved 2026-12-05 |
| Spec review | `artifacts/reviews/fishing-web-spec-review.md` | round 4, không còn blocker, R1–R141 fixed, hash khớp |
| ADR | `docs/adr/0001-…`, `0002-…`, `0003-…` | accepted |
| Research | `artifacts/research/fishing-web.md` (Q1–Q80), `artifacts/research/fishing-web-experience-research.md` | — |
| Prototype hình | `artifacts/prototypes/lake-scene/index.html` | tham khảo bố cục, màu, cách vẽ nhân vật, ghế và sinh vật; **không** copy làm code sản phẩm |

## Current state [S F]

Repo chỉ có tài liệu (`artifacts/`, `docs/adr/`, `GLOSSARY.md`, `.claude/`). Chưa có code, `package.json`, bảng hay endpoint nào. Không có gì cần giữ tương thích. Prototype canvas một file là bản phác bố cục, sẽ được viết lại bằng Phaser 4 + HTML overlay chứ không nâng cấp.

## Milestones [F]

| Milestone | Steps | Demo / exit criterion |
|-----------|-------|-----------------------|
| M0 Rủi ro kỹ thuật và khung | S1–S3 | Spike nước đo FPS có kết quả; `docker compose up` mở trang trống từ máy khác trong LAN; config sai làm server dừng với key path |
| M1 Câu được một con cá | S4–S13 | Tạo tên → sảnh → Câu ngay → quăng bằng Space, cá cắn, giật, kéo, cá vào giỏ; 8 tab cùng phòng thấy nhau, không đè làn; DB tạm dừng thì cá vẫn được lưu |
| M2 Kinh tế và xã hội | S14–S19, S21, S22 | Bán cá, mua cần/dây/mồi, chat, thông báo cá hiếm và phản ứng, xếp hạng, sổ tay cá, giữ ghế 30 s, AFK, thẻ người chơi, sinh vật hồ |
| M3 Đo và chơi thử | S20 | Bot tải 32 kết nối, buổi chơi thử 8 client 15 phút, 3 trình duyệt; bảng NFR có số đo |

## Traceability [L S F]

Ticket `T<n>` ứng với step `S<n>` (to-tickets sẽ giữ đúng số). Đường dẫn test theo bảng Test strategy của DESIGN.

| Requirement | Plan step | Ticket | Test |
|-------------|-----------|--------|------|
| FR1 | S4 | T4 | `apps/server/test/players.int.test.ts` (gồm "case-insensitive collide (Tuan_99 / tuan_99)") |
| FR2 | S4 | T4 | `packages/shared/test/name.test.ts`, `players.int.test.ts: "NFC and NFD collide"` |
| FR3 | S4 | T4 | `players.int.test.ts: "GET /api/me"`, `dbDown.int.test.ts: "auth while DB down keeps token"`, `apps/client/e2e/resume.spec.ts` |
| FR4 | S6 | T6 | `apps/server/test/lobby.int.test.ts` |
| FR5 | S6 | T6 | `apps/server/test/roomManager.test.ts`, `lobby.int.test.ts` |
| FR6 | S6 | T6 | `roomManager.test.ts: "never exceeds 8"`, `lobby.int.test.ts: "two concurrent join to 7/8 → one ROOM_FULL"` |
| FR7 | S7, S9 | T7, T9 | `packages/shared/test/sim.cast.test.ts`, `apps/server/test/fishing.int.test.ts` |
| FR8 | S7, S9 | T7, T9 | `sim.bite.test.ts`, `fishing.int.test.ts: "ignores forged fish"` |
| FR9 | S7 | T7 | `sim.strike.test.ts` |
| FR10 | S8 | T8 | `sim.fight.test.ts` (gồm `"fish escapes after fightTimeoutSec"`) |
| FR11 | S5, S9 | T5, T9 | `apps/server/test/forgery.int.test.ts` |
| FR12 | S9, S10 | T9, T10 | `fishing.int.test.ts: "basket"`, `dbDown.int.test.ts: "late commit yields landed"`, `"room deleted during saving still saves"` |
| FR13 | S9, S11 | T9, T11 | `room.int.test.ts: "snapshots per room"`, `"cast visible p95 < 200 ms over 100 casts"`, `apps/client/test/laneLayout.test.ts`, `apps/client/e2e/eight-players.spec.ts` |
| FR14 | S16 | T16 | `apps/server/test/chat.int.test.ts` |
| FR15 | S16 | T16 | `apps/server/test/announce.int.test.ts: "announce"` |
| FR16 | S14 | T14 | `economy.int.test.ts: "buy"`, `shop.int.test.ts: "repeated requestId charges once"` |
| FR17 | S14 | T14 | `economy.int.test.ts: "equip"`, `fishing.int.test.ts: "next cast uses newly equipped line"` |
| FR18 | S9 | T9 | `economy.int.test.ts: "bait"` |
| FR19 | S14 | T14 | `economy.int.test.ts: "sell one"`, `"sell all"` |
| FR20 | S14, S15 | T14, T15 | `economy.int.test.ts: "shop only idle"`, `apps/client/e2e/shop.spec.ts` |
| FR21 | S17 | T17 | `apps/server/test/leaderboard.int.test.ts` |
| FR22 | S18 | T18 | `session.int.test.ts: "seat hold"` |
| FR23 | S18 | T18 | `apps/server/test/afk.int.test.ts` ("afk", "telemetry does not reset afk", "afk while waiting returns to idle", "held reel counts as activity") |
| FR24 | S3, S4 | T3, T4 | `packages/shared/test/config.test.ts`, `apps/server/test/startup.int.test.ts`, `players.int.test.ts: "startingCoins from config (250)"` |
| FR25 | S18 | T18 | `session.int.test.ts: "replace"`, `"replace while fighting cancels fight"`, `"replaced tab does not reconnect"`, `"attach order by handshake seq"`, `apps/client/e2e/two-tabs.spec.ts` |
| FR26 | S2, S20 | T2, T20 | manual checklist trong `artifacts/reviews/fishing-web-verify.md` (compose sạch, máy thứ hai LAN, cổng bị chiếm) |
| FR27 | S4, S12, S13, S15, S16, S17 | T4, T12, T13, T15, T16, T17 | `keyboard-only.spec.ts`, `settings-keyboard.spec.ts`, `shop.spec.ts`, `chat.spec.ts`, `leaderboard.spec.ts`, `fishlog.spec.ts` |
| FR28 | S13, S16 | T13, T16 | `apps/client/e2e/mute.spec.ts`, `chat.spec.ts: "muted announce shows text only"` |
| FR31 | S7, S14 | T7, T14 | `sim.species.test.ts`, `economy.int.test.ts: "select bait only idle"` |
| FR32 | S8, S9 | T8, T9 | `sim.fight.test.ts: "rod 3 faster"`, `forgery.int.test.ts: "rod tier in reel message ignored"` |
| FR33 | S6, S10 | T6, T10 | `lobby.int.test.ts: "leave room"`, `dbDown.int.test.ts: "leave while saving, rejoin, cannot cast"` |
| FR34 | S7, S9 | T7, T9 | `sim.wait.test.ts`, `fishing.int.test.ts: "reel in keeps bait spent"` |
| FR35 | S11, S18 | T11, T18 | `laneLayout.test.ts`, `eight-players.spec.ts`, `lane-depth.spec.ts`, `session.int.test.ts: "seat lane stable on reconnect"` |
| FR36 | S8, S9, S10, S13 | T8, T9, T10, T13 | `sim.beginner.test.ts` (gồm "exactly one run"), `fishing.int.test.ts: "first catch is sure"`, `"beginner premium bait not consumed"`, `forgery.int.test.ts: "beginner request ignored"`, `apps/client/e2e/first-catch.spec.ts` |
| FR37 | S17 | T17 | `apps/server/test/fishlog.int.test.ts` (gồm "sold species keep record and count"), `apps/client/e2e/fishlog.spec.ts` |
| FR38 | S16, S19 | T16, T19 | `announce.int.test.ts: "reactions"`, `player-card.spec.ts: "reaction buttons only within window"` |
| FR39 | S15 | T15 | `apps/client/test/nextGoal.test.ts` |
| FR40 | S7, S9 | T7, T9 | `sim.wait.test.ts: "bait shortens wait"`, `forgery.int.test.ts: "shorter wait request ignored"` |
| FR41 | S13 | T13 | `apps/client/test/settings.test.ts`, `apps/client/e2e/reduced-motion.spec.ts` |
| FR42 | S13, S16 | T13, T16 | `keyboard.spec.ts: "toggle reel"`, `chat.spec.ts: "Space in chat with toggle reel does not toggle"` |
| FR43 | S9, S13 | T9, T13 | `fishing.int.test.ts: "wide strike"`, `forgery.int.test.ts: "wide strike only boolean"` |
| FR44 | S13 | T13 | `apps/client/test/feedbackDirector.test.ts`, `muted-readability.spec.ts`, `bite-feedback.spec.ts` ("own lane brightens, others dim", "hit-stop 60 ± 20 ms") |
| FR45 | S7 | T7 | `sim.zones.test.ts`, `forgery.int.test.ts: "zone from server"` |
| FR46 | S12, S13 | T12, T13 | `apps/client/e2e/one-screen.spec.ts`, `overlay-keys.spec.ts`, `fullscreen.spec.ts`, `settings-keyboard.spec.ts: "Tab to mute switch, Space toggles, no cast"` |
| FR47 | S19 | T19 | `apps/server/test/card.int.test.ts`, `apps/client/e2e/player-card.spec.ts` |
| FR48 | S22 | T22 | `apps/client/test/ambient.test.ts`, `apps/server/test/determinism.int.test.ts: "same results with ambient off"` |
| FR49 | S4, S21 | T4, T21 | `players.int.test.ts: "look persists"`, `apps/client/test/looks.test.ts`, `looks.spec.ts` |
| BR1 | S4 | T4 | `name.test.ts`, `profanity.test.ts`, `players.int.test.ts` |
| BR2 | S4 | T4 | `players.int.test.ts: "new player gets starting kit"` |
| BR3 | S9 | T9 | `fishing.int.test.ts: "basket"` |
| BR4 | S7, S14 | T7, T14 | `sim.cast.test.ts`, `economy.int.test.ts: "buy"` |
| BR5 | S8, S14 | T8, T14 | `sim.fight.test.ts`, `economy.int.test.ts: "buy"` |
| BR6 | S7, S9, S14 | T7, T9, T14 | `sim.species.test.ts`, `economy.int.test.ts: "bait"` |
| BR7 | S14 | T14 | `packages/shared/test/price.test.ts`, `economy.int.test.ts: "sell"` |
| BR8 | S3, S7 | T3, T7 | `config.test.ts`, `sim.species.test.ts` |
| BR9 | S6 | T6 | `roomManager.test.ts` |
| BR10 | S18 | T18 | `session.int.test.ts: "seat hold"` |
| BR11 | S18 | T18 | `afk.int.test.ts` |
| BR12 | S16 | T16 | `chat.int.test.ts`, `profanity.test.ts` |
| BR13 | S16 | T16 | `announce.int.test.ts: "announce"` |
| BR14 | S17 | T17 | `leaderboard.int.test.ts` |
| BR15 | S10, S14 | T10, T14 | `dbDown.int.test.ts: "late commit + retry stores one fish"`, `shop.int.test.ts: "resend after reconnect from lobby charges once"`, `"resend after server restart charges once"` |
| BR16 | S14 | T14 | `economy.int.test.ts: "shop only idle"` |
| BR17 | S18 | T18 | `session.int.test.ts: "replace"` |
| BR18 | S10, S16 | T10, T16 | `dbDown.int.test.ts`, `announce.int.test.ts: "late save announces to landing room without reactions"` |
| BR19 | S7, S22 | T7, T22 | `sim.species.test.ts: "same seed same result"`, `determinism.int.test.ts: "same results with ambient off"` |
| BR20 | S12, S17 | T12, T17 | `apps/client/e2e/overlay-keys.spec.ts`, `fishlog.spec.ts: "strike while fish log open"` |
| NFR1 | S1, S11, S20 | T1, T11, T20 | `spikes/water-filter` đo p5 FPS; `waterQuality.test.ts`; buổi chơi thử 8 client + `jq` trên log `client_fps` |
| NFR2 | S11, S20 | T11, T20 | telemetry `client_rtt_ms` p95 trong buổi chơi thử |
| NFR3 | S20 | T20 | `pnpm bots --rooms 4 --per-room 8` + `docker stats` |
| NFR4 | S10, S20 | T10, T20 | `apps/server/test/restart.int.test.ts`, kill container `app` giữa buổi chơi thử |
| NFR5 | S5 | T5 | `forgery.int.test.ts` |
| NFR6 | S5 | T5 | `forgery.int.test.ts: "rate limit"` |
| NFR7 | S4, S5 | T4, T5 | `players.int.test.ts: "token hashed, not logged (HTTP)"`, `"token not logged (socket handshake)"` |
| NFR8 | S20 | T20 | manual: Chrome, Firefox, Edge, 1280×720 |
| NFR9 | S12, S13 | T12, T13 | `keyboard-only.spec.ts`, axe trong e2e, kiểm tương phản thủ công |
| NFR10 | S2, S20 | T2, T20 | manual: đo thời gian `docker compose up` từ repo sạch |

## Work breakdown [L S F]

Quy ước cho mọi step: viết test trước và thấy nó đỏ; code tới khi xanh; `pnpm lint && pnpm typecheck` xanh trước khi đóng step. Test có thời gian dùng `Clock` giả và RNG có seed (DESIGN Test strategy). Mọi UI tuân theo hướng hình trong DESIGN "UI design" và prototype, áp dụng skill `frontend-design` (điều kiện duyệt SPEC).

### S1 — Spike: Filter nước Phaser 4 giữ ≥ 55 FPS với 8 làn

- **Covers:** NFR1 (rủi ro sớm), ADR 0003
- **Kind:** chore
- **Depends on:** —
- **Files:** `spikes/water-filter/package.json`, `spikes/water-filter/index.html`, `spikes/water-filter/src/main.ts`, `spikes/water-filter/README.md`
- **Change:** một trang Vite + `phaser@^4` riêng (không thuộc workspace) vẽ cảnh 1280×720: nền hồ, một Filter nước (phản chiếu + lệch noise), pool 16 vòng gợn, 8 dây `Graphics` cong cập nhật mỗi frame, 40 sprite sinh vật giả. Có 3 mức chất lượng theo thứ tự hạ cấp của DESIGN: mức 2 đầy đủ; mức 1 nước nửa độ phân giải; mức 0 bỏ lệch noise, giữ phản chiếu. Tải GPU nặng hơn để thử hạ cấp bằng cách tăng số gợn và `devicePixelRatio`. Ghi FPS mỗi giây ra console và tính p5 sau 5 phút.
- **Tests:** script đo trong trang: `measure(300s)` in `p5Fps` cho từng mức chất lượng; ghi kết quả và cấu hình máy vào `README.md`
- **Run:** `cd spikes/water-filter && pnpm i --ignore-workspace && pnpm dev`, mở trên laptop tham chiếu (4 nhân, 8 GB, GPU tích hợp, Chrome mới nhất)
- **Expected:** mức 2 (đầy đủ) có p5 ≥ 55 FPS; nếu không, ghi mức cao nhất đạt ≥ 55 FPS làm mặc định cho WaterLayer và mức hạ cấp tự động. Kết luận ghi vào README và Open questions của DESIGN được đóng ở S11
- **Size:** S

### S2 — Khung monorepo, compose, bộ test và migration đầu tiên

- **Covers:** FR26, NFR10
- **Kind:** migration
- **Depends on:** —
- **Files:** `package.json`, `pnpm-workspace.yaml`, `tsconfig.base.json`, `.eslintrc.cjs`, `.prettierrc`, `.gitignore`, `.env.example`, `docker-compose.yml`, `Dockerfile`, `packages/shared/package.json`, `packages/shared/vitest.config.ts`, `packages/shared/src/index.ts`, `apps/server/package.json`, `apps/server/vitest.config.ts`, `apps/server/vitest.int.config.ts`, `apps/server/src/main.ts`, `apps/server/src/http/app.ts`, `apps/server/src/db/pool.ts`, `apps/server/src/db/migrate.ts`, `apps/server/src/db/migrations/0001_init.up.sql`, `apps/server/src/db/migrations/0001_init.down.sql`, `apps/server/test/helpers/pauseDb.ts`, `apps/server/test/migrate.int.test.ts`, `apps/client/package.json`, `apps/client/vite.config.ts`, `apps/client/playwright.config.ts`, `apps/client/index.html`, `apps/client/src/main.ts`, `apps/client/e2e/smoke.spec.ts`
- **Change:** pnpm workspace với `@fish/shared`, `@fish/server`, `@fish/client` (TypeScript strict). Script chung: `lint`, `typecheck`, `test` (Vitest unit), `test:int` (Vitest config riêng, cần `db-test`), `test:e2e` (Playwright, `webServer` khởi động server build sẵn trỏ vào `db-test`), `migrate`, `migrate:down`, `bots`. Server Fastify phục vụ client đã build ở cùng cổng, `GET /api/health`, header CSP `default-src 'self'`, `bodyLimit` 4 KB. `docker compose up` dựng `db` (PostgreSQL 16, `POSTGRES_INITDB_ARGS=--locale-provider=icu --icu-locale=und`, cổng 5432 không publish), `db-test` (profile `test`, cổng riêng), `app` (build multi-stage, image có tag cố định, chạy migration lúc khởi động rồi listen `0.0.0.0:${PORT}`). Migration `0001_init` tạo đủ mọi bảng trong DESIGN "Data design" với check, unique và index như bảng. Cổng bị chiếm thì log rõ và thoát mã khác 0. Helper `pauseDb.ts` dùng `docker pause/unpause` cho `db-test`. `.gitignore` chặn `.env`, `node_modules`, `dist`, `test-results`.
- **Tests:** `migrate.int.test.ts`: "up creates all tables and constraints", "down then up is clean", "lower('Đ') = 'đ' under icu", "coins check rejects negative", "pauseDb pauses and resumes"; `smoke.spec.ts`: "page loads with CSP header"
- **Run:** `docker compose --profile test up -d db-test && pnpm -F @fish/server test:int -- migrate && pnpm -F @fish/client test:e2e -- smoke && docker compose up --build`
- **Expected:** exit 0; các test đỏ trước khi có migration và trang; mở `http://<ip-LAN>:3000` từ máy khác thấy trang client trống; `GET /api/health` trả 200
- **Size:** M

### S3 — Cấu hình game và endpoint cấu hình công khai

- **Covers:** FR24, BR8
- **Kind:** contract
- **Depends on:** S2
- **Files:** `config/game.json`, `config/profanity.json`, `packages/shared/src/config/schema.ts`, `packages/shared/src/config/loadConfig.ts`, `packages/shared/test/config.test.ts`, `apps/server/src/http/configRoute.ts`, `apps/server/test/startup.int.test.ts`
- **Change:** schema zod cho mọi key trong DESIGN "Configuration & flags" (gồm `zones` tăng dần, `baits[].waitFactor` giảm dần, `fightTimeoutSec`, `tensionWarn`, `reactions`, `beginner.*` gồm `runs`, `castBaseMaxM`, bảng loài BR8). `loadConfig` ném `ConfigError` có key path. Server đọc config lúc khởi động, sai thì dừng với thông báo nêu key. `GET /api/config/public` trả phần client cần (tensionWarn, reactions, looksCount, fightTimeoutSec, số loài, giá đồ, strike windows); route chưa yêu cầu token ở step này, S4 gắn xác thực Bearer.
- **Tests:** `config.test.ts`: "default file is valid", "missing key reports path", "zones must increase", "wait factors must decrease", "negative price rejected"; `startup.int.test.ts`: "bad config stops server with key path", "public config has no secrets"
- **Run:** `pnpm -F @fish/shared test -- config && pnpm -F @fish/server test:int -- startup`
- **Expected:** exit 0; các test đỏ trước khi có schema
- **Size:** S

### S4 — Người chơi khách: tạo tên, token, quay lại, dáng nhân vật

- **Covers:** FR1, FR2, FR3, FR24 (xu khởi đầu từ config), FR27 (màn tên), FR49 (gán và lưu `look`), BR1, BR2, NFR7
- **Kind:** behavior
- **Depends on:** S3
- **Files:** `packages/shared/src/validation/name.ts`, `packages/shared/src/validation/profanity.ts`, `packages/shared/test/name.test.ts`, `packages/shared/test/profanity.test.ts`, `apps/server/src/auth/token.ts`, `apps/server/src/http/auth.ts`, `apps/server/src/http/playersRoute.ts`, `apps/server/test/players.int.test.ts`, `apps/server/test/dbDown.int.test.ts`, `apps/client/src/ui/nameScreen.ts`, `apps/client/src/net/api.ts`, `apps/client/src/ui/styles/base.css`, `apps/client/e2e/resume.spec.ts`
- **Change:** NameRules (NFC, độ dài theo code point, ký tự cho phép, từ tục dạng chuỗi con). `POST /api/players` tạo player trong một giao dịch (`startingCoins` từ config, cần 1, dây 1, mồi cơ bản, `look` ngẫu nhiên trong `looksCount`), sinh token 256-bit và chỉ lưu SHA-256; trùng tên → `NAME_TAKEN`; trình duyệt đã có token hợp lệ → 409; DB lỗi → 503, không trả token, không tạo dòng. Hook `requirePlayer` (`http/auth.ts`) xác thực Bearer cho `GET /api/me` và `GET /api/config/public`. DB lỗi khi xác thực → `DbUnavailableError` (client không xoá token). Màn tên HTML dùng được hoàn toàn bằng Tab/Enter, báo lỗi nêu luật bị vi phạm, render bằng `textContent`; token trong `localStorage`, có token thì bỏ qua màn tên. Token không xuất hiện trong log HTTP.
- **Tests:** `name.test.ts` (gồm "Cá1 dạng NFD dài 3", "16 ký tự được nhận", "tuan 99! → Tên chỉ gồm chữ, số và _"); `profanity.test.ts` ("lon bia", "du lịch", "các bạn" không bị che khi ở chat; tên dính từ tục "abcxyz1" và "ab_xyz" bị chặn; chat "abcxyz là gì" không bị che vì không phải nguyên từ trong danh sách thử); `players.int.test.ts`: "creates player with starting kit", "case-insensitive collide (Tuan_99 / tuan_99)", "startingCoins from config (250)", "NFC and NFD collide", "concurrent same name → one NAME_TAKEN", "GET /api/me", "config/public needs token", "409 when already registered", "create while DB down → 503, no token, no row", "look persists", "token hashed, not logged (HTTP)"; `dbDown.int.test.ts: "auth while DB down keeps token"`; `resume.spec.ts` ("token skips name screen and /api/me ok", "DB down shows error and retry, token kept, retry works after unpause", "storage cleared then same name → Tên đã có người dùng")
- **Run:** `pnpm -F @fish/shared test -- name profanity && pnpm -F @fish/server test:int -- players dbDown && pnpm -F @fish/client test:e2e -- resume`
- **Expected:** exit 0; các test đỏ trước khi có route
- **Size:** M

### S5 — Kết nối socket an toàn: xác thực, phiên, giới hạn tần suất, chặn thông điệp giả

- **Covers:** FR11, NFR5, NFR6, NFR7 (handshake)
- **Kind:** contract
- **Depends on:** S4
- **Files:** `packages/shared/src/protocol/events.ts`, `packages/shared/src/protocol/errors.ts`, `apps/server/src/socket/io.ts`, `apps/server/src/auth/socketAuth.ts`, `apps/server/src/session/SessionRegistry.ts`, `apps/server/src/session/PlayerState.ts`, `apps/server/src/session/CommandQueue.ts`, `apps/server/src/security/rateLimit.ts`, `apps/server/test/forgery.int.test.ts`, `apps/server/test/session.int.test.ts`, `apps/client/src/net/GameClient.ts`
- **Change:** schema zod cho mọi event trong DESIGN "API & event contracts" (`ClientEvents`, `ServerEvents`, `ErrorCode`). Handshake Socket.IO chỉ nhận `transports: ['websocket']`, `maxHttpBufferSize` 4 KB, token trong `auth` (`socketAuth.ts`); lấy số thứ tự handshake trước khi await xác thực. SessionRegistry gắn một phiên mỗi player và tạo/dùng lại PlayerState. Mọi event qua zod; sai → `BAD_REQUEST` và tính vào rate limit. `socket.onAny` bỏ event lạ, log `rejected_message`. RateLimiter: 20 thông điệp/giây/socket (cửa sổ cố định). CommandQueue chạy lệnh tuần tự theo player. `GameClient` phía client: kết nối, ack có timeout, đo RTT; ở build test có `window.__fishTest` để e2e gửi input mà không cần phím (dùng ở S11).
- **Tests:** `forgery.int.test.ts`: "bad token rejected", "schema violation → BAD_REQUEST", "unknown event logged and rate-limited", "rate limit: 21st message in 1 s dropped", "payload > 4 KB rejected"; `session.int.test.ts`: "attach creates PlayerState once", "attach order by handshake seq"; `players.int.test.ts: "token not logged (socket handshake)"`
- **Run:** `pnpm -F @fish/server test:int -- forgery session players`
- **Expected:** exit 0; các test đỏ trước khi có handler
- **Size:** M

### S6 — Sảnh và phòng: danh sách live, Câu ngay, vào, rời

- **Covers:** FR4, FR5, FR6, FR33, BR9
- **Kind:** behavior
- **Depends on:** S5
- **Files:** `apps/server/src/rooms/RoomManager.ts`, `apps/server/src/rooms/Room.ts`, `apps/server/test/roomManager.test.ts`, `apps/server/test/lobby.int.test.ts`, `apps/client/src/ui/lobby.ts`, `apps/client/src/ui/styles/lobby.css`, `apps/client/e2e/lobby.spec.ts`
- **Change:** RoomManager đồng bộ (không await giữa kiểm và gán): `quickPlay` chọn phòng còn chỗ đông nhất, hoà thì phòng tạo trước, không có thì tạo phòng mới; `join(roomId)` từ chối phòng đủ 8; ghế Held tính là có người; phòng trống bị xoá. Room có 8 ghế, mỗi ghế cố định một làn. `lobby:rooms` đẩy cho mọi người ở sảnh khi số người đổi. `room:leave` huỷ cast/fight đang có, không hoàn mồi, giải phóng ghế ngay. Màn sảnh HTML (Tab/Enter) với danh sách "Phòng #n — x/8" (đầy thì ghi "8/8 (đầy)") và nút Câu ngay; token bị từ chối thì về màn tên.
- **Tests:** `roomManager.test.ts`: "never exceeds 8", "quickPlay picks fullest then oldest", "held seats keep room and count", "empty room deleted"; `lobby.int.test.ts`: "room list live", "9 clients → two rooms", "two concurrent join to 7/8 → one ROOM_FULL", "leave room"; `lobby.spec.ts`: "returning player lands in lobby with 340 coins and 3 fish", "full room label", "rejected token returns to name screen"
- **Run:** `pnpm -F @fish/server test -- roomManager && pnpm -F @fish/server test:int -- lobby && pnpm -F @fish/client test:e2e -- lobby`
- **Expected:** exit 0
- **Size:** M

### S7 — Mô phỏng câu: quăng, vùng, chờ, cá cắn, giật, chọn loài

- **Covers:** FR7, FR8, FR9, FR31, FR34 (tự thu khi quá thời gian chờ), FR40, FR45, BR4, BR6, BR8, BR19
- **Kind:** behavior
- **Depends on:** S3
- **Files:** `packages/shared/src/sim/rng.ts`, `packages/shared/src/sim/fisher.ts`, `packages/shared/src/sim/species.ts`, `packages/shared/src/sim/zones.ts`, `packages/shared/test/sim.cast.test.ts`, `packages/shared/test/sim.bite.test.ts`, `packages/shared/test/sim.strike.test.ts`, `packages/shared/test/sim.wait.test.ts`, `packages/shared/test/sim.species.test.ts`, `packages/shared/test/sim.zones.test.ts`
- **Change:** FishingSim thuần theo ADR 0001: `createFisher()`, `step(state, input, dtMs, rng, cfg) → {state, events}` cho Idle → Charging → Casting → Waiting → Bite → (Hooked | Missed) và Reel-in. Khoảng cách = lực × `castBaseMaxM` × `castMult` của cần, ra vùng gần/giữa/xa. Thời gian chờ theo `biteWaitSec` × `waitFactor` của mồi, tự thu sau `maxWaitSec`. Chọn độ hiếm theo `rarityWeights` × hệ số mồi × hệ số vùng; cân nặng theo loài × hệ số vùng. Cửa sổ giật 900 ms (hoặc 1500 ms khi `wideStrike`) + `strikeLateAllowanceMaxMs`. Input quăng khi đang kéo cá không tạo lần quăng mới mà được hiểu là cuốn. Không đầu vào nào khác ảnh hưởng tỉ lệ (BR19).
- **Tests:** `sim.cast.test.ts` ("rod tiers reach 20/26/32 m", "zone from distance", "cast input while fighting does not cast"); `sim.bite.test.ts`; `sim.strike.test.ts` ("early, inside, late"); `sim.wait.test.ts` ("auto reel-in at maxWait", "bait shortens wait" 10 000 mẫu); `sim.species.test.ts` ("rare share basic < normal < premium" 10 000 mẫu seed cố định, "same seed same result"); `sim.zones.test.ts` (10 000 mẫu mỗi vùng)
- **Run:** `pnpm -F @fish/shared test -- sim`
- **Expected:** exit 0; thống kê nằm trong khoảng tin cậy ghi trong test
- **Size:** M

### S8 — Mô phỏng kéo cá, cần cuốn nhanh, luật người mới, hết giờ kéo

- **Covers:** FR10, FR32, FR36, BR5
- **Kind:** behavior
- **Depends on:** S7
- **Files:** `packages/shared/src/sim/fight.ts`, `packages/shared/src/sim/beginner.ts`, `packages/shared/test/sim.fight.test.ts`, `packages/shared/test/sim.beginner.test.ts`
- **Change:** mô hình kéo theo DESIGN (burst, mệt, giữ cuốn/nhả, độ căng, đứt khi vượt `strengthKg`), tốc độ cuốn theo `reelSpeedMps` của cần, cá thoát sau `fightTimeoutSec` với kết quả `fightTimeout`. Luật người mới (FR36): cá cắn sau 3 s, loài thường ≤ 1 kg, cửa sổ giật 1.5 s, quăng tối đa 40 %, cá chỉ giật đúng `beginner.runs` (1) lần, dây không đứt, cuốn ×2; chỉ áp dụng khi `isBeginner`.
- **Tests:** `sim.fight.test.ts`: "carp 2 kg breaks 3 kg line if reeling in a burst", "safe when releasing", "tilapia 1.5 kg never breaks 3 kg line", "15 kg only landable tired on 12 kg line", "rod 3 faster", "fish escapes after fightTimeoutSec"; `sim.beginner.test.ts`: "bite at 3 s, common ≤ 1 kg, window 1.5 s, no break", "exactly one run", "miss keeps beginner rules"
- **Run:** `pnpm -F @fish/shared test -- sim.fight sim.beginner`
- **Expected:** exit 0
- **Size:** M

### S9 — Câu trên server: tick 20 Hz, snapshot, mồi, giỏ, cá lên bờ

- **Covers:** FR7, FR8, FR11, FR12, FR13, FR18, FR32, FR34, FR36, FR40, FR43, BR3, BR6
- **Kind:** behavior
- **Depends on:** S6, S8
- **Files:** `apps/server/src/rooms/Room.ts`, `apps/server/src/rooms/clock.ts`, `apps/server/src/economy/EconomyService.ts`, `apps/server/src/socket/fishingHandlers.ts`, `apps/server/test/helpers/fixtures.ts`, `apps/server/test/fishing.int.test.ts`, `apps/server/test/room.int.test.ts`, `apps/server/test/economy.int.test.ts`, `apps/server/test/forgery.int.test.ts`
- **Change:** Room chạy FishingSim cho mỗi ghế ở `tickHz`, nhận `fish:castStart/castRelease/strike/reel/reelIn`, đẩy snapshot (có `t`, `fishSize`, `burst`) cho đúng phòng. Guard castStart kiểm giỏ đầy (`BASKET_FULL`), `busy`, `pendingSave`. Khi castRelease: phát cast cho cả phòng ngay, gọi `consumeBait` (mồi cơ bản và lượt câu theo luật người mới không trừ; `NO_BAIT` thì huỷ). `generation` mỗi ghế bỏ kết quả cũ. Khi cá lên bờ: sinh `catchId`, đặt `pendingSave`, gọi `landFish` (`catch_records` + `basket_fish`, `ON CONFLICT DO NOTHING`), cập nhật PlayerState rồi gửi `fish:result`. `isBeginner` nạp từ DB, tắt sau lần `landFish` đầu. `settings:set {wideStrike}` chỉ nhận boolean. Helper `fixtures.ts` (`givePlayer`) cho test. Log `tick_duration_ms`, `economy`.
- **Tests:** `fishing.int.test.ts`: "cast → bite → strike → reel → fish in basket", "ignores forged fish", "basket", "reel in keeps bait spent", "first catch is sure", "beginner premium bait not consumed", "auto reel-in after maxWait → Không có cá cắn, bait spent", "wide strike", "next cast uses newly equipped line" (để `skip` tới S14); `room.int.test.ts`: "snapshots per room", "cast visible p95 < 200 ms over 100 casts"; `economy.int.test.ts: "bait"`; `forgery.int.test.ts`: "wide strike only boolean", "zone from server", "beginner request ignored", "rod tier in reel message ignored", "shorter wait request ignored"
- **Run:** `pnpm -F @fish/server test:int -- fishing room economy forgery`
- **Expected:** exit 0; p95 trong log test < 200 ms
- **Size:** L

### S10 — Lỗi DB khi lưu cá: thử lại, chặn quăng, không mất dữ liệu

- **Covers:** FR12, FR33, BR15, BR18, NFR4
- **Kind:** behavior
- **Depends on:** S9
- **Files:** `apps/server/src/economy/SaveRetrier.ts`, `apps/server/src/obs/summary.ts`, `apps/server/test/metrics.int.test.ts`, `apps/server/src/session/SessionRegistry.ts`, `apps/server/src/session/PlayerState.ts`, `apps/server/src/db/pool.ts`, `apps/server/test/dbDown.int.test.ts`, `apps/server/test/restart.int.test.ts`
- **Change:** SaveRetrier ở mức player thử `landFish` mỗi `saveRetryEveryMs` tới `saveRetrySec`, chờ lần thử đang chạy kết thúc rồi mới báo; sống tiếp khi phòng bị xoá. Guard castStart của mọi Room kiểm `pendingSave` (`SAVING`, "Đang lưu cá…"). `SessionRegistry.attach` dùng lại PlayerState đang có, nạp lại chỉ các trường bền. Ghi lại `roomId` nơi cá lên bờ để S16 gửi thông báo muộn. Logger tổng hợp mỗi 30 s (`apps/server/src/obs/summary.ts`): `db_errors`, `auth_db_errors`, `save_failed`, `ticks_over_50ms`, `rooms`, `players_online`; log `warn` khi bộ đếm nào > 0 trong chu kỳ.
- **Tests:** `dbDown.int.test.ts` (dùng `pauseDb`): "late commit yields landed", "late commit + retry stores one fish", "room deleted during saving still saves", "leave while saving, rejoin, cannot cast", "reconnect during saving cannot cast", "gives up after 30 s with message", "beginner first fish unsaved keeps beginner rules"; `restart.int.test.ts`: "kill server mid-session → coins, gear, basket unchanged"; `metrics.int.test.ts`: "counter > 0 → warn in 30 s summary"
- **Run:** `docker compose --profile test up -d db-test && pnpm -F @fish/server test:int -- dbDown restart metrics`
- **Expected:** exit 0; không có dòng `catch_records` trùng
- **Size:** M

### S11 — Cảnh hồ Phaser 4: 8 làn, dây, phao, nước, dự đoán phía client

- **Covers:** FR13, FR35, NFR2
- **Kind:** behavior
- **Depends on:** S1, S9
- **Files:** `apps/client/src/scenes/LakeScene.ts`, `apps/client/src/scenes/laneLayout.ts`, `apps/client/src/scenes/water.ts`, `apps/client/src/scenes/lines.ts`, `apps/client/src/net/snapshots.ts`, `apps/client/src/net/telemetry.ts`, `apps/client/src/scenes/waterQuality.ts`, `apps/server/src/socket/telemetryHandler.ts`, `apps/server/test/telemetry.int.test.ts`, `apps/client/test/waterQuality.test.ts`, `apps/client/public/assets/` (atlas CC0 + `CREDITS.md`), `apps/client/test/laneLayout.test.ts`, `apps/client/e2e/eight-players.spec.ts`, `apps/client/e2e/lane-depth.spec.ts`, `apps/client/e2e/asset-fallback.spec.ts`
- **Change:** canvas cố định 1280×720, Phaser `Scale.FIT`, camera cố định nhìn từ sau lưng; LaneLayout thuần (làn 160 px, `floatPos`, `rodTip`, kẹp trong làn); WaterLayer dùng mức chất lượng chọn ở S1 và tự hạ cấp theo DESIGN (p5 < 57 FPS trong 5 s → nước nửa độ phân giải, rồi bỏ lệch noise, giữ phản chiếu); dây `Graphics` mỗi ghế; phao mình màu `#FF5A1F` có vạch trắng; nội suy snapshot cho người khác, dự đoán FishingSim cho mình (ADR 0001). Preload bắt `loaderror` (Graphics thay thế, font hệ thống). Telemetry gửi `fps`, `rttMs` mỗi 10 s và `firstCast`; server `telemetryHandler` ghi `client_fps`, `client_rtt_ms`, `client_first_cast_ms` và không coi telemetry là `activity`. E2e ở step này gửi input qua `window.__fishTest` (S5) vì phím đến ở S12. Đóng Open question FPS của DESIGN bằng số đo S1.
- **Tests:** `laneLayout.test.ts`: "every seat × distance × wobble stays in lane", "lanes never intersect"; `eight-players.spec.ts` (8 context Playwright, ảnh chụp không đè nhau); `lane-depth.spec.ts`; `asset-fallback.spec.ts`; `waterQuality.test.ts` ("p5 < 57 over 5 s → half-res, then drop noise"); `telemetry.int.test.ts` ("fps, rtt, firstCast logged", "telemetry is not activity")
- **Run:** `pnpm -F @fish/server test:int -- telemetry && pnpm -F @fish/client test -- laneLayout waterQuality && pnpm -F @fish/client test:e2e -- eight-players lane-depth asset-fallback`
- **Expected:** exit 0
- **Size:** L

### S12 — Bàn phím câu cá, HUD một màn hình, vòng đo, toàn màn hình, khung lớp phủ

- **Covers:** FR27, FR46, BR20, NFR9
- **Kind:** behavior
- **Depends on:** S11
- **Files:** `apps/client/src/input/controls.ts`, `apps/client/src/ui/hud.ts`, `apps/client/src/ui/overlay.ts`, `apps/client/src/ui/styles/hud.css`, `apps/client/src/scenes/gauge.ts`, `apps/client/e2e/keyboard-only.spec.ts`, `apps/client/e2e/one-screen.spec.ts`, `apps/client/e2e/overlay-keys.spec.ts`, `apps/client/e2e/fullscreen.spec.ts`
- **Change:** Controls theo DESIGN: Space giữ/nhả/bấm, R thu dây, 1/2/3 mồi (gửi `shop:selectBait`, server nhận ở S14), Enter chat (ô chat ở S16), C/B/N/Esc lớp phủ, F toàn màn hình (Fullscreen API). Controls đọc cờ `toggleReel` từ `Settings` (S13 thêm công tắc; mặc định giữ để cuốn). Chuột trên canvas chỉ hit-test nhân vật, không bao giờ phát `fish:*`. HUD HTML trên cùng (phòng, xu, giỏ, mồi, nút Cửa hàng/Xếp hạng/Sổ tay/Cài đặt/Toàn màn hình/Rời phòng) co theo khung 16:9, không cuộn trang. Khung lớp phủ phải (drawer) dùng chung: mỗi lúc một lớp, Esc đóng, Space/R vẫn câu trừ khi focus ở nút/ô trong lớp phủ. Ở step này các lớp phủ chỉ có khung và tiêu đề; nội dung đến ở S13 (Cài đặt), S15 (Cửa hàng), S17 (Xếp hạng, Sổ tay). Vòng đo cung trên đầu nhân vật mình (lực khi gồng, độ căng khi kéo) đạt tương phản ≥ 3:1. Focus nhìn thấy được, axe 0 lỗi.
- **Tests:** `keyboard-only.spec.ts` ("click on water never casts", "fishing flow keyboard only with basic bait"); `one-screen.spec.ts` (3 cỡ cửa sổ, `scrollHeight <= innerHeight`); `overlay-keys.spec.ts` ("N opens right drawer, others keep moving, Esc closes", "strike while drawer open"); `fullscreen.spec.ts`
- **Run:** `pnpm -F @fish/client test:e2e -- keyboard-only one-screen overlay-keys fullscreen`
- **Expected:** exit 0
- **Size:** L

### S13 — Cảm giác từng pha: hình, âm, chuyển động, cài đặt

- **Covers:** FR28, FR36 (gợi ý người mới trên màn hình), FR41, FR42, FR43, FR44, FR46 (Space trong lớp phủ Cài đặt), NFR9
- **Kind:** behavior
- **Depends on:** S12
- **Files:** `apps/client/src/feel/FeedbackDirector.ts`, `apps/client/src/feel/feel.ts`, `apps/client/src/audio/AudioBus.ts`, `apps/client/src/settings/Settings.ts`, `apps/client/src/ui/settingsPanel.ts`, `apps/client/src/ui/hints.ts`, `apps/client/test/feedbackDirector.test.ts`, `apps/client/test/settings.test.ts`, `apps/client/e2e/fixtures/db.ts`, `apps/client/e2e/mute.spec.ts`, `apps/client/e2e/reduced-motion.spec.ts`, `apps/client/e2e/muted-readability.spec.ts`, `apps/client/e2e/bite-feedback.spec.ts`, `apps/client/e2e/settings-keyboard.spec.ts`, `apps/client/e2e/first-catch.spec.ts`, `apps/client/e2e/keyboard.spec.ts`, `apps/client/public/assets/audio/` (tiếng phao rơi, "tõm" cá cắn, "phựt" đứt dây, kèn theo độ hiếm, ve, ếch; CC0, ghi trong `CREDITS.md`)
- **Change:** FeedbackDirector phát cue hình + âm cho mọi pha của dây mình (phao chạm nước, cá cắn, móc, căng > `tensionWarn`, đứt, lên bờ, cá hiếm), cue người khác nhỏ hơn 12 dB và không sáng làn mình; khi cá cắn làn mình sáng, làn khác tối; khi móc trúng có hit-stop 60 ± 20 ms. AudioBus (own/others/ambient, pan theo làn, mute lưu trong trình duyệt). Lớp phủ Cài đặt: âm thanh, chuyển động 0–100 % (mặc định 0 % khi `prefers-reduced-motion`), bấm-để-cuốn, nới cửa sổ giật (gửi `settings:set`), dấu "!" (tắt mặc định). Gợi ý từng bước cho người mới tới khi có con cá đầu. Fixture e2e `db.ts` đặt mồi xịn cho người chơi test.
- **Tests:** `feedbackDirector.test.ts` ("every key event has ≥ 1 visual and ≥ 1 audio cue", "bite, splash, snap and rarity sounds are distinct", "others −12 dB, no own-lane highlight"); `settings.test.ts` ("motion 40 % persists", "blocked storage: applies in session, reload returns to default"); `keyboard.spec.ts` ("toggle reel", "next fight starts not reeling"); `mute.spec.ts`; `reduced-motion.spec.ts`; `muted-readability.spec.ts`; `bite-feedback.spec.ts` ("own lane brightens, others dim", "hit-stop 60 ± 20 ms"); `settings-keyboard.spec.ts` ("Tab to mute switch, Space toggles, no cast", "wide strike via keyboard persists"); `first-catch.spec.ts` (người mới có 10 mồi xịn làm theo gợi ý: cá vào giỏ ≤ 25 s, cá giật đúng một lần, mồi xịn vẫn 10)
- **Run:** `pnpm -F @fish/client test -- feedbackDirector settings && pnpm -F @fish/client test:e2e -- mute reduced-motion muted-readability bite-feedback settings-keyboard first-catch keyboard`
- **Expected:** exit 0
- **Size:** M

### S14 — Kinh tế trên server: mua, trang bị, chọn mồi, bán, chống lặp

- **Covers:** FR16, FR17, FR19, FR20, FR31, BR4, BR5, BR6, BR7, BR15, BR16
- **Kind:** behavior
- **Depends on:** S9
- **Files:** `apps/server/src/economy/EconomyService.ts`, `apps/server/src/socket/shopHandlers.ts`, `packages/shared/src/economy/price.ts`, `packages/shared/test/price.test.ts`, `apps/server/test/economy.int.test.ts`, `apps/server/test/shop.int.test.ts`, `apps/server/test/fishing.int.test.ts`
- **Change:** `shop:buy/equip/selectBait/sell` qua CommandQueue; mỗi lệnh một giao dịch với `SELECT … FOR UPDATE` trên player, chống lặp bằng `shop_requests` (`INSERT … ON CONFLICT DO NOTHING RETURNING`, trùng thì trả ack đã lưu); chỉ nhận ở sảnh hoặc khi Idle (`NOT_IDLE`); xu không âm (`NOT_ENOUGH_COINS`); bán một con hoặc bán hết bằng `DELETE … RETURNING`, giá = giá/kg × kg làm tròn xuống, cộng `lifetime_earned`. Job mỗi giờ xoá `shop_requests` > 1 ngày. Bật lại test "next cast uses newly equipped line" (chỉ step này sửa `fishing.int.test.ts` sau S9).
- **Tests:** `price.test.ts`; `economy.int.test.ts`: "buy", "equip", "sell one", "sell all", "shop only idle", "select bait only idle", "coins never negative under concurrent buys"; `shop.int.test.ts`: "repeated requestId charges once", "resend after reconnect from lobby charges once", "resend after server restart charges once"
- **Run:** `pnpm -F @fish/shared test -- price && pnpm -F @fish/server test:int -- economy shop fishing`
- **Expected:** exit 0
- **Size:** M

### S15 — Lớp phủ cửa hàng và gợi ý mục tiêu kế tiếp

- **Covers:** FR20, FR27 (cửa hàng và đổi mồi bằng bàn phím), FR39
- **Kind:** behavior
- **Depends on:** S12, S14
- **Files:** `apps/client/src/ui/shop.ts`, `apps/client/src/ui/nextGoal.ts`, `apps/client/src/ui/styles/shop.css`, `apps/client/test/nextGoal.test.ts`, `apps/client/e2e/shop.spec.ts`
- **Change:** lớp phủ Cửa hàng (phím C) với tab Cần/Dây/Mồi/Bán, mua/trang bị/bán một/bán hết, mỗi yêu cầu có `requestId` (uuid) gửi lại khi kết nối lại. Khi trạng thái câu không phải Idle (Waiting, Bite, Fighting…), nút Cửa hàng bị khoá (`disabled`, title "Thu dây để mở cửa hàng") và phím C không mở. Sau khi bán hiện món rẻ nhất cao hơn món đang có (dây trước khi cùng giá) và số xu còn thiếu, hoặc "Đủ xu mua {món}". Dùng được hoàn toàn bằng Tab/Enter.
- **Tests:** `nextGoal.test.ts` ("line first on equal price", "enough coins text", "nothing left to buy", "no lower tier suggested"); `shop.spec.ts` ("buy, equip, sell with keyboard", "button locked while waiting and fighting", "keyboard flow: key 2, cast, strike, reel, C, sell")
- **Run:** `pnpm -F @fish/client test -- nextGoal && pnpm -F @fish/client test:e2e -- shop`
- **Expected:** exit 0
- **Size:** M

### S16 — Chat, thông báo cá hiếm, phản ứng

- **Covers:** FR14, FR15, FR27 (Space trong ô chat), FR28 (thông báo khi tắt tiếng), FR38, FR42 (Space trong ô chat khi bấm-để-cuốn), BR12, BR13, BR18 (thông báo muộn)
- **Kind:** behavior
- **Depends on:** S9, S10, S12, S13
- **Files:** `apps/server/src/socket/chatHandlers.ts`, `apps/server/src/rooms/announce.ts`, `apps/server/test/chat.int.test.ts`, `apps/server/test/announce.int.test.ts`, `apps/client/src/ui/chat.ts`, `apps/client/src/ui/announce.ts`, `apps/client/e2e/chat.spec.ts`
- **Change:** `chat:send` ≤ 200 code point, 1 tin/giây (token bucket), che từ tục nguyên từ, chỉ gửi trong phòng, không lưu; quá nhanh → "Gửi chậm lại". `room:announce` khi cá hiếm/huyền thoại, chỉ phòng đó. `room:react` (clap/wow/envy) trong `reactions.windowSec`, mỗi người một lần mỗi thông báo, người bắt không tự phản ứng, người bắt đã rời → `NOT_FOUND`. Cá hiếm lưu muộn (BR18, Q79): thông báo gửi về phòng nơi cá lên bờ với `reactable:false`, bỏ qua nếu phòng đã xoá. Client: ô chat mở bằng Enter (Space trong ô chỉ gõ dấu cách), banner thông báo (khi tắt tiếng chỉ hiện chữ), mọi tên và nội dung render bằng `textContent`.
- **Tests:** `chat.int.test.ts` ("relay same room only", "200 code points", "1 per second → Gửi chậm lại", "masks whole words"); `announce.int.test.ts`: "announce", "reactions", "late save announces to landing room without reactions", "room deleted → no late announce"; `chat.spec.ts` ("Space in chat types a space", "Space in chat with toggle reel does not toggle", "html in chat and name renders as text", "muted announce shows text only")
- **Run:** `pnpm -F @fish/server test:int -- chat announce && pnpm -F @fish/client test:e2e -- chat`
- **Expected:** exit 0
- **Size:** M

### S17 — Bảng xếp hạng và sổ tay cá

- **Covers:** FR21, FR27 (xếp hạng, sổ tay bằng bàn phím), FR37, BR14, BR20
- **Kind:** behavior
- **Depends on:** S12, S13, S14
- **Files:** `apps/server/src/http/leaderboardRoute.ts`, `apps/server/src/http/fishlogRoute.ts`, `apps/server/test/leaderboard.int.test.ts`, `apps/server/test/fishlog.int.test.ts`, `apps/client/src/ui/leaderboard.ts`, `apps/client/src/ui/fishlog.ts`, `apps/client/e2e/fishlog.spec.ts`, `apps/client/e2e/leaderboard.spec.ts`
- **Change:** `GET /api/leaderboard?board=coins|species&species=<id>` top 20 theo truy vấn trong DESIGN (tie-break thời điểm đạt); `GET /api/fishlog` cho player hiện tại. Lớp phủ Xếp hạng (B) và Sổ tay cá (N) chỉ để xem, loài chưa câu hiện bóng đen, mở được ở mọi trạng thái câu (BR20).
- **Tests:** `leaderboard.int.test.ts` ("coins top 20, buying doesn't reduce", "species one row per player", "tie → earlier wins", "401 without token"); `fishlog.int.test.ts` ("landed species details", "unlanded silhouette", "new player all silhouettes", "sold species keep record and count"); `fishlog.spec.ts` ("strike while fish log open", "keyboard: Settings then fish log"); `leaderboard.spec.ts` ("own row highlighted", "keyboard to Cá lóc tab")
- **Run:** `pnpm -F @fish/server test:int -- leaderboard fishlog && pnpm -F @fish/client test:e2e -- fishlog leaderboard`
- **Expected:** exit 0
- **Size:** M

### S18 — Mất kết nối, giữ ghế, tab thứ hai, AFK

- **Covers:** FR22, FR23, FR25, FR35 (giữ làn khi quay lại), BR10, BR11, BR17
- **Kind:** behavior
- **Depends on:** S10, S12
- **Files:** `apps/server/src/session/SessionRegistry.ts`, `apps/server/src/rooms/Room.ts`, `apps/server/src/rooms/afk.ts`, `apps/server/test/session.int.test.ts`, `apps/server/test/afk.int.test.ts`, `apps/client/src/net/GameClient.ts`, `apps/client/src/ui/reconnect.ts`, `apps/client/e2e/two-tabs.spec.ts`, `apps/client/e2e/afk.spec.ts`
- **Change:** mất kết nối → ghế Held `seatHoldSec`, trận dở bị huỷ, quay lại cùng token về đúng ghế và làn. Tab thứ hai thay phiên cũ: trận dở bị huỷ (không ghi cá, giỏ giữ nguyên), phiên mới vào ghế cũ ở Idle; phiên cũ nhận `session:replaced`, không tự kết nối lại, hiện "Bạn đã mở game ở nơi khác" và nút "Chơi ở đây". AFK: mọi `activity` (gồm đang giữ Space) reset đồng hồ, `telemetry` thì không; 4 phút cảnh báo, 5 phút về sảnh (đang Waiting thì thu dây trước, chờ Saving xong mới đá).
- **Tests:** `session.int.test.ts`: "seat hold", "replace", "replace while fighting cancels fight", "replaced tab does not reconnect", "seat lane stable on reconnect"; `afk.int.test.ts`: "afk", "telemetry does not reset afk", "afk while waiting returns to idle", "held reel counts as activity", "shop and chat reset afk", "afk kick waits for saving"; `session.int.test.ts: "replace during saving keeps pendingSave, fish saved, new tab cannot cast"`; `two-tabs.spec.ts`; `afk.spec.ts` (cấu hình AFK ngắn: di chuột, C, Enter chat gửi `activity`, không có cảnh báo; cảnh báo đóng khi bấm phím)
- **Run:** `pnpm -F @fish/server test:int -- session afk && pnpm -F @fish/client test:e2e -- two-tabs afk`
- **Expected:** exit 0
- **Size:** M

### S19 — Thẻ người chơi và phản ứng trên thẻ

- **Covers:** FR47, FR38 (phản ứng qua thẻ)
- **Kind:** behavior
- **Depends on:** S12, S16
- **Files:** `apps/server/src/http/cardRoute.ts`, `apps/server/test/card.int.test.ts`, `apps/client/src/ui/playerCard.ts`, `apps/client/e2e/player-card.spec.ts`
- **Change:** `GET /api/players/:id/card` chỉ cho người cùng phòng (`403 NOT_SAME_ROOM`): tên, cá nặng nhất, cấp cần/dây, tổng cá, số loài đã mở / số loài trong config, `lifetimeEarned` (xu từng kiếm), thành tích. Click nhân vật mở thẻ (cache 10 s), có nút phản ứng khi người đó có thông báo < `reactions.windowSec` (gửi `room:react` của S16); thẻ mình không có nút phản ứng; ghế trống không mở thẻ; trạng thái rỗng "Chưa có cá nào. Đang câu con đầu tiên.".
- **Tests:** `card.int.test.ts` ("same room only", "fields incl. lifetimeEarned", "empty state data", "species count from config"); `player-card.spec.ts` ("card values", "reaction buttons only within window", "no buttons on own card", "empty seat no card", "empty state text", "Vỗ tay from card shows over A for everyone, gone after showSec")
- **Run:** `pnpm -F @fish/server test:int -- card && pnpm -F @fish/client test:e2e -- player-card`
- **Expected:** exit 0
- **Size:** M

### S21 — Dáng dân câu và động tác rảnh tay

- **Covers:** FR49
- **Kind:** behavior
- **Depends on:** S12, S13
- **Files:** `apps/client/src/scenes/looks.ts`, `apps/client/src/scenes/avatar.ts`, `apps/client/test/looks.test.ts`, `apps/client/e2e/looks.spec.ts`
- **Change:** 8 dáng dân câu hồ dịch vụ (mũ, áo, ghế nhựa, đồ bên cạnh) vẽ theo `player.look`; trùng dáng trong phòng thì người vào sau dùng bảng màu thay thế theo thứ tự vào; động tác rảnh tay chỉ khi Idle/Waiting, tần suất × chuyển động, tắt ở 0 %; khi kéo chỉ có tư thế kéo.
- **Tests:** `looks.test.ts` ("8 distinct combos", "collision → variant by join order", "no idle anim at motion 0", "no idle anim while fighting"); `looks.spec.ts` ("same look across rooms and reload")
- **Run:** `pnpm -F @fish/client test -- looks && pnpm -F @fish/client test:e2e -- looks`
- **Expected:** exit 0
- **Size:** M

### S22 — Sinh vật hồ chỉ để trang trí

- **Covers:** FR48, BR19
- **Kind:** behavior
- **Depends on:** S12, S13
- **Files:** `apps/client/src/scenes/ambient.ts`, `apps/client/test/ambient.test.ts`, `apps/server/test/determinism.int.test.ts`
- **Change:** AmbientLife đủ danh sách sinh vật FR48 (đàn cá con, cá đớp mồi, rùa, nòng nọc, vịt, cà niễng, lá sen + hoa súng, ếch nhảy khi phao rơi trong 90 px, chuồn chuồn đậu ngọn cần mình khi chờ và bay khi cá cắn, bói cá, cò, bướm), chỉ client, RNG riêng, ≤ 40 sprite, chuyển động × M, đứng yên ở 0 %.
- **Tests:** `ambient.test.ts` ("never calls socket", "M=0 positions unchanged", "frog jumps within 90 px", "all FR48 creatures spawn in 5 min"); `determinism.int.test.ts: "same results with ambient off"` (hai phòng cùng seed, 200 lần quăng)
- **Run:** `pnpm -F @fish/client test -- ambient && pnpm -F @fish/server test:int -- determinism`
- **Expected:** exit 0
- **Size:** M

### S20 — Bot tải, buổi chơi thử, đo NFR

- **Covers:** NFR1, NFR2, NFR3, NFR4, NFR8, NFR10, FR26
- **Kind:** observability
- **Depends on:** S13, S15, S16, S17, S18, S19, S21, S22
- **Files:** `scripts/bots.ts`, `scripts/telemetry-report.sh`, `apps/client/src/ui/debugOverlay.ts`, `artifacts/reviews/fishing-web-verify.md`
- **Change:** `pnpm bots --rooms 4 --per-room 8` mở 32 socket.io-client quăng/kéo ngẫu nhiên; overlay F3 (FPS, RTT, tick, bộ đếm lỗi); script `jq` tính p5 FPS và p95 RTT từ log. Chạy buổi chơi thử 8 client 15 phút trên laptop tham chiếu, 3 trình duyệt, một máy thứ hai trong LAN (và 3 máy LAN tạo tên trong cùng một phút); giữa buổi kill container `app` rồi khởi động lại và so snapshot DB (NFR4); đo `docker compose up` từ repo sạch. Kiểm các log quan sát trong DoD có mặt.
- **Tests:** checklist manual trong `fishing-web-verify.md` cho từng NFR có số đo; `bots.ts --duration 600` không lỗi
- **Run:** `docker compose up --build -d && pnpm bots --rooms 4 --per-room 8 --duration 600 && scripts/telemetry-report.sh`
- **Expected:** CPU server < 70 % một nhân; p5 FPS ≥ 55; p95 RTT < 150 ms; DB khớp sau kill; compose sạch ≤ 5 phút; 3 trình duyệt chơi được ở 1280×720
- **Size:** S

## Order & critical path [S F]

```mermaid
flowchart LR
  S1 --> S11
  S2 --> S3 --> S4 --> S5 --> S6 --> S9
  S3 --> S7 --> S8 --> S9
  S9 --> S10 --> S18
  S10 --> S16
  S9 --> S11 --> S12 --> S13
  S13 --> S16 --> S19
  S13 --> S17
  S13 --> S21
  S13 --> S22
  S9 --> S14 --> S15
  S12 --> S15
  S14 --> S17
  S12 --> S18
  S13 --> S20
  S15 --> S20
  S17 --> S20
  S18 --> S20
  S19 --> S20
  S21 --> S20
  S22 --> S20
```

- Spike S1 chạy song song với S2 ngay từ đầu vì nó là rủi ro kỹ thuật lớn nhất (ADR 0003, NFR1) và không cần code sản phẩm.
- Migration (S2) và config (S3) đi trước vì mọi step đọc bảng và config. Hợp đồng socket (S5) đi trước mọi hành vi qua socket.
- Mô phỏng thuần (S7, S8) không cần DB hay socket, làm song song với S4–S6.
- Sau S12: S13, S15 (khi có S14) và S18 độc lập. Sau S13: S16 (cần thêm S10), S17 (cần thêm S14), S21, S22 độc lập; S19 cần S16. Sau S9: S10 và S14 độc lập.
- Các step "song song" vẫn sửa chung vài file nối (`scenes/LakeScene.ts`, `ui/hud.ts`, `ui/overlay.ts`, `rooms/Room.ts`). S11 và S12 tạo điểm mở rộng nhỏ (đăng ký layer cho LakeScene, đăng ký nội dung lớp phủ, hook sự kiện Room) để các step sau chỉ thêm file mới; vẫn merge từng step một.
- Đường găng: S2 → S3 → S4 → S5 → S6 → S9 → S11 → S12 → S13 → S16 → S19 → S20.
- Người làm một mình đi theo thứ tự S1 → S19, rồi S21, S22, cuối cùng S20 (S21, S22 được tách từ S19 sau review nên giữ số mới, không đánh lại số).

## Environments & prerequisites [S F]

- **Local:** Node 22 LTS, pnpm 9 (`corepack enable`), Docker Desktop + Compose v2, `jq`; Chrome/Firefox/Edge bản mới nhất; Playwright browsers (`pnpm -F @fish/client exec playwright install`).
- **Services:** `docker compose up` (db + app); test tích hợp dùng `docker compose --profile test up -d db-test`, `DATABASE_URL_TEST` trong `.env`.
- **Test data / accounts:** test tự tạo player qua `POST /api/players`. Khi cần trạng thái không đạt được bằng API sớm (mồi trả tiền, đồ cấp cao, xu, cá trong giỏ), dùng helper `apps/server/test/helpers/fixtures.ts` (`givePlayer({coins, bait, gear, basket})`, SQL thẳng vào `db-test`, tạo ở S9) và bản e2e `apps/client/e2e/fixtures/db.ts`. Test thời gian dùng `Clock` giả; mô phỏng dùng seed cố định; `apps/server/test/helpers/pauseDb.ts` (`docker pause/unpause db-test`, tạo ở S2).
- **Phần cứng đo:** laptop tham chiếu NFR1 (4 nhân, 8 GB RAM, GPU tích hợp) cho S1 và S20; một máy thứ hai trong cùng LAN cho FR26.
- **Asset:** chỉ asset CC0 (âm thanh, font, sprite) ghi nguồn trong `apps/client/public/assets/CREDITS.md`.
- **Access / secrets needed:** chỉ `POSTGRES_PASSWORD` trong `.env` (không commit; có `.env.example`).

## Definition of Done [L S F]

- [ ] Mọi AC trong SPEC có test xanh hoặc một bước manual có tên trong `artifacts/reviews/fishing-web-verify.md`
- [ ] `pnpm lint && pnpm typecheck && pnpm -r test && pnpm -F @fish/server test:int && pnpm -F @fish/client test:e2e` exit 0
- [ ] `docker compose up --build` từ repo sạch chơi được trong ≤ 5 phút và truy cập được từ máy khác trong LAN
- [ ] Bảng NFR1–NFR10 có số đo thật từ S20
- [ ] Không có token trong log; cổng 5432 không publish; `.env` không bị commit
- [ ] DESIGN Open question về FPS được đóng bằng số đo S1/S11
- [ ] Log quan sát có mặt khi chơi thử: `rejected_message`, `tick_duration_ms`, cảnh báo `db_errors` / `auth_db_errors` / `save_failed` / `ticks_over_50ms`, `rooms` / `players_online`
- [ ] `.gitignore` chặn `.env`, `node_modules`, `dist`, `test-results`
- [ ] Tag `m0`–`m3` gắn khi xong mỗi milestone
- [ ] Dual-review (`wf:dual-review`) cho mỗi slice trước khi merge

## Risks [L S F]

**Sensitive surface:** token khách (Bearer, chỉ lưu SHA-256, ADR 0002), tên người chơi (bị lọc từ tục), chat (không lưu). Không có mật khẩu, email hay thanh toán. Không có rủi ro H/H; mọi dòng có impact H đều có step giảm thiểu.

| Risk | Likelihood | Impact | Mitigation | Owner | Plan step |
|------|------------|--------|------------|-------|-----------|
| Filter nước Phaser 4 không giữ ≥ 55 FPS trên GPU tích hợp | M | H | Spike trước mọi code client; 3 mức chất lượng và tự hạ cấp theo DESIGN (nửa độ phân giải, rồi bỏ noise, giữ phản chiếu); `waterQuality.test.ts` | Project owner | S1, S11 |
| Phaser 4 ít ví dụ, API khác Phaser 3 | M | M | Bám docs chính thức và migration guide 4.x; spike S1 thử đúng các API cần dùng | Project owner | S1 |
| Lệch xu/cá khi DB lỗi hoặc server chết giữa chừng | M | H | Giao dịch + `FOR UPDATE`, `catchId` idempotent, `shop_requests`, SaveRetrier; test với DB bị pause và kill server | Project owner | S10, S14 |
| Hai tab hay reconnect làm mất `pendingSave` hoặc mua đôi | M | H | PlayerState dùng lại khi attach; thứ tự handshake; test riêng | Project owner | S5, S10, S18 |
| Client gian lận (tự báo cá, sửa lực, spam) | M | M | Server-authoritative (ADR 0001), zod mọi event, rate limit, `onAny` | Project owner | S5, S9 |
| Mô hình kéo và tỉ lệ cá không "giống thật" | H | M | Mọi hệ số trong `config/game.json`; chỉnh khi chơi thử, không cần sửa code | Project owner | S3, S20 |
| Test thời gian và thống kê chập chờn | M | M | Clock giả, seed cố định, khoảng tin cậy rộng trong test 10 000 mẫu | Project owner | S7, S8, S18 |
| So khớp tên tiếng Việt sai (Đ/đ, NFD) | L | M | NFC trước khi lưu; Postgres ICU `und`; test riêng | Project owner | S2, S4 |
| Phạm vi lớn so với một người học | H | M | Milestone M0–M3, mỗi milestone chơi được; mọi FR đều Must nên không tự dời step nào — nếu chậm, hỏi chủ dự án trước buổi chơi thử | Project owner | S1–S22 |
| Migration `0001_init` thiếu ràng buộc (check, unique, ICU) phải sửa sau khi đã có dữ liệu chơi thử | M | M | Test migration up/down/up và ràng buộc trước mọi step khác; sửa sau này bằng migration mới đánh số, không sửa `0001` đã chạy | Project owner | S2 |
| Lộ quyền: xem thẻ người khác phòng, dùng token người khác, token trong log | L | H | Thẻ chỉ cùng phòng (`403 NOT_SAME_ROOM`); token 256-bit, chỉ lưu SHA-256, Bearer + handshake; test log không chứa token | Project owner | S4, S5, S19 |
| Tick server vượt 50 ms khi 4 phòng × 8 người | L | M | Mô phỏng O(1) mỗi ghế, không đọc DB trong tick; log `tick_duration_ms`; bot tải 32 kết nối | Project owner | S9, S20 |
| Dịch vụ bên thứ ba: npm, Docker Hub lúc build; thiếu file asset CC0 lúc chạy | L | M | Lockfile `pnpm-lock.yaml` và image có tag cố định; runtime không gọi ra ngoài; `loaderror` vẽ thay thế | Project owner | S2, S11 |
| XSS qua tên hoặc chat lấy token trong localStorage; payload quá lớn làm treo server | L | H | CSP `default-src 'self'`, chỉ render bằng `textContent`, Fastify `bodyLimit` 4 KB, Socket.IO `maxHttpBufferSize` 4 KB; test payload lớn và tên/chat chứa HTML | Project owner | S2, S5, S16 |
| Tương thích ngược | L | L | Không có: repo mới, chưa có người dùng hay dữ liệu thật | Project owner | — |
| Rollback | L | M | `git checkout <tag m0…m3>` rồi `docker compose up --build`; huỷ migration bằng `pnpm -F @fish/server migrate:down` (script tạo ở S2); gắn tag `m0`–`m3` khi xong mỗi milestone | Project owner | S2 |

## Won't do [S F]

- Hỗ trợ cảm ứng và trình duyệt di động (FR29). Kích hoạt khi bản desktop chạy ổn và có nhu cầu chơi trên điện thoại.
- Mua xu hoặc đồ bằng tiền thật (FR30). Không có kế hoạch.
- Đồ trang trí bán trong cửa hàng (Q13) và tự chọn dáng người (Q76). Kích hoạt khi người chơi muốn tuỳ biến sau buổi chơi thử.
- Hoạt ảnh Rive: người dùng đã bỏ ý này (2026-12-05); nhân vật vẽ bằng sprite và Graphics của Phaser.
- Triển khai ra Internet, tài khoản đăng nhập, giới hạn tạo người chơi theo IP (MVP chỉ chạy LAN, Q39).

## Open questions [L S F]

| Question | Blocks | Owner |
|----------|--------|-------|
| Filter nước Phaser 4 có giữ ≥ 55 FPS trên GPU tích hợp không | no (S1 trả lời; có phương án hạ cấp) | Project owner |
| Hệ số kéo và trọng số độ hiếm có cho cảm giác "giống thật" không | no (chỉnh config khi chơi thử) | Project owner |

## Approval [opt]

- **Approved by:** —
- **Date:** —
