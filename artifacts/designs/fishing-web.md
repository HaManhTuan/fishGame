# DESIGN: Fishing web — câu cá online nhiều người, giống thật

- **Slug:** `fishing-web`
- **Template:** v2
- **Status:** approved
- **Date:** `2026-12-05`
- **Owner:** Project owner
- **SPEC:** `artifacts/specs/fishing-web.md`
- **ADRs:** `docs/adr/0001-server-authoritative-simulation-in-shared-package.md`, `docs/adr/0002-guest-identity-by-hashed-bearer-token.md`, `docs/adr/0003-phaser-4-for-client-rendering.md`

## Summary [S F]

Một monorepo TypeScript (pnpm workspaces) gồm `packages/shared` (cấu hình, giao thức, mô phỏng câu cá thuần với RNG có seed), `apps/server` (Node 22 + Fastify + Socket.IO + PostgreSQL) và `apps/client` (Vite + Phaser 4 cho cảnh hồ, ADR 0003, HTML/CSS cho menu và HUD). Server giữ trạng thái mọi phòng trong bộ nhớ, chạy mô phỏng 20 Hz cho mỗi phòng và ghi mọi thay đổi xu/đồ/giỏ trong giao dịch Postgres trước khi báo client (ADR 0001). Người chơi khách được nhận diện bằng token ngẫu nhiên lưu dạng hash (ADR 0002). Phần rủi ro nhất là cảm giác kéo cá: phải vừa server-authoritative vừa mượt — client dùng cùng code mô phỏng để dự đoán hình ảnh giữa các snapshot. Cố ý để ngoài: mobile, cloud, tài khoản thật, nhiều hồ, lưu chat.

## Design drivers [S F]

| Driver | SPEC id | Design response |
|--------|---------|-----------------|
| Tạo người chơi từ tên, token | FR1, FR2, BR1 | `POST /api/players`; chuẩn hoá NFC rồi kiểm BR1 (độ dài tính theo code point) trong `shared/validation/name.ts`; lưu dạng NFC; unique index `lower(name)` trên DB locale UTF-8/ICU; token 256-bit, lưu SHA-256 |
| Resume bằng token | FR3 | `GET /api/me` + Socket.IO `auth.token`; token sai → 401, client xoá token |
| Danh sách phòng, câu ngay, ≤ 8 | FR4, FR5, FR6, BR9 | `RoomManager` trong bộ nhớ, thao tác phòng tuần tự trên event loop; broadcast `lobby:rooms` khi số người đổi |
| Quăng / chờ / giật / kéo | FR7, FR8, FR9, FR10, BR4, BR5 | State machine `shared/sim/fishing.ts`, tick 20 Hz trên server; client chỉ gửi input |
| Server quyết mọi kết quả | FR11, NFR5 | Schema zod cho mọi thông điệp; handler kiểm trạng thái; không có thông điệp nào chứa loài/cân nặng/xu từ client |
| Giỏ, khoá khi đầy, DB lỗi | FR12, BR3, BR18 | Insert cá trong giao dịch có khoá dòng player + đếm giỏ; trạng thái `Saving` thử lại 30 s |
| Thấy nhau câu | FR13 | Snapshot phòng 20 Hz, chỉ gửi vào room channel của Socket.IO; castRelease phát snapshot ngay (không chờ tick, **không chờ `consumeBait`**: phao bay được phát ở trạng thái Casting, chỉ hẹn giờ cá cắn sau khi commit) để người khác thấy phao trong < 200 ms p95 |
| Một màn hình, câu bằng phím | FR46, FR27, BR20 | Canvas FIT 16:9 + HUD HTML ở mép trên + lớp phủ phải không chiếm phím câu + nút Toàn màn hình (F); Controls chỉ dùng bàn phím cho câu; chuột cho menu và thẻ |
| Thẻ người chơi | FR47 | `GET /api/players/:id/card` kiểm cùng phòng; PlayerCard client |
| Hồ sống động, nhân vật riêng | FR48, FR49 | AmbientLife client-only; Looks theo `players.look` + biến thể màu khi trùng; idle anim chỉ Idle/Waiting, tắt ở M = 0 |
| Vùng xa gần | FR45 | FishingSim tính `zone` từ khoảng cách (lực × tầm cần) trên server; trọng số độ hiếm và cân nặng nhân hệ số vùng; client vẽ dây phao ranh giới ở 10 m và 20 m |
| Lần câu đầu chắc chắn | FR36 | `PlayerState.isBeginner` (chưa có `catch_records`); FishingSim nhận `rules: 'beginner' \| 'normal'` từ server |
| Sổ tay cá | FR37 | `GET /api/fishlog` tổng hợp `catch_records` theo loài của chính player |
| Phản ứng cá hiếm | FR38 | `room:react` / `room:reaction` theo `announceId`, cửa sổ 10 s trong Room |
| Mục tiêu kế tiếp | FR39 | Client tính từ `PlayerView` + `GET /api/config/public` (cấp cao hơn cấp cao nhất đang có; bằng giá thì dây trước) |
| Mồi rút ngắn chờ | FR40 | `baits[].waitFactor` nhân vào `biteWaitSec` trong FishingSim |
| Trợ năng chuyển động / cuốn / giật | FR41–FR43 | `Settings` (localStorage, fallback bộ nhớ); `wideStrike` gửi qua `settings:set` |
| Tín hiệu đa kênh | FR44 | `FeedbackDirector` ánh xạ sự kiện sim → bảng cue hình + âm; test bảo đảm mỗi sự kiện chính có ≥ 1 hình và ≥ 1 âm |
| Làn cố định, không đè nhau | FR35 | LaneLayout (mục UI design): ghế *i* → làn *i* 160 px; phao, dây, cần kẹp trong làn |
| Chat | FR14, BR12 | Token bucket 1 tin/s, ≤ 200 ký tự, lọc từ tục, không lưu |
| Thông báo cá hiếm trong phòng | FR15, BR13 | Sau khi giao dịch landed commit, emit `room:announce` vào đúng room |
| Mua / trang bị / chọn mồi / bán | FR16–FR20, BR6, BR7, BR15, BR16 | `EconomyService` chạy trong giao dịch `SELECT … FOR UPDATE` trên player; hàng đợi lệnh tuần tự mỗi người chơi; chỉ khi ở sảnh hoặc Idle |
| Bảng xếp hạng | FR21, BR14 | Cột `lifetime_earned`; bảng `catch_records` + index `(species_id, weight_g DESC, caught_at)` |
| Giữ ghế 30 s | FR22, BR10 | `SessionRegistry` + timer 30 s mỗi ghế ở trạng thái Held |
| AFK | FR23, BR11 | Mốc `lastInputAt` mỗi người chơi. **Chỉ các event do người chơi gây ra** đặt lại mốc: `activity`, `chat:send`, `shop:*`, `fish:*`, `lobby:*`, `room:*` (gồm `room:react`). `telemetry` và `settings:set` **không** tính. Client gửi `activity` tối đa 1 lần / 10 s khi có chuột/phím trong tab, **kể cả khi đang giữ chuột/Space** (Q65). Bị đá khi đang Charging/Waiting/Bite/Fighting thì Room xử lý như `room:leave`. Kiểm mỗi giây trong tick phòng; không đá khi `pendingSave`. |
| Cấu hình | FR24 | `config/game.json` kiểm bằng zod lúc khởi động; sai → thoát mã 1 với đường dẫn khoá |
| Tab thứ hai | FR25, BR17 | `SessionRegistry` theo playerId: phiên mới thay phiên cũ, tiếp quản ghế |
| Docker Compose, LAN | FR26 | 2 service `db`, `app`; `app` phục vụ client tĩnh + API + socket trên một cổng, bind `0.0.0.0` |
| Bàn phím, tắt tiếng | FR27, FR28 | Menu là HTML thật (button/input, focus order); Space/R ánh xạ trong `input/controls.ts`; mute trong localStorage có fallback bộ nhớ |
| Hiệu ứng mồi và cần | FR31, FR32 | Trọng số độ hiếm × hệ số mồi chốt lúc quăng; config bị zod từ chối nếu không có cơ bản < thường < xịn; tốc độ cuốn theo cấp cần — đều trong config |
| Rời phòng | FR33 | `room:leave` được nhận ở mọi trạng thái câu: huỷ trận như disconnect, giải phóng ghế đồng bộ, broadcast `lobby:rooms`; Saving tiếp tục |
| Thu dây khi chờ | FR34 | `fish:reelIn` (Waiting → Idle) và timer `maxWaitSec` trong FishingSim; mồi đã trừ lúc castRelease không hoàn |
| ≥ 55 FPS với 8 người | NFR1 | Phaser 4 WebGL, một Filter nước, tự hạ cấp khi FPS thấp, atlas ảnh CC0 một texture, ≤ 8 nhân vật + 8 dây vẽ bằng Graphics; không tạo object mỗi frame |
| RTT p95 < 150 ms | NFR2 | Gửi input ngay khi đổi (không gom, `fish:reel` edge-triggered), ack Socket.IO; transport websocket-only |
| 32 kết nối < 70 % CPU | NFR3 | Tick chỉ chạy cho phòng có người; snapshot nhỏ (~200 B/người) |
| Không mất dữ liệu | NFR4 | Mọi thay đổi bền vững commit trước khi ack; trạng thái phòng có thể mất |
| Giới hạn tần suất | NFR6 | Thông điệp game: cửa sổ cố định 1 giây, tối đa 20 (AC-FR11.4 đúng 20 dù rải đều trong giây). Chat: token bucket dung lượng 1, nạp 1/giây (AC-FR14.2). Không giới hạn tạo tên theo IP trong MVP chạy LAN (Q39) |
| Token không lộ | NFR7 | Chỉ lưu hash; logger redact `authorization`, `auth.token`, `handshake.auth.token` |
| Trình duyệt, 1280×720 | NFR8 | Phaser Scale.FIT với khung 1280×720; CSS clamp |
| Tương phản, bàn phím | NFR9 | Token màu đã kiểm ≥ 4.5:1 (mục UI design); focus ring rõ |
| Một lệnh chạy | NFR10 | Multi-stage Dockerfile, migration tự chạy khi `app` khởi động |

## Current state [S F]

Repo mới (`git init` ngày 2026-12-05): chỉ có tài liệu wf (`artifacts/`, `docs/`, `GLOSSARY.md`, `.claude/settings.json`). Chưa có code, bảng, endpoint nào. Không có gì cần giữ tương thích.

## System context [S F]

```mermaid
flowchart LR
  player([Guest player - desktop browser]) -- "HTTP JSON + WebSocket (Socket.IO), LAN, Bearer token" --> app[app container: Fastify + Socket.IO + static client]
  operator([Operator]) -- "docker compose up / sửa config/game.json" --> app
  app -- "TCP 5432, pg pool, mạng nội bộ compose" --> db[(PostgreSQL 16 container)]
  app -- "đọc lúc khởi động" --> cfg[/config/game.json/]
```

- Trình duyệt → app: ranh giới tin cậy chính; mọi dữ liệu từ đây là không tin cậy.
- app → db: chỉ trong mạng compose; cổng 5432 không publish ra host.
- Không có dịch vụ bên ngoài lúc chạy (font và asset CC0 được đóng gói sẵn).

## Components [S F]

| Component | Responsibility | New / changed | Path | Interface |
|-----------|----------------|---------------|------|-----------|
| GameConfig | Schema zod + loader cho `config/game.json` | new | `packages/shared/src/config/` | `loadConfig(path): GameConfig` (throws `ConfigError` với key path) |
| Protocol | Kiểu và schema zod của mọi event socket, mã lỗi | new | `packages/shared/src/protocol/` | `ClientEvents`, `ServerEvents`, `ErrorCode` |
| NameRules | BR1: chuẩn hoá NFC, độ dài theo code point, ký tự, từ tục | new | `packages/shared/src/validation/name.ts` | `validateName(name, profanity): {ok: true, name: nfcName} \| ErrorCode` |
| FishingSim | State machine câu cá, chọn cá, độ căng, cuốn — thuần, RNG có seed | new | `packages/shared/src/sim/` | `createFisher()`, `step(state, input, dtMs, rng, cfg): {state, events}` |
| Rng | PRNG mulberry32 có seed | new | `packages/shared/src/sim/rng.ts` | `rng(seed): () => number` |
| HttpApi | `POST /api/players`, `GET /api/me`, `GET /api/leaderboard`, `GET /api/fishlog`, `GET /api/players/:id/card`, `GET /api/config/public`, static client | new | `apps/server/src/http/` | Fastify routes |
| Auth | Sinh token, hash, xác thực Bearer / socket handshake | new | `apps/server/src/auth/token.ts` | `issueToken()`, `authenticate(token): Promise<Player \| null>` — `null` chỉ khi DB trả lời "không có"; lỗi DB ném `DbUnavailableError`, không bao giờ thành `null` |
| SessionRegistry | Một phiên mỗi player; thay phiên; giữ ghế 30 s. Thứ tự tiếp quản theo **số thứ tự handshake lấy trước khi await xác thực** (không theo lúc xác thực xong). Client nhận `session:replaced` **không tự kết nối lại**, chỉ hiện "Bạn đã mở game ở nơi khác" và nút "Chơi ở đây" | new | `apps/server/src/session/SessionRegistry.ts` | `attach(playerId, socket, seq)`, `detach(socket)` |
| RoomManager | Danh sách phòng, câu ngay, vào/rời, xoá phòng trống (phòng chỉ trống khi không còn ghế Connected lẫn Held; ghế Held tính vào x/8) | new | `apps/server/src/rooms/RoomManager.ts` | `quickPlay(p)`, `join(p, roomId)`, `leave(p)`, `list()` |
| Room | 8 ghế, tick 20 Hz, chạy FishingSim mỗi ghế, snapshot, chat, AFK | new | `apps/server/src/rooms/Room.ts` | `handleInput(playerId, input)`, `tick()` |
| EconomyService | Tạo player, mua, trang bị, chọn mồi, bán, lưu cá — mọi giao dịch DB | new | `apps/server/src/economy/EconomyService.ts` | `buy()`, `equip()`, `selectBait()`, `sell()`, `consumeBait()`, `landFish()` |
| PlayerState | Bản sao trong bộ nhớ của dữ liệu player mà Room và EconomyService cần (cần/dây đang trang bị, mồi đang chọn, số mồi, số cá trong giỏ) **và trạng thái theo player**: `fishing` (Idle hoặc không), `busy` (lệnh shop đang chạy), `pendingSave` (`{catchId, roomId}` khi có cá đang lưu), `isBeginner` (chưa có cá nào trong `catch_records`; nạp khi kết nối, tắt khi `landFish` commit lần đầu), `wideStrike` (từ `settings:set`). Thuộc tầng session, sống theo player chứ không theo ghế hay socket; một bản mỗi player online (giữ tới khi pendingSave xong dù player đã rời) | new | `apps/server/src/session/PlayerState.ts` | `get(playerId): PlayerView`, `onCommitted(playerId, view)` — chỉ EconomyService gọi, sau mỗi COMMIT |
| CommandQueue | Thực thi lệnh của một player tuần tự; lệnh bị nhả khi Db timeout. Chống lặp `shop:*` bằng bảng `shop_requests` trong cùng giao dịch (BR15, Q78): `INSERT … ON CONFLICT DO NOTHING RETURNING`, trùng thì trả ack đã lưu, nên đúng cả khi mất kết nối ở sảnh hay server khởi động lại | new | `apps/server/src/session/CommandQueue.ts` | `enqueue(playerId, requestId?, fn)` |
| SaveRetrier | Giữ và thử lưu cá Saving theo `catchId`, ở mức player (không thuộc Room, sống tiếp khi phòng bị xoá); hết `saveRetrySec` thì chờ lần thử đang chạy kết thúc rồi mới báo (Q68) | new | `apps/server/src/economy/SaveRetrier.ts` | `start(playerId, catch, roomId)`, `onSettled(cb)` |
| RateLimiter | Thông điệp game: cửa sổ cố định 1 s, tối đa 20 mỗi socket (mọi event client kể cả `activity`, `telemetry`, event lạ); chat: token bucket dung lượng 1, nạp 1/s | new | `apps/server/src/security/rateLimit.ts` | `take(key, cost)` |
| Profanity | Chuẩn hoá (lowercase + NFC, **giữ dấu**). Chat: tách từ theo ranh giới Unicode (`\p{L}\p{N}_`), so **nguyên từ** (Q40). Tên: so **chuỗi con** — chặn nếu tên chứa từ trong danh sách (Q47). Dạng không dấu muốn chặn liệt kê riêng trong `config/profanity.json` | new | `packages/shared/src/validation/profanity.ts` | `nameContainsProfanity()` (chuỗi con), `maskProfanity()` (nguyên từ, cho chat) |
| Db | pg Pool (`connectionTimeoutMillis: 2000`, `query_timeout: 2500`), migration SQL đánh số có up/down | new | `apps/server/src/db/` | `withTx(fn)` |
| Client net | Kết nối socket, ack, reconnect, telemetry RTT/FPS | new | `apps/client/src/net/` | `GameClient` |
| LakeScene | Phaser scene: bản đồ hồ nhìn từ sau lưng, 8 làn, dây, phao, cá, dự đoán. Preload bắt `loaderror`: thiếu frame atlas thì vẽ Graphics thay thế, thiếu âm thì AudioBus bỏ qua, thiếu font thì dùng font hệ thống, ghi `warn` (asset CC0 thiếu file) | new | `apps/client/src/scenes/LakeScene.ts` | Phaser.Scene |
| LaneLayout | Đổi (ghế, khoảng cách, độ lệch trang trí) → toạ độ màn hình; kẹp phao và ngọn cần trong làn | new | `apps/client/src/scenes/laneLayout.ts` | `laneRect(seat)`, `floatPos(seat, d, dMax, wobble)`, `rodTip(seat, bend)` — hàm thuần |
| UI overlay | Màn tên, sảnh, HUD trên, lớp phủ cửa hàng / xếp hạng / sổ tay / cài đặt, thẻ người chơi, chat, popup (HTML/CSS đặt trên canvas, co theo khung 16:9) | new | `apps/client/src/ui/` | `mountScreen(name)` |
| FeedbackDirector | Nhận sự kiện sim (của mình và người khác), phát cue hình + âm theo bảng từng pha, nhân thanh chuyển động | new | `apps/client/src/feel/FeedbackDirector.ts` | `on(event, seat, isOwn)`; bảng `feel.ts` |
| AudioBus | Âm thanh: nhóm own/others/ambient, pan theo làn, ducking, mute | new | `apps/client/src/audio/AudioBus.ts` | `play(cue, {pan, gainDb})` |
| WaterLayer | Một Filter Phaser 4: phản chiếu + lệch noise; pool vòng gợn; tự hạ cấp | new | `apps/client/src/scenes/water.ts` | `ripple(x, y, scale)`, `setQuality(level)` |
| AmbientLife | Mây, sương, bèo, cá quẫy xa và sinh vật FR48: đàn cá con, cá đớp mồi, rùa, nòng nọc, vịt mẹ + vịt con, cà niễng, lá sen + hoa súng, ếch (nhảy khi phao rơi trong 90 px), chuồn chuồn (một con đậu ngọn cần mình khi chờ, bay khi cá cắn), bói cá lao xuống, cò bờ xa, bướm; tiếng ve, tiếng ếch. Chỉ client, RNG riêng không seed từ server, không gửi thông điệp; chuyển động nhân M (0 % đứng yên). Ngân sách: ≤ 40 sprite, dùng chung pool gợn (không vào 8 chỗ dành cho dây mình) | new | `apps/client/src/scenes/ambient.ts` | `update(dt, motion)` |
| Settings | Âm thanh, chuyển động, bấm để cuốn, nới cửa sổ giật, dấu "!" | new | `apps/client/src/settings/Settings.ts` | `get()`, `set(k, v)`, `onChange` |
| Controls | Ánh xạ bàn phím (FR27, Q71): Space giữ/nhả (lấy đà, quăng, giật, cuốn; bấm bật theo Settings), R thu dây, 1/2/3 chọn mồi, Enter chat, C/B/N/Esc lớp phủ. Chuột trên canvas chỉ hit-test nhân vật để mở thẻ, không bao giờ phát `fish:*`. Bỏ qua khi focus trong ô chat. Lớp phủ không chiếm phím (BR20, Q75): Space/R vẫn phát `fish:*` khi lớp phủ mở, trừ khi focus đang ở nút/ô trong lớp phủ; F gọi Fullscreen API (`requestFullscreen` / `exitFullscreen`) | new | `apps/client/src/input/controls.ts` | `onPress/onRelease/onReelIn/onShortcut` |
| PlayerCard | Thẻ người chơi (SCR9), tải `GET /api/players/:id/card`, cache 10 s; nút phản ứng khi `announce` của người đó < 10 s | new | `apps/client/src/ui/playerCard.ts` | `open(playerId, anchor)` |
| Looks | Bảng dáng (mũ/áo/ghế/đồ), chọn theo `player.look` (gửi trong `room:joined` / `room:seat`); trùng dáng trong phòng thì người vào sau dùng bảng màu áo/ghế thay thế theo thứ tự vào; động tác rảnh tay tắt ở M = 0, tần suất × M | new | `apps/client/src/scenes/looks.ts` | `lookFor(look, variant)` |

Chiều phụ thuộc: `client → shared`, `server → shared`; `shared` không phụ thuộc gì có I/O. `client` và `server` không import lẫn nhau.

## UI design [S F]

Thiết kế theo skill `frontend-design` (điều kiện duyệt SPEC).

**Chủ đề và người xem.** Thế giới của game là *hồ câu dịch vụ* ven đô Việt Nam: mặt nước xanh rêu, bèo tấm, ô che nắng, ghế nhựa xanh dương xếp dọc bờ, và tấm bảng giá sơn tay đóng trên cột tre ("Câu giải trí — 50k/giờ"). Người xem là người trẻ ngồi trước máy tính; việc chính của giao diện là đưa họ ra mép nước thật nhanh, rồi để họ đọc được dây câu.

**Bản nháp đầu và chỉnh sửa.** Bản nháp đầu là hồ ban đêm nền xanh đen với một màu nhấn neon — đó đúng là mặc định "nền tối + một màu chói", hợp với bất kỳ game nào. Đã bỏ: chuyển sang *ban ngày nắng gắt*, màu lấy từ đồ vật thật ở hồ câu. Bản nháp đầu cũng chia cửa hàng thành các thẻ bo góc giống nhau; đã bỏ để cửa hàng thành *tấm bảng giá sơn tay* — đây là chỗ duy nhất dồn sự táo bạo. Mọi thứ khác giữ yên.

**Màu**

| Token | Hex | Dùng cho | Tương phản |
|-------|-----|----------|------------|
| `--nuoc-ho` (nước hồ) | `#2F6B5C` | mặt nước, nền thanh độ căng | chữ `#F3F6F4` trên nền này 6.1:1 |
| `--beo-tam` (bèo tấm) | `#A9C93F` | độ căng an toàn, điểm ghế còn trống | chỉ dùng như màu khối, không làm nền chữ |
| `--ghe-nhua` (ghế nhựa xanh) | `#1E56B5` | nút hành động chính, focus ring | chữ trắng 6.6:1 |
| `--son-do` (sơn đỏ biển hiệu) | `#B8352B` | chỉ cho nguy hiểm: độ căng sát ngưỡng, "Đứt dây!", lỗi | chữ trắng 5.6:1 |
| `--voi-trang` (vôi trắng) | `#F3F6F4` | nền panel (trắng hơi xanh, không phải kem) | mực trên nền này 15:1 |
| `--muc` (mực) | `#1A2421` | chữ | — |

**Chữ.** `Be Vietnam Pro` (thiết kế cho tiếng Việt, dấu chuẩn) cho toàn bộ giao diện, số dùng `font-variant-numeric: tabular-nums` để xu và kg không nhảy. `Patrick Hand` (có bộ dấu tiếng Việt) chỉ dùng cho chữ "sơn tay": tiêu đề và giá trên bảng giá cửa hàng, tên loài trong popup kết quả, tên phòng. Cả hai tự host bằng `@fontsource` (chạy LAN không cần Internet). Thang chữ 14 / 16 / 20 / 28 / 40 px, giao diện chữ thường kiểu câu (sentence case), không viết hoa toàn bộ nhãn.

**Bố cục.** Khung 1280×720, căn trái cho mọi panel chữ.

Sảnh (SCR2) — tấm bản đồ hồ chiếm nền, danh sách phòng là một cột bên trái; mỗi phòng hiện 8 chấm ghế (đầy = màu ghế nhựa, trống = bèo tấm) cạnh chữ "5/8", vì số ghế là thông tin thật chứ không phải trang trí:

```
+----------------------------------------------------------+
| Tuan_99            1 240 xu          [Âm thanh] [Xếp hạng]|
|                                                          |
|  [ Câu ngay ]                                            |
|                                                          |
|  Phòng #1   ●●●●●○○○  5/8   [Vào]     (bản đồ hồ mờ      |
|  Phòng #2   ●●●●●●●●  8/8   đầy        làm nền, nắng)     |
|  Phòng #3   ●●○○○○○○  2/8   [Vào]                         |
|                                                          |
|  [ Cửa hàng ]                                            |
+----------------------------------------------------------+
```

Phòng câu (SCR3) — **góc nhìn từ sau lưng người câu, chia làn** (Q42). Camera đứng sau bờ, nhìn ra hồ theo góc 3/4: bầu trời và bờ xa ở trên, mặt nước ở giữa, bờ gần và lưng 8 người câu ở dưới. Ai cũng quay lưng về phía người chơi và chĩa cần **về phía trước (lên trên màn hình)**, không ai quăng sang ngang.

```
+----------------------------------------------------------+  y=0
|[Phòng #1][1 240 xu][Giỏ 6/20][Mồi thường 9 ①②③]          |  HUD trên: chip + nút
|         [Cửa hàng C][Xếp hạng B][Sổ tay N][Cài đặt Esc][Rời]|  (HTML, mở lớp phủ phải)
|  trời + bờ xa, cò      (dải thông báo cá hiếm ở đây)       |
|----------------------------------------------------------|  y=170 đường chân trời
| ~~~o~~~~|~~~~~~~~|~~vịt~~~|~~~o~~~~|~~~~~~~~|~~~~~~~~|... |  xa: phao nhỏ (scale 0.5)
| ~~~|~~~~|~~~o~~~~|~~~~~~~~|~~~|~~~~|~~~~o~~~|~lá sen~|... |  dây phao ranh giới 20 m
| ~~~|~~~~|~~~|~~~~|~~~~~~~~|~~~|~~~~|~~~~|~~~|~~~~~~~~|... |  gần: phao to; dây phao 10 m
|   /     |   /  (vòng đo lực / độ căng trên đầu BẠN)  |    |  ngọn cần trong làn
| [Tuấn]  | [Lan]  |        | [Bạn]  | [Hoà]  |        |... |  bảng tên trên đầu
|  nón lá | khăn   |  ghế   | tai bèo| mũ BH  |        |    |  lưng người câu, mỗi người một dáng
|  ghế đỏ | ghế xếp|  trống | ghế đỏ | ghế đẩu| ...    |    |  ghế + đồ cạnh ghế
| chat (Enter) ▸ …                                          |  y=720 (bờ tới đáy)
+----------------------------------------------------------+  y=720
```

Bố cục làn (`apps/client/src/scenes/laneLayout.ts`, hàm thuần, có unit test):

- **Một màn hình (FR46, Q70).** Canvas 1280×720 được co giãn vừa cửa sổ theo 16:9 (viền nếu khác tỉ lệ, `Scale.FIT`), trang không bao giờ cuộn. HUD là lớp HTML đặt trên canvas: hàng chip và nút ở mép trên (font-size theo tỉ lệ khung), lớp phủ cửa hàng / xếp hạng / sổ tay / cài đặt trượt vào từ bên phải (27 em) và cảnh vẫn chạy phía sau; mỗi lúc chỉ một lớp phủ.
- **Làn cố định.** Cảnh 1280×720 (bờ kéo tới đáy khung), chia 8 làn dọc, mỗi làn 160 px. Ghế số *i* luôn ở làn *i*, kể cả khi kết nối lại hay tiếp quản tab. Ghế trống vẫn vẽ ghế nhựa không người, nên phòng không bao giờ "giật" bố cục khi có người vào hoặc ra.
- **Nhân vật (FR49, Q74).** Sprite nhìn từ sau lưng, **rộng 96–110 px, cao khoảng 150 px**, ghép từ các phần theo ghế: mũ (nón lá, mũ tai bèo, mũ lưỡi trai ngược, mũ bảo hiểm nửa đầu, khăn trùm, đầu trần + khăn vắt vai), áo (ba lỗ, áo khoác chống nắng, sơ mi kẻ, áo thun), ghế (nhựa đỏ / xanh có lưng tựa che nửa lưng người ngồi, ghế xếp vải, ghế đẩu gỗ) và đồ cạnh ghế (bình trà đá, xô mồi, vợt, đài, phích); dáng gắn với người chơi (`players.look`, Q76), trùng trong phòng thì người vào sau đổi màu áo và ghế, nên không hai ghế nào giống nhau. Động tác rảnh tay (gãi đầu, uống nước, ngoái nhìn, 1.6 s, mỗi 7–15 s chia cho M) chỉ khi Idle/Waiting và tắt ở M = 0 (Q80); căn giữa làn, nên giữa hai người luôn còn ≥ 50 px; ghế lệch dọc ±6 px theo seed để hàng ghế không đều như bảng. Cần mặc định nghiêng lên phía trước. Khi cá cắn hoặc kéo, cần cong và lắc trong làn của mình. Ngọn cần có thể lệch tối đa ±40 px khỏi tâm làn.
- **Khoảng cách → vị trí.** Khoảng cách quăng `d` (0 … `dMax` = tầm của cần cấp 3, 32 m, cố định cho mọi người để cùng một khoảng cách luôn ở cùng một độ cao) được đổi ra toạ độ dọc: `y = 600 − (600 − 190) · (d / dMax)^0.8`; tỉ lệ vẽ gợn nước `scale = 1 − 0.5 · d / dMax`; **phao của mình không nhỏ hơn 0.7** để luôn đọc được. Quăng xa thì phao lên cao và nhỏ đi, quăng gần thì phao ở thấp và to. Không có trục ngang nào phụ thuộc vào lực quăng.
- **Phao không ra khỏi làn.** Toạ độ ngang của phao = tâm làn + độ lệch chỉ để trang trí (cá vùng vẫy, gió), luôn bị kẹp trong `tâm ± 60 px`. Server vẫn chỉ mô phỏng một chiều (khoảng cách). Độ lệch ngang chỉ có ở client và sinh từ seed của ghế, nên mọi người trong phòng thấy giống nhau.
- **Dây không cắt nhau.** Dây là đường cong từ ngọn cần tới phao. Cả hai đầu đều nằm trong làn, và đường cong (điểm điều khiển nằm giữa hai đầu) không vượt ra ngoài phần làn giữa hai đầu đó. Vì vậy hai dây của hai làn khác nhau không bao giờ chạm nhau.
- **Thứ tự vẽ và nổi bật.** Vẽ từ xa tới gần: nước → phao và dây người khác (bão hoà 60 %, tương phản thấp, nét 1.5 px — xem "8 người cùng cảnh") → **phao và dây của bạn** (nét 2 px, viền sáng 1 px, luôn trên cùng) → nhân vật → tên. Ghế của bạn có vòng `--ghe-nhua` dưới ghế và nhãn "Bạn". Thông báo cá hiếm nằm ở dải trời, không che làn nào.
- **Tên.** Mỗi tên dài tối đa 16 ký tự, 14 px, trên bảng tên ngay trên đầu (viền trái màu ghế; của mình là chip màu ghế "Bạn"). 16 ký tự rộng khoảng 128 px, vừa trong 160 px. Nếu font đo ra rộng hơn 150 px thì cắt bằng "…" (tên đầy đủ vẫn có trong `aria-label`).
- **HUD chỉ ở mép trên.** Chip và nút nằm trong dải trời (y < 60), không đặt gì lên mặt nước. **Một vòng đo** hình cung trên đầu nhân vật của mình: khi lấy đà hiện lực (vạch ở 10 m và 20 m, nhãn "14 m, vùng giữa"), khi kéo hiện độ căng (bèo tấm → vàng → sơn đỏ, vạch 85 %, nhãn "Dây sắp đứt, nhả Space"); ở 0 % chuyển động chỉ đổi màu, không nhấp nháy.
- **Chuột chỉ để xem (FR47).** Bấm vào nhân vật (vùng ±52 px quanh tâm làn, từ bảng tên xuống bờ) mở thẻ người chơi (SCR9) neo trên đầu người đó; bấm chỗ khác hoặc Esc thì đóng. Bấm lên mặt nước không làm gì.

### Trải nghiệm phòng câu: góc nhìn, chiều sâu và cảm giác từng pha

Nguồn: `artifacts/research/fishing-web-experience-research.md` (cited, 2026-12-05) và các câu trả lời Q42, Q52–Q58. Đây là phần giữ chân người chơi nên mọi con số dưới đây là giá trị ban đầu, để trong `apps/client/src/feel/feel.ts` (client) hoặc `config/game.json` (server), sẽ chỉnh trong buổi chơi thử.

**Ý tưởng chủ đạo.** Mỗi pha câu mang một cảm xúc riêng (research §D, Aversa 2018): **chờ thì thư thái, cá cắn thì giật mình, kéo thì căng thẳng, cá lên bờ thì sướng**. Cảnh tĩnh và dịu để lúc cá cắn trở thành cú ngắt nhịp rõ ràng. Mọi hiệu ứng phải có lý do vật lý: nước bắn vì phao rơi, cần cong vì cá kéo, không có lấp lánh nơi không có gì phát sáng (Kelly 2014, game hướng "giống thật"). Hiệu ứng màu mè chỉ dồn vào đúng một chỗ: khoảnh khắc cá hiếm lên bờ.

**Camera và bố cục chiều sâu (Q42, Q58).**

- Camera **cố định**: không zoom, không pan, không có chuyển động camera nào mà người chơi không tự gây ra (GAG, XAG 117, MDN). Muốn nhấn mạnh thì làm trong làn của mình.
- **Chân trời cao** ở y ≈ 170 trên 720, nên mặt hồ chiếm khoảng 65 % khung hình, đúng nơi mọi thứ diễn ra.
- Dùng **bốn tín hiệu chiều sâu cùng lúc** (research §A cần ít nhất ba):
  - **Tỉ lệ:** phao và gợn nước từ 1.0 ở gần xuống 0.5 ở xa.
  - **Độ cao trên màn:** công thức `y` của LaneLayout.
  - **Phối cảnh khí quyển:** dải nước xa giảm 35 % tương phản và 30 % bão hoà, ám về màu trời `#BFD8E0`. Không làm mờ.
  - **Che khuất:** bờ gần và nhân vật đè lên mặt nước.
- **Lớp trôi chậm** để camera cố định vẫn thấy cảnh sống: mây (3 lớp, 2 / 5 / 9 px/s), hàng cây bờ xa đứng yên, sương mỏng dải xa (4 px/s), bèo tấm nhún theo sóng.

**Mặt nước (Q56, Phaser 4).**

- Đúng **một Filter** trên lớp nước (không đặt trên camera):
  - Phản chiếu bầu trời và hàng cây xa, lật qua mép nước.
  - Lệch toạ độ bằng texture noise chạy theo thời gian. Biên độ giảm theo khoảng cách và nhân với thanh chuyển động.
- **Gợn nước:** pool tối đa 24 sprite vòng tròn giãn ra (không mô phỏng gợn toàn màn hình), tỉ lệ theo độ sâu. Lúc phao rơi có 2 vòng, cá cắn có 3 vòng to hơn, cá quẫy khi kéo có 1 vòng.
- Đây là phần tốn nhất, xem ngân sách hiệu năng bên dưới.

**8 người cùng cảnh: mình nổi bật, người khác lùi lại (research §B).**

- **Thứ bậc bằng độ bão hoà, độ sáng và ánh viền, không chỉ độ mờ:** nhân vật, cần, dây và phao của mình có **ánh viền ấm** (rim light 1–2 px theo hướng nắng), vòng `--ghe-nhua` dưới ghế và nhãn "Bạn" màu ghế; người khác giảm 40 % bão hoà và độ sáng. Một test chụp ảnh xám đo độ sáng để bảo đảm thứ bậc (AC-FR44.6).
  - Của mình: màu đủ, viền sáng 1 px quanh nhân vật và phao, dây 2 px.
  - Của người khác: bão hoà 60 %, tương phản thấp hơn, dây 1.5 px.
  - Nền có tương phản thấp nhất.
  - Kiểm bằng ảnh xám: nhân vật, phao và dây của mình phải đậm nhất.
- **Màu nhận diện:** mỗi ghế một màu gọi tên được (đỏ son, cam, vàng chanh, lục lá, lam trời, chàm, tím cà, hồng sen), dùng cho viền bảng tên, vạch làn trên bờ và một dải nhỏ trên phao. **Đầu phao của mình luôn cố định màu cam đỏ `#FF5A1F` với dải trắng**, ≥ 3:1 so với mặt nước ở mọi khoảng cách (NFR9, AC-FR44.6). Đầu phao người khác là xám trung tính kèm dải màu ghế nhỏ. Không có tín hiệu nào chỉ dựa vào màu.
- **Bảng tên:** tên của người khác mờ còn 50 % sau 4 giây không có sự kiện, sáng lại khi họ quăng, cá cắn hay lên cá.
- **Âm thanh (Q62):** cá cắn của người khác **không phát tiếng**; gợn của họ chỉ một vòng ở 35 % độ đậm. Tiếng cá lên bờ và kèn cá hiếm của người khác nhỏ hơn 12 dB và pan stereo theo làn, `pan = (tâm làn − 640) / 640 × 0.8`. Pool gợn nước dành riêng 8 chỗ cho dây của mình để sự kiện người khác không đẩy mất gợn của mình.

**Từng pha câu: cảm xúc, hình, âm, chuyển động (FR44).** "×M" nghĩa là biên độ nhân với thanh chuyển động (FR41). Mọi khoảnh khắc chính có ít nhất một tín hiệu hình và một tín hiệu âm, không bao giờ chỉ dựa vào màu.

| Pha | Cảm xúc | Hình (của mình) | Âm | Số liệu ban đầu |
|-----|---------|-----------------|----|-----------------|
| Lấy đà | chờ đợi | Cần ngả ra sau tỉ lệ với lực. **Vòng cung lực** trên đầu nhân vật, nằm trong làn, có vạch ở mốc 10 m và 20 m (ranh giới vùng) theo tầm cần đang dùng. | Tiếng "cạch" của cuộn, cao dần theo lực; tiếng "tích" khi chạm 100 % | Đủ 100 % sau 1.2 s, giữ ở 100 % |
| Bay | buông | Phao bay theo cung, ease-out quad; dây tuôn ra (Rope). | "Vút" | 450–700 ms theo khoảng cách |
| Phao rơi | ổn định | 8–12 hạt nước bắn, 2 vòng gợn, tất cả theo tỉ lệ độ sâu | "Tõm" nhẹ (khác tiếng cá cắn) | Hạt sống 400 ms |
| Chờ | thư thái | Phao nhún theo sin 1.2 Hz, ±2 px ×M. Thỉnh thoảng có 0–2 lần rỉa mồi: phao giật **tối đa 30 % biên độ của lần cắn**, tỉ lệ theo độ sâu, không vòng gợn, không giật câu được. | Nền: chim, gió, nước vỗ bờ ở −18 dB; lần rỉa có tiếng "tách" rất nhỏ (chỉ của mình) | Không rỉa ở luật người mới (FR36) |
| Cá cắn | giật mình | Phao chìm 60 % trong 120 ms, 3 vòng gợn to, ngọn cần chúi xuống. **Các làn khác tối −15 % bằng gradient mềm, quanh phao mình có vệt nắng loé (sun glint) mềm** (chuyển trong 200 ms; không dùng khung chữ nhật cứng). Vòng đếm ngược co dần quanh phao cho thấy cửa sổ giật còn bao lâu. Có thể bật thêm dấu "!". | "Tõm" trầm **kèm tiếng "lách" 1–3 kHz** để loa laptop vẫn nghe rõ; âm nền giảm 6 dB | Cửa sổ 900 ms, nới 1.5 s nếu bật (FR43) |
| Giật trúng | đã tay | **Dừng hình 60 ms** (chỉ ở client); **chỉ cần, dây và phao của mình rung** (trauma 0.3 ×M), không rung cả màn hình; cần cong gắt, dây căng thẳng | "Tách" của cuộn khoá | Dừng hình không ảnh hưởng server |
| Kéo | căng thẳng | **Một giá trị** `t = độ căng / sức chịu dây` điều khiển tất cả: góc cong cần 0–35°; dây trắng → hổ phách → đỏ và dày dần 1.5 → 2.5 px; vòng đo độ căng trên đầu nhân vật. Bóng cá dưới nước lớn dần khi cá lại gần, đoán được cỡ cá nhưng chưa biết loài. Cá quẫy thì nước bắn ở vị trí phao. | Tiếng kẽo kẹt, cao độ 0.8–1.4 và âm lượng tăng theo `t`; tiếng lách cách của cuộn theo tốc độ cuốn | Tốc độ cuốn và nhả khác nhau rõ (FR10) |
| Sắp đứt (`t` > 0.85) | nguy hiểm | Dây rung 2 px ở 18 Hz ×M, vòng đo nhấp nháy ×M, rung cần trauma 0.15 ×M; **ở 0 % chuyển động: dây và vòng đo chuyển đỏ tĩnh kèm biểu tượng cảnh báo** | Kẽo kẹt nhanh gấp đôi | Ngưỡng 0.85 |
| Đứt dây | hụt hẫng | Dây bật về như lò xo trong 250 ms, phao trôi đi và mờ dần trong 1 s, rung 0.5 ×M, popup "Đứt dây!" | "Phựt" | — |
| Cá lên bờ | sướng | Cá vọt khỏi nước bay về phía nhân vật trong 500 ms, có co giãn (squash-stretch), nước bắn, **dừng hình 80 ms**. Thẻ kết quả trượt lên **trong làn mình, ngay trên đầu nhân vật, rộng ≤ 152 px** (không che làn khác) với tên loài (Patrick Hand), cân nặng đếm từ 0 lên trong 600 ms, và giá. | "Ào" + tiếng "ting" ngắn | — |
| Cá hiếm / huyền thoại | khoe | Như cá lên bờ, cộng thêm: thẻ có viền và nhãn chữ theo độ hiếm. Hiếm là lam trời. Huyền thoại là vàng kim, có vệt sáng chạy chậm qua thẻ. Dải thông báo trên trời cho cả phòng, ba nút phản ứng (FR38). | Kèn ngắn riêng cho mỗi độ hiếm | Độ hiếm luôn có chữ, không chỉ có màu |

**Tiền cảnh và cảnh sống (Q57).**

- **Tiền cảnh che khuất** để tạo chiều sâu thật (tín hiệu thứ tư) và bản sắc hồ câu dịch vụ: ô che nắng cứ hai làn một cái (cán ở ranh giới làn, tán trên đầu người ngồi, vẽ sau lưng nhân vật), bụi sậy và xô nhựa ở mép bờ; bảng giá sơn tay đặt trên bờ xa để không che làn nào. Tất cả là sprite trong atlas, không tốn shader, và không bao giờ che phao hay mặt nhân vật.
- **Ghế trống không chết:** ghế trống có đồ vật (xô, nón lá, con chó nằm ngủ), và cá quẫy xa ưu tiên rơi vào làn trống. Phòng 1–2 người vẫn có sự sống.

- Hai con chuồn chuồn bay theo đường cong qua dải trời và mép nước xa, không bao giờ bay qua phao.
- Cá quẫy ở vùng xa mỗi 20–40 s, tạo một vòng gợn nhỏ.
- Bèo tấm nhún; ô che nắng và cờ bảng giá lay nhẹ theo gió ×M.
- Mọi thứ này chỉ ở client và không mang thông tin chơi, nên không bao giờ giống tín hiệu cá cắn.

**Phút đầu tiên của người mới (FR36, research §F).**

- **Không có màn hướng dẫn.** Ba gợi ý ngắn **vẽ ngay trên làn của mình** (không đặt ở HUD), **gắn với trạng thái câu chứ không đếm số lần**, mỗi gợi ý chỉ hiện một lần (nhớ trong localStorage):
  1. "Giữ Space để lấy đà, nhả để quăng", hiện tới khi quăng lần đầu.
  2. "Phao chìm thì bấm Space!", hiện trong lần chờ đầu.
  3. "Giữ Space để cuốn, nhả khi dây đỏ", hiện trong lần kéo đầu.
- Kèm luật người mới của server (FR36, Q60): cá cắn sau đúng 3 s, cá thường ≤ 1 kg, cửa sổ giật 1.5 s, quăng tối đa 40 % tầm, cuốn ×2, cá vùng vẫy đúng một lần để dạy nhả dây, không đứt dây, không trừ mồi. Mục tiêu: cá đầu tiên vào giỏ ≤ 25 s kể từ khi vào phòng (AC-FR36.5), nằm trong 30 s của G1.

**Lý do quay lại (FR37–FR40, BR19).**

- **Sổ tay cá (SCR7):** trình bày như một cuốn sổ ghi cá giấy kẻ ô ly của hồ câu dịch vụ. Loài chưa câu được là bóng đen kèm "?", loài đã câu có kỷ lục và số con.
- **Gợi ý mục tiêu kế tiếp** ngay trong kết quả bán (FR39), dùng cùng động từ với nút cửa hàng.
- **Mồi tốt rút ngắn thời gian chờ** (FR40). Đây là lý do mua mồi rõ ràng nhất mà không cần kéo dài thời gian chờ của mồi cơ bản.
- **Đạo đức (BR19):** tỉ lệ cố định, không kéo dài thời gian chờ, không có bộ đếm phạt khi rời game.

**Cài đặt (SCR8: FR28, FR41–FR43).**

- Tắt hoặc mở âm thanh.
- **Chuyển động** từ 0 đến 100 %. Mặc định là 0 % nếu `prefers-reduced-motion: reduce`, ngược lại 100 %. Ở 0 %: không rung màn hình, làn không nhấp nháy (vẫn sáng hoặc tối tĩnh), nước chỉ còn phản chiếu tĩnh, vòng gợn mờ tại chỗ không giãn ra. Dừng hình và cá bay lên vẫn giữ vì đó là thông tin.
- **Bấm để cuốn.**
- **Nới cửa sổ giật:** gửi lên server bằng `settings:set`.
- **Hiện dấu "!" khi cá cắn.**

**Công bằng khi canh giờ giật (FR9, FR43).** Phao nhúng hiện trên máy người chơi chậm hơn server khoảng nửa RTT cộng một nhịp tick. Vì vậy server chấm cú giật theo thời điểm nhận được, cho phép trễ thêm `min(RTT / 2 + 50 ms, 150 ms)`, với RTT **do server đo** (thời gian ack của snapshot / ping Socket.IO, trung bình trượt), không bao giờ lấy từ `telemetry` của client sau khi cửa sổ đóng. Mạng LAN chậm hơn cũng không ăn mất cửa sổ giật, còn thời gian nới thêm thì có giới hạn nên không lạm dụng được.

**Ngân sách hiệu năng (NFR1, research §A/E).**

- Tối đa **một** lượt Filter toàn vùng, là lớp nước.
- Một atlas, hạt và gợn nước dùng pool (≤ 200 hạt, ≤ 24 vòng). Dây vẽ bằng một Graphics chung (8 đường cong) hoặc Rope.
- Mục tiêu GPU < 8 ms/khung trên máy tham chiếu (GPU tích hợp).
- **Tự hạ cấp** (không phải tuỳ chọn người dùng, Q55 không chọn preset Thấp): nếu FPS p5 < 57 trong 5 s (trên ngưỡng 55 của NFR1) thì vẽ lớp nước ở nửa độ phân giải; vẫn thấp thì tắt lệch noise, chỉ giữ phản chiếu.
- Kiểm fill-rate bằng cách thu nhỏ cửa sổ. Backbuffer cố định 1280×720 (không nhân devicePixelRatio); chữ (tên, thẻ) vẽ ở resolution 2 hoặc bằng lớp HTML để vẫn nét.
- **Spike trước tiên:** ticket đầu của PLAN dựng Filter nước Phaser 4 + 8 làn + 200 hạt trên máy tham chiếu (GPU tích hợp) và đo FPS p5; không đạt thì hạ còn phản chiếu tĩnh trước khi xây tiếp.

Sổ tay cá (SCR7) — cuốn sổ giấy kẻ ô ly, chữ `Patrick Hand`, mỗi loài một ô: bóng đen + "?" khi chưa câu được, khi đã câu thì hình cá, độ hiếm (chữ + màu), "Kỷ lục 2.4 kg", "3 con". Cài đặt (SCR8) — panel `--voi-trang` một cột, thanh trượt và công tắc là phần tử HTML thật để Tab/Enter dùng được.

Cửa hàng (SCR4) — một tấm bảng gỗ sơn trắng, chữ `Patrick Hand` màu mực, giá viết tay; ba hàng *Cần*, *Dây*, *Mồi*, mỗi hàng 3 cấp; món đang dùng có vòng sơn đỏ khoanh quanh như người bán khoanh phấn. Tab *Bán* là "cái cân": danh sách giỏ với kg và xu, nút "Bán hết" ở cuối.

**Nguyên tắc**

- Khoảnh khắc chuyển động có dàn dựng: phao nhúng + ngọn cần cong khi cá cắn, và cá vọt khỏi nước khi lên bờ (xem bảng từng pha). Menu chỉ chuyển động để trả lời thao tác (mở / đóng / xác nhận).
- Màu đỏ chỉ để báo nguy hiểm; mọi hành động chính dùng xanh ghế nhựa.
- Chữ nói điều người chơi làm: "Câu ngay", "Bán hết", "Thu dây" — nút và thông báo dùng cùng động từ ("Bán hết" → "Đã bán 6 con, +145 xu").
- Lỗi chỉ ra cách sửa: "Không đủ xu — cần thêm 100 xu", "Giỏ đầy — vào cửa hàng bán cá".
- Focus ring 3 px `--ghe-nhua`, offset 2 px trên mọi phần tử bấm được; thanh chuyển động (FR41, mặc định theo `prefers-reduced-motion`) điều khiển gợn nước, rung và nhấp nháy.
- Không dùng: nhãn viết hoa giãn chữ, thẻ bo góc giống nhau có bóng mờ, mũi tên "→" sau chữ nút, font monospace cho số.

Chữ hiển thị trong danh sách phòng tách "Phòng #1" và "5/8" thành hai cột; `aria-label` của dòng là "Phòng #1 — 5/8" để giữ nội dung AC-FR4.1.

## Key flows [S F]

### UC1 — Vào game bằng tên khách

```mermaid
sequenceDiagram
  actor V as Visitor
  participant C as Client
  participant API as HttpApi
  participant E as EconomyService
  participant DB
  C->>C: localStorage có token?
  alt có token
    C->>API: GET /api/me (Bearer)
    alt token hợp lệ
      API-->>C: 200 {player}
    else không khớp
      API-->>C: 401 UNAUTHORIZED
      C->>C: xoá token, hiện SCR1
    else DB lỗi
      API-->>C: 503 SERVER_ERROR
      C->>C: giữ token; "Lỗi máy chủ, thử lại sau" + nút Thử lại (AC-FR3.4)
    end
  else không token
    V->>C: gõ tên, Enter
    C->>API: POST /api/players {name}
    API->>API: 409 nếu có Bearer hợp lệ (Q41); validateName (BR1)
    alt tên sai
      API-->>C: 400 NAME_LENGTH / NAME_CHARS / NAME_PROFANE
    else hợp lệ
      API->>E: createPlayer(name)
      E->>DB: BEGIN; INSERT players; INSERT owned_gear (rod 1, line 1); COMMIT
      alt unique lower(name) vi phạm
        DB-->>E: 23505
        API-->>C: 409 NAME_TAKEN
      else DB không sẵn sàng
        API-->>C: 503 SERVER_ERROR
      else ok
        API-->>C: 201 {token, player}
        C->>C: lưu token, mở socket, vào SCR2
      end
    end
  end
```

### UC2 — Vào một phòng

```mermaid
sequenceDiagram
  actor P as Player
  participant C as Client
  participant S as Socket handler
  participant RM as RoomManager
  P->>C: Câu ngay
  C->>S: lobby:quickPlay (ack)
  S->>RM: quickPlay(player)
  RM->>RM: phòng còn chỗ đông nhất, hoà → id nhỏ hơn; không có → tạo
  RM-->>S: {roomId, seat}
  S-->>C: ack {ok, roomId, seat, snapshot}
  S-->>C: lobby:rooms (broadcast sảnh)
  alt chọn phòng cụ thể đã đầy
    C->>S: lobby:join {roomId}
    S-->>C: ack {ok:false, code: ROOM_FULL}
  end
```

### UC3 — Câu một con cá

```mermaid
sequenceDiagram
  actor P as Player
  participant C as Client
  participant R as Room (tick 20 Hz)
  participant E as EconomyService
  participant DB
  P->>C: giữ Space
  C->>R: fish:castStart
  R->>R: guard Idle, không pendingSave, không busy, giỏ < sức chứa, còn mồi (đọc PlayerState, đồng bộ, không await)
  alt giỏ đầy / hết mồi / đang lưu cá
    R-->>C: error BASKET_FULL / NO_BAIT / SAVING
  end
  P->>C: nhả
  C->>R: fish:castRelease {power}
  R->>R: Casting (generation g)
  R-->>C: room:snapshot (phao bay) cho cả phòng, ngay
  R->>E: consumeBait (nếu không phải mồi cơ bản và rules ≠ beginner)
  E->>DB: UPDATE bait_stock SET uses = uses-1 WHERE uses > 0
  R->>R: nếu generation vẫn = g: Waiting, hẹn giờ cá cắn (RNG server); khác thì bỏ
  R-->>C: room:snapshot (phao chạm nước) cho cả phòng
  R->>R: chọn loài/cân nặng theo trọng số × mồi (FR31)
  R-->>C: snapshot state=Bite (phao nhúng)
  P->>C: click / Space
  C->>R: fish:strike
  alt trong cửa sổ giật
    R->>R: Fighting
    loop mỗi tick
      opt holding đổi (bấm hoặc nhả)
        C->>R: fish:reel {holding}
      end
      R->>R: tính độ căng, khoảng cách (FR10, FR32)
      R-->>C: snapshot {tension, distance}
    end
    alt độ căng > sức chịu dây
      R-->>C: fish:result lineBroken
    else khoảng cách = 0
      R->>R: catchId = randomUUID() (một lần), Saving
      R->>E: landFish(catchId, fish)
      E->>DB: BEGIN; lock player; INSERT catch_records ON CONFLICT (id) DO NOTHING; INSERT basket_fish ON CONFLICT (catch_id) DO NOTHING; COMMIT
      alt commit ok (kể cả conflict = đã lưu ở lần trước)
        R-->>C: fish:result landed {species, weightG, price}
        opt hiếm / huyền thoại
          R-->>C: room:announce (cả phòng)
        end
      else DB lỗi
        R-->>C: fish:result saving
        R->>E: SaveRetrier.start(catchId): landFish mỗi 2 s tới 30 s, không thuộc Room; hết 30 s thì chờ lần thử đang chạy xong
        alt lưu được
          R-->>C: fish:result landed
          opt hiếm / huyền thoại
            R-->>C: room:announce (phòng pendingSave.roomId)
          end
        else quá 30 s
          R-->>C: fish:result saveFailed
        end
      end
    end
  else sớm / muộn
    R-->>C: fish:result escaped
  end
```

### UC4 — Mua và trang bị đồ câu

```mermaid
sequenceDiagram
  actor P as Player
  participant C as Client
  participant Q as CommandQueue
  participant E as EconomyService
  participant DB
  P->>C: Mua cần cấp 2
  C->>C: khoá nút tới khi có ack
  C->>Q: shop:buy {kind: rod, tier: 2} (ack)
  Q->>E: buy (tuần tự theo player)
  E->>E: guard sảnh hoặc Idle (BR16)
  E->>DB: BEGIN; SELECT player FOR UPDATE
  alt đã sở hữu
    E-->>C: ack {ok:false, ALREADY_OWNED}
  else xu < giá
    E-->>C: ack {ok:false, INSUFFICIENT_COINS}
  else ok
    E->>DB: UPDATE coins; INSERT owned_gear (cần/dây) hoặc INSERT bait_stock … ON CONFLICT (player_id, bait) DO UPDATE SET uses = bait_stock.uses + 10 (mồi); COMMIT
    E-->>C: ack {ok:true}, player:update
  end
  P->>C: Trang bị
  C->>Q: shop:equip {kind, tier}
  E->>DB: UPDATE players SET equipped_rod WHERE sở hữu
  alt không sở hữu / không Idle
    E-->>C: ack {ok:false, NOT_OWNED / NOT_IDLE}
  end
```

### UC5 — Bán cá

```mermaid
sequenceDiagram
  actor P as Player
  participant C as Client
  participant E as EconomyService
  participant DB
  P->>C: Bán hết
  C->>Q: shop:sell {all: true} hoặc {ids} (ack)
  Q->>E: sell (tuần tự theo player)
  E->>E: assertShopAllowed (BR16)
  E->>DB: BEGIN; SELECT player FOR UPDATE
  E->>DB: DELETE FROM basket_fish WHERE player_id = me [AND id = ANY(ids)] RETURNING species_id, weight_g
  E->>E: tổng = Σ floor(giá/kg × kg) (BR7)
  E->>DB: nếu tổng > 0: UPDATE players SET coins += tổng, lifetime_earned += tổng, lifetime_reached_at = now(); COMMIT (0 dòng thì ROLLBACK, không UPDATE)
  alt {ids} mà không id nào là cá của mình (đã bán / cá của người khác)
    E-->>C: ack {ok:false, NOT_FOUND} (AC-FR19.4)
  else {all: true} với giỏ trống
    E-->>C: ack {ok:true, sold: 0, earned: 0}
  else DB lỗi
    E-->>C: ack {ok:false, SERVER_ERROR}
  end
  E-->>C: ack {ok, sold, earned}, player:update
```

### UC6 — Xem bảng xếp hạng

```mermaid
sequenceDiagram
  actor P as Player
  participant C as Client
  participant API as HttpApi
  participant DB
  P->>C: Bảng xếp hạng, chọn tab
  C->>API: GET /api/leaderboard?board=coins|species&species=loc (Bearer)
  alt không token
    API-->>C: 401
  else ok
    API->>DB: query top 20
    API-->>C: 200 {rows}
  else DB lỗi
    API-->>C: 503, client hiện "Không tải được — thử lại"
  end
```

### UC7 — Mất kết nối, quay lại, tab thứ hai

```mermaid
sequenceDiagram
  actor P as Player
  participant C1 as Tab cũ
  participant C2 as Tab mới / kết nối lại
  participant SR as SessionRegistry
  participant R as Room
  C1--xSR: disconnect
  SR->>R: markHeld(player) — huỷ trận đang dở, về Idle
  SR->>SR: hẹn 30 s
  alt kết nối lại ≤ 30 s
    C2->>SR: connect (auth.token)
    SR->>R: restore ghế cũ
    SR-->>C2: room:joined {seat, snapshot}
  else quá 30 s
    SR->>R: giải phóng ghế
    C2->>SR: connect
    SR-->>C2: vào sảnh
  end
  opt tab thứ hai khi tab cũ còn kết nối
    C2->>SR: connect (cùng token)
    SR-->>C1: session:replaced, disconnect
    SR->>R: huỷ trận, chuyển ghế cho phiên mới
    SR-->>C2: room:joined {seat, snapshot}
  end
```

### UC8 — Vận hành hệ thống

```mermaid
sequenceDiagram
  actor O as Operator
  participant DC as docker compose
  participant App as app
  participant DB as db
  O->>DC: docker compose up
  DC->>DB: start, healthcheck pg_isready
  DC->>App: start sau khi db healthy
  App->>App: loadConfig(config/game.json)
  alt cấu hình sai
    App-->>O: log "config: species[3].pricePerKg must be > 0", exit 1
  else ok
    App->>DB: chạy migration up
    App->>App: listen 0.0.0.0:3000
    alt cổng bị chiếm
      DC-->>O: "port is already allocated"
    end
  end
```

## Data design [S F]

| Table | Column | Type | Null | Default | Index / constraint |
|-------|--------|------|------|---------|--------------------|
| players | id | uuid | no | gen_random_uuid() | PK |
| players | name | varchar(16) | no | — | luôn lưu dạng NFC; unique index `players_name_lower_uq` on `lower(name)`; DB khởi tạo `--locale-provider=icu --icu-locale=und` (`POSTGRES_INITDB_ARGS`) để `lower('Đ') = 'đ'` |
| players | token_hash | char(64) | no | — | unique |
| players | coins | integer | no | 100 (từ config khi insert) | check `coins >= 0` |
| players | lifetime_earned | integer | no | 0 | check `>= 0`; index `(lifetime_earned DESC, lifetime_reached_at)` |
| players | lifetime_reached_at | timestamptz | no | now() | cập nhật khi lifetime_earned tăng (tie-break BR14) |
| players | equipped_rod | smallint | no | 1 | check 1–3 |
| players | equipped_line | smallint | no | 1 | check 1–3 |
| players | selected_bait | text | no | 'basic' | check in ('basic','normal','premium') |
| players | look | smallint | no | — | gán ngẫu nhiên 0–(số dáng − 1) khi tạo; không đổi (FR49, Q76) |
| players | created_at, last_seen_at | timestamptz | no | now() | — |
| shop_requests | player_id | uuid | no | — | FK players ON DELETE CASCADE; PK `(player_id, request_id)` |
| shop_requests | request_id | uuid | no | — | do client sinh |
| shop_requests | ack | jsonb | no | — | ack đã trả lần đầu |
| shop_requests | created_at | timestamptz | no | now() | job dọn mỗi giờ xoá dòng > 1 ngày |
| owned_gear | player_id | uuid | no | — | FK players ON DELETE CASCADE |
| owned_gear | kind | text | no | — | check in ('rod','line') |
| owned_gear | tier | smallint | no | — | check 1–3; PK `(player_id, kind, tier)` |
| bait_stock | player_id | uuid | no | — | FK; PK `(player_id, bait)` |
| bait_stock | bait | text | no | — | check in ('normal','premium') |
| bait_stock | uses | integer | no | 0 | check `uses >= 0` |
| catch_records | id | uuid | no | — (Room sinh `catchId` lúc cá lên bờ) | PK; khoá idempotency của `landFish` |
| catch_records | player_id | uuid | no | — | FK; index `(player_id, species_id, weight_g DESC)` cho sổ tay cá và luật người mới (FR36, FR37) |
| catch_records | species_id | text | no | — | index `(species_id, player_id, weight_g DESC, caught_at)` phục vụ `DISTINCT ON (player_id)` của bảng loài |
| catch_records | weight_g | integer | no | — | check > 0 |
| catch_records | caught_at | timestamptz | no | now() | — |
| basket_fish | id | uuid | no | gen_random_uuid() | PK |
| basket_fish | player_id | uuid | no | — | FK; index `(player_id)` |
| basket_fish | catch_id | uuid | no | — | FK catch_records, unique |
| basket_fish | species_id | text | no | — | — |
| basket_fish | weight_g | integer | no | — | — |

Truy vấn bảng loài (BR14, mỗi người một dòng): `SELECT DISTINCT ON (player_id) … ORDER BY player_id, weight_g DESC, caught_at` trong CTE, rồi `ORDER BY weight_g DESC, caught_at LIMIT 20`. Bảng tổng xu: `ORDER BY lifetime_earned DESC, lifetime_reached_at LIMIT 20`.

- **Migration:** `apps/server/src/db/migrations/0001_init.up.sql` / `0001_init.down.sql`; reversible (down = drop tables); DB mới nên không có rủi ro khoá.

## API & event contracts [S F]

Mọi lỗi có dạng `{ code: ErrorCode, message: string }` (message tiếng Việt hiển thị được). Mọi event client → server dùng ack Socket.IO `(res: {ok: true, …} | {ok: false, code, message})`. Mọi payload kiểm bằng zod (kiểu và giới hạn byte; luật nghiệp vụ như độ dài chat nằm trong handler để trả đúng mã lỗi); sai schema → `{ok:false, code: BAD_REQUEST}` và tính vào rate limit. Một `socket.onAny` bỏ mọi event không có trong `ClientEvents`, ghi `rejected_message` kèm playerId và tính vào rate limit (AC-FR11.1).

### `POST /api/players`

- **Auth:** không cần token. Nếu request mang Bearer token hợp lệ → `409 ALREADY_REGISTERED` (Q41; xoá localStorage thì không chặn được — EC12). Không giới hạn theo IP (Q39): sau Docker port publishing mọi máy LAN thường hiện chung một IP.
- **Request:** `{ name: string }` (trim).
- **Response:** `201 { token: string, player: PlayerView }`.
- **Errors:** `400 NAME_LENGTH` ("Tên cần 3–16 ký tự"), `400 NAME_CHARS` ("Tên chỉ gồm chữ, số và _"), `400 NAME_PROFANE` ("Tên không phù hợp"), `409 NAME_TAKEN` ("Tên đã có người dùng"), `409 ALREADY_REGISTERED` ("Bạn đã có tên trên trình duyệt này"), `503 SERVER_ERROR` ("Lỗi máy chủ, thử lại sau").
- **Idempotency / pagination:** unique index đảm bảo một tên — một người chơi.
- **FRs:** FR1, FR2, AC-FR1.1–1.4, AC-FR2.1–2.6.

### `GET /api/me`

- **Auth:** `Authorization: Bearer <token>`.
- **Response:** `200 PlayerView` = `{ id, name, coins, lifetimeEarned, equipped: {rod, line}, selectedBait, owned: {rod:[…], line:[…]}, bait: {normal, premium}, basket: [{id, speciesId, weightG, price}] }`.
- **Errors:** `401 UNAUTHORIZED`, `503 SERVER_ERROR`.
- **Idempotency / pagination:** n/a (đọc).
- **FRs:** FR3, AC-FR3.1–3.3.

### `GET /api/leaderboard?board=coins|species&species=<id>`

- **Auth:** Bearer bắt buộc (SPEC Roles & permissions).
- **Response:** `200 { rows: [{ rank, name, value, playerId }] }` — value là xu hoặc gram; tối đa 20.
- **Errors:** `400 BAD_REQUEST` (species lạ), `401 UNAUTHORIZED`, `503 SERVER_ERROR`.
- **Idempotency / pagination:** top 20, không phân trang.
- **FRs:** FR21, AC-FR21.1–21.7.

### Socket connect (`io(url, { auth: { token } , transports: ['websocket'] })`)

- **Auth:** token trong handshake; không có / sai (DB xác nhận không có) → `connect_error` `UNAUTHORIZED` (AC-FR4.3), client xoá token về màn tên; DB lỗi → `connect_error` `SERVER_ERROR`, client **giữ token**. Lúc mở trang (chưa vào game): hiện "Lỗi máy chủ, thử lại sau" kèm nút Thử lại (AC-FR3.4). Khi đang chơi mà mất socket rồi kết nối lại gặp DB lỗi: overlay "Đang kết nối lại…" thử lại với backoff 1–10 s. Client chỉ xoá token khi nhận `UNAUTHORIZED` (HTTP 401 hoặc socket).
- **Request:** —
- **Response:** server gửi `player:update`, `lobby:rooms`; nếu ghế đang Held hoặc phiên cũ còn → `room:joined`.
- **Errors:** `UNAUTHORIZED`, `SERVER_ERROR`; phiên cũ nhận `session:replaced` rồi bị ngắt (FR25).
- **Idempotency / pagination:** một phiên mỗi player.
- **FRs:** FR3, FR22, FR25.

### `lobby:quickPlay` / `lobby:join {roomId}` / `room:leave`

- **Auth:** socket đã xác thực, không đang ở phòng (với join/quickPlay).
- **Request:** `roomId: number` cho join.
- **Response:** ack `{ok, roomId, seat, snapshot}`; broadcast `lobby:rooms: [{id, name, count, capacity: 8}]` cho sảnh.
- **Errors:** `ROOM_FULL` ("Phòng đã đầy"), `NOT_FOUND`, `RATE_LIMITED`.
- **Idempotency / pagination:** join khi đã ở phòng đó → trả ghế hiện tại. `room:leave` được chấp nhận ở mọi trạng thái câu (huỷ trận, không hoàn mồi; Saving vẫn lưu), gọi lại khi đã ở sảnh → `{ok:true}`.
- **FRs:** FR4, FR5, FR6, FR33, AC-FR4.1–4.3, AC-FR5.x, AC-FR6.x, AC-FR33.1–33.4.

### `fish:castStart` / `fish:castRelease {power}` / `fish:strike` / `fish:reel {holding}` / `fish:reelIn`

- **Auth:** đang ngồi trong phòng.
- **Request:** `power: number` (kẹp 0–1, AC-FR11.2); `holding: boolean` — `fish:reel` chỉ gửi khi giá trị đổi (edge-triggered); server giữ giá trị cuối cho tới khi đổi, về `false` khi trận kết thúc. Một trận dài vài chục giây chỉ tạo vài chục thông điệp, xa dưới giới hạn 20/s.
- **Response:** ack `{ok}`; trạng thái qua `room:snapshot` 20 Hz: `{ t, players: [{ id, seat, state, power?, distance?, dMax?, zone?, dipping?, tension?, lineStrength?, fishSize?, burst? }] }` (`fishSize` là hạng kích thước S/M/L/XL, không lộ loài; `burst` true khi cá đang vùng vẫy) (tên, màu ghế, `look` và `lookVariant` gửi một lần trong `room:joined` và `room:seat {seat, id, name, look, lookVariant} | {seat, empty}` khi ghế đổi); kết quả qua `fish:result { kind: 'landed'|'escaped'|'fightTimeout'|'lineBroken'|'noBite'|'saving'|'saveFailed', (`escaped` → "Cá đã chạy mất", `fightTimeout` → "Cá đã thoát") fish?: {speciesId, weightG, price} }`.
- **Errors:** `NOT_IDLE`, `SAVING` ("Đang lưu cá…"), `BASKET_FULL` ("Giỏ đầy — vào cửa hàng bán cá"), `NO_BAIT` ("Hết mồi — mua thêm hoặc đổi mồi cơ bản"), `BAD_STATE` (thao tác sai trạng thái, bị bỏ), `RATE_LIMITED`.
- **Idempotency / pagination:** chỉ thao tác đầu tiên hợp lệ ở mỗi trạng thái được xử lý (AC-FR11.3).
- **FRs:** FR7–FR13, FR18, FR31, FR32, FR34.

### `chat:send {text}` → `chat:message {fromName, text}`

- **Auth:** đang ở phòng.
- **Request:** `text` sau trim và NFC, 1–200 code point (đếm bằng `[...text].length` trong handler, không trong zod; zod chỉ giới hạn 2 KB).
- **Response:** ack `{ok}`; `chat:message` tới mọi người trong phòng, từ tục đã thành `***`.
- **Errors:** `CHAT_TOO_LONG` ("Tối đa 200 ký tự"), `RATE_LIMITED` ("Gửi chậm lại").
- **Idempotency / pagination:** không lưu, không lịch sử.
- **FRs:** FR14, AC-FR14.1–14.5.

### `room:announce {announceId, playerId, playerName, speciesId, weightG}`

- **Auth:** server → mọi socket trong đúng room.
- **Request:** —
- **Response:** client hiện dải thông báo.
- **Errors:** —
- **Idempotency / pagination:** emit sau commit landed, một lần mỗi catch; `announceId` = `catchId`. Cá lưu muộn (SaveRetrier): phòng `pendingSave.roomId` còn thì gửi với `reactable: false` nếu người câu đã rời; phòng đã bị xoá thì bỏ (Q79).
- **FRs:** FR15, AC-FR15.1–15.3.

### `room:react {announceId, kind: 'clap'|'wow'|'envy'}` → `room:reaction {announceId, fromName, kind}`

- **Auth:** đang ngồi trong đúng room của announce; không phải người câu được con cá đó.
- **Request:** `announceId` uuid, `kind` enum.
- **Response:** ack `{ok}`; `room:reaction` tới mọi socket trong room; client hiện biểu tượng trên đầu người câu 2 s, tối đa 3 biểu tượng chồng.
- **Errors:** `NOT_FOUND` (announce lạ, hết 10 s, khác phòng, hoặc người câu không còn ngồi trong phòng đó, Q79), `BAD_STATE` (tự phản ứng cá của mình), `RATE_LIMITED`.
- **Idempotency / pagination:** mỗi người một phản ứng mỗi announce (Set trong Room, xoá khi hết 10 s).
- **FRs:** FR38, AC-FR38.1–38.3.

### `GET /api/fishlog`

- **Auth:** Bearer.
- **Response:** `200 { species: [{ speciesId, landed: boolean, bestWeightG?, count }] }` đủ 8 loài theo thứ tự config.
- **Errors:** `401 UNAUTHORIZED`, `503 SERVER_ERROR`.
- **Idempotency / pagination:** đọc; `SELECT species_id, max(weight_g), count(*) FROM catch_records WHERE player_id = $me GROUP BY species_id`.
- **FRs:** FR37, AC-FR37.1–37.3.

### `GET /api/players/:id/card`

- **Auth:** Bearer; chỉ khi người gọi và `:id` đang ngồi cùng phòng (kể cả chính mình).
- **Response:** `200 { name, best: {speciesId, weightG} | null, rodTier, lineTier, fishCount, speciesCount, lifetimeEarned }`; đọc `catch_records` (MAX theo cân nặng, COUNT, COUNT DISTINCT species) và `players`.
- **Errors:** `401`, `403 NOT_SAME_ROOM` (AC-FR47.3), `404`, `503` ("Chưa xem được thông tin, thử lại").
- **Idempotency / pagination:** đọc; client cache 10 s mỗi người.
- **FRs:** FR47.

### `GET /api/config/public`

- **Auth:** Bearer.
- **Response:** `200 { rods, lines, baits, species, zones, rarities, timing: {strikeWindowMs, wideStrikeWindowMs, tickHz, fightTimeoutSec}, tensionWarn, reactions: {windowSec, showSec}, looksCount, basketCapacity }` — tập con công khai của `config/game.json`; không có seed, trọng số nội bộ của RNG hay luật chống gian lận.
- **Errors:** `401`, `503`.
- **Idempotency / pagination:** đọc; client tải khi vào game và sau mỗi lần kết nối lại, nên operator sửa config và khởi động lại thì client thấy giá/loài mới (FR24, UC8).
- **FRs:** FR24, FR39, FR45, FR16 (giá cửa hàng), FR37 (tên loài).

### `settings:set {wideStrike: boolean}`

- **Auth:** socket đã xác thực.
- **Request:** chỉ boolean (AC-FR43.3); client gửi ngay sau khi kết nối và khi đổi.
- **Response:** ack `{ok}`; server lưu trong phiên, áp dụng từ lần cá cắn kế tiếp.
- **Errors:** `BAD_REQUEST`.
- **Idempotency / pagination:** ghi đè.
- **FRs:** FR43.

### `shop:buy {kind: 'rod'|'line'|'bait', tier|bait}` / `shop:equip {kind, tier}` / `shop:selectBait {bait}` / `shop:sell {ids?: uuid[], all?: true}`

- **Auth:** player ở sảnh hoặc trạng thái Idle (BR16); tuần tự qua CommandQueue.
- **Request:** như trên; `ids` ≤ sức chứa giỏ.
- **Response:** ack `{ok, …}` + `player:update`.
- **Errors:** `INSUFFICIENT_COINS` ("Không đủ xu — cần thêm N xu"), `ALREADY_OWNED`, `NOT_OWNED`, `NOT_FOUND` (bán cá không phải của mình), `NOT_IDLE`, `SERVER_ERROR`, `RATE_LIMITED`.
- **Idempotency / pagination:** mọi `shop:*` mang `requestId` (uuid do client sinh, giữ nguyên khi gửi lại); giao dịch mua ghi `shop_requests` trước, trùng khoá thì ROLLBACK và trả `ack` đã lưu (BR15, AC-FR16.6, Q78). Thêm: mua cần/dây PK owned_gear; bán DELETE … RETURNING nên lần hai trả 0; nút client khoá tới khi có ack.
- **FRs:** FR16–FR20, AC-FR16.x, AC-FR17.x, AC-FR19.x, AC-FR20.x.

### `activity` / `afk:warning` / `afk:kicked`

- **Auth:** đang ở phòng.
- **Request:** `activity` (client gửi tối đa 1 lần / 10 s khi có chuột/phím). Các event đặt lại đồng hồ AFK: `activity`, `chat:send`, `shop:*`, `fish:*`, `lobby:*`, `room:*`; **không** gồm `telemetry`, `settings:set` (R66).
- **Response:** `afk:warning {secondsLeft: 60}` ở phút 4; `afk:kicked` ở phút 5 rồi về sảnh.
- **Errors:** —
- **Idempotency / pagination:** n/a.
- **FRs:** FR23, AC-FR23.1–23.3.

### `telemetry {fps, rttMs} | {event: 'firstCast', msSincePageOpen}`

- **Auth:** socket đã xác thực; 1 lần / 5 s.
- **Request:** số đo của client; `firstCast` gửi một lần mỗi lượt mở trang khi `fish:castRelease` đầu tiên được ack (chỉ số G1).
- **Response:** không; server ghi log dạng JSON để đo NFR1/NFR2 và `client_first_cast_ms` (G1, gom trong báo cáo `jq` buổi chơi thử).
- **Errors:** sai schema bị bỏ.
- **Idempotency / pagination:** n/a.
- **FRs:** NFR1, NFR2.

## Concurrency & consistency [S F]

- **Tên trùng (BR1, AC-FR1.3):** tên được chuẩn hoá NFC trước khi kiểm và lưu, nên "Cá" gõ dạng NFD và NFC là một chuỗi; unique index `lower(name)`; hai insert đồng thời → một lỗi 23505 → `NAME_TAKEN`.
- **Ghế Held (BR9, BR10, AC-FR22.1):** ghế Held tính là có người cho `quickPlay`, `join` và số x/8 trong `lobby:rooms`; phòng chỉ bị xoá khi ghế Held cuối cùng hết hạn hoặc được giải phóng.
- **Chỗ cuối của phòng (BR9, AC-FR6.2):** RoomManager chạy trên một event loop Node, `join` là hàm đồng bộ kiểm-và-gán, không có await giữa kiểm và gán → không thể vượt 8.
- **Xu không âm, không mua/bán đôi (BR15, AC-FR16.3, AC-FR19.2):** (1) CommandQueue tuần tự hoá lệnh của một player; (2) trong DB, `SELECT … FOR UPDATE` trên dòng player; (3) `check coins >= 0`; (4) PK `owned_gear`; (5) bán bằng `DELETE … RETURNING` nên một con chỉ cộng xu một lần, kể cả hai tab trong khoảnh khắc thay phiên.
- **Giỏ không vượt sức chứa (BR3):** quăng bị chặn khi giỏ đầy, và mỗi player chỉ có một ghế nên tối đa một con đang kéo; vì vậy `landFish` luôn nhận con cá (con thứ 20 ở AC-FR12.3 hợp lệ) và không từ chối vì đầy. `landFish` vẫn khoá dòng player và đếm để ghi log cảnh báo nếu số cá vượt sức chứa (chỉ xảy ra khi có bug).
- **Đang lưu cá chặn quăng ở mọi phòng (BR3, BR18, AC-FR33.5, Q51):** khi khoảng cách = 0, Room ghi `PlayerState.pendingSave = {catchId, roomId}` trước khi gọi `landFish`. Việc thử lại do `SaveRetrier` (mức player) giữ, nên phòng bị xoá khi người cuối rời đi vẫn không làm mất cá (AC-FR12.8). Guard castStart của **mọi** Room kiểm `pendingSave` (lỗi `SAVING`, "Đang lưu cá…"), nên rời phòng rồi vào phòng khác cũng không quăng được. `pendingSave` chỉ xoá khi `landFish` commit (giỏ +1 trong PlayerState cùng lúc) hoặc hết 30 s. Vì vậy mỗi player luôn có tối đa một con cá chưa vào giỏ, và giả định "`landFish` luôn nhận cá" đúng trên mọi đường đi. `room:announce` gửi tới `pendingSave.roomId` (phòng nơi cá được kéo lên), kể cả khi player đã rời.
- **Lưu cá idempotent (BR15, BR18):** Room sinh `catchId` một lần khi khoảng cách = 0; mọi lần thử `landFish` dùng cùng id với `ON CONFLICT DO NOTHING`, nên COMMIT thành công mà phản hồi tới trễ sau timeout 2 s rồi bị thử lại không tạo con thứ hai. Cá đang Saving thuộc về player, không thuộc socket: mất kết nối, bị thay phiên hay tới hạn AFK đều không huỷ việc lưu; kết quả gửi tới phiên hiện tại (nếu có) và hiện trong `player:update`. AFK kick chờ Saving kết thúc rồi mới đá.
- **Mồi (BR6):** `UPDATE bait_stock SET uses = uses - 1 WHERE … AND uses > 0 RETURNING uses`; không có dòng → `NO_BAIT`, quăng bị huỷ.
- **Dữ liệu player trong Room (BR3, BR16, AC-FR17.1, AC-FR12.2):** Room không đọc DB trong tick. Nó đọc `PlayerState` (tạo và nạp từ DB khi player kết nối lần đầu; **`SessionRegistry.attach` dùng lại PlayerState đang có** khi kết nối lại hay tiếp quản tab, và mọi lần nạp lại từ DB chỉ làm mới các trường bền (đồ, mồi, số cá, xu), không bao giờ đụng `pendingSave`, `busy`, `fishing`; PlayerState chỉ bị bỏ khi player offline và không còn `pendingSave`, R128). EconomyService là bên duy nhất ghi `PlayerState`, ngay sau mỗi COMMIT (`buy`, `equip`, `selectBait`, `sell`, `consumeBait`, `landFish`) và trước khi ack, nên lần quăng kế tiếp luôn dùng dây/cần/mồi mới và thấy đúng số cá trong giỏ. Khi castRelease, Room chụp cần/dây/mồi vào trạng thái câu của ghế; trận đang chạy không đổi theo.
- **Chọn mồi (BR6, BR16, AC-FR17.4):** `shop:selectBait` chỉ nhận khi Idle hoặc ở sảnh; mồi trả tiền phải còn `uses > 0` (không thì `NO_BAIT`); mồi cơ bản luôn chọn được. Luật người mới không trừ mồi trả tiền (FR36).
- **Trang bị giữa trận (BR16, AC-FR17.3):** EconomyService đọc `PlayerState.fishing` (Room cập nhật đồng bộ mỗi lần đổi trạng thái câu) và đặt `PlayerState.busy` trong lúc chạy giao dịch; Room từ chối castStart khi `busy`. Room gọi EconomyService (`consumeBait`, `landFish`) nhưng EconomyService không bao giờ gọi Room, nên không có vòng phụ thuộc: cả hai chỉ gặp nhau ở PlayerState (R51).
- **Kết quả bất đồng bộ cũ (R49):** mỗi ghế có `generation` tăng mỗi lần ghế đổi chủ, đổi phiên, rời hay bị huỷ trận. Khi castRelease chờ `consumeBait`, ghế ở trạng thái `Casting` (không nhận input khác). Kết quả trả về mang `generation` lúc gửi; nếu khác `generation` hiện tại thì bị bỏ (mồi đã trừ vẫn mất, đúng FR33/BR17).
- **Phiên (BR17):** SessionRegistry đồng bộ trên event loop: gán phiên mới, đánh dấu phiên cũ `replaced`, mọi event từ socket `replaced` bị bỏ (AC-FR25.2).
- **Thứ tự:** Socket.IO giữ thứ tự thông điệp trên một kết nối; snapshot mang `t` (số tick) để client bỏ snapshot cũ.

## Error handling [S F]

| Failure | Detected by | Response to user | System action |
|---------|-------------|------------------|---------------|
| DB không sẵn sàng khi tạo người chơi / mua / bán | lỗi pg kết nối hoặc `statement_timeout = 2s` + `idle_in_transaction_session_timeout = 3s` đặt **trên server Postgres** (giao dịch quá hạn bị huỷ ở DB) cùng giới hạn phía client `connectionTimeoutMillis = 2s`, `query_timeout = 2.5s` để không treo khi DB không với tới; CommandQueue được nhả. Nếu lỗi tới sau khi đã gửi COMMIT (kết quả không rõ), PlayerState được nạp lại từ DB và gửi `player:update` khi DB trở lại | "Lỗi máy chủ, thử lại sau" | ROLLBACK; log error; không đổi gì (AC-FR1.4, AC-FR16.4) |
| DB lỗi khi cá lên bờ | `landFish` ném lỗi hoặc timeout (query 2.5 s) | "Đang lưu cá…" rồi cá vào giỏ hoặc "Lỗi máy chủ, cá chưa được lưu" | Trạng thái Saving; `SaveRetrier` thử lại cùng `catchId` mỗi 2 s, không bắt đầu lần mới sau 30 s; chỉ báo `saveFailed` khi lần thử cuối đã kết thúc và `SELECT 1 FROM catch_records WHERE id = catchId` không thấy (AC-FR12.7); không bị huỷ bởi disconnect / thay phiên / AFK / xoá phòng |
| DB lỗi khi xác thực token (socket hoặc `GET /api/me`) | `authenticate()` ném `DbUnavailableError` | lúc mở trang: "Lỗi máy chủ, thử lại sau" + nút "Thử lại" (AC-FR3.4); khi đang chơi mà kết nối lại: "Đang kết nối lại…"; token giữ nguyên | `connect_error SERVER_ERROR` / `503`; client thử lại backoff; không bao giờ trả `UNAUTHORIZED` khi DB lỗi (EC9, G2) |
| DB lỗi khi trừ mồi lúc quăng | `consumeBait` ném lỗi | "Lỗi máy chủ, thử lại sau" | Huỷ quăng, về Idle |
| Mất kết nối client | Socket.IO `disconnect` | overlay "Đang kết nối lại…" đếm 30 s | Held + timer (BR10) |
| Thông điệp sai schema / sai trạng thái | zod / guard | không hiển thị (hoặc toast lỗi nếu có ack) | bỏ, tính rate limit, log warn có playerId |
| Vượt tần suất | RateLimiter | "Gửi chậm lại" (chat); thông điệp game nhận ack `RATE_LIMITED` | bỏ thông điệp vượt mức, **giữ kết nối** (Q49, AC-FR11.4) |
| Cấu hình sai | zod lúc khởi động (đúng 3 cấp cần, 3 cấp dây; hệ số mồi, vùng, chờ đều tăng/giảm đúng thứ tự) và đối chiếu DB: mọi `species_id` đã có trong `catch_records` / `basket_fish` phải còn trong config | — (operator thấy log) | exit 1 với key path hoặc species thiếu (AC-FR24.2); id loài không bao giờ được xoá, chỉ đổi tên hiển thị |
| Server khởi động lại | client reconnect thấy không có ghế | về sảnh | phòng mất; dữ liệu đã commit còn (EC9) |
| Phiên bị thay | SessionRegistry | "Bạn đã mở game ở nơi khác" | ngắt socket cũ |

## Security design [S F]

- **Authentication:** token 32 byte `crypto.randomBytes` → base64url; DB lưu `sha256(token)` hex; HTTP qua `Authorization: Bearer`, socket qua `handshake.auth.token`; so sánh bằng tra hash (không so chuỗi thô) (ADR 0002).
- **Authorization points:**
  - Chỉ Visitor tạo được người chơi — `POST /api/players` trả `409 ALREADY_REGISTERED` khi có Bearer token hợp lệ (Q41). Visitor chỉ gọi được `POST /api/players` — Fastify `onRequest` hook `apps/server/src/http/auth.ts:requirePlayer` trên mọi route `/api/*` trừ `POST /api/players`; file tĩnh của client (HTML, JS, atlas, font) công khai; socket middleware `apps/server/src/auth/socketAuth.ts:io.use` từ chối không token.
  - Vào phòng / câu / chat chỉ khi ngồi trong phòng — `Room.handleInput` kiểm `seatOf(playerId)`; chat chỉ phát vào `socket.rooms` của chính phòng đó.
  - Mua / trang bị / bán chỉ dữ liệu của mình — `EconomyService` luôn lấy `playerId` từ socket đã xác thực, không bao giờ từ payload; SQL luôn có `WHERE player_id = $me` (AC-FR19.4, AC-FR17.2).
  - Shop chỉ khi sảnh/Idle — `EconomyService.assertShopAllowed(playerId)`.
  - Operator — chỉ qua máy chủ (file cấu hình, docker); không có API quản trị.
- **Input validation / output encoding:** zod cho mọi body và event; tên và chat chỉ được render bằng `textContent` / Phaser Text, không bao giờ `innerHTML`; CSP `default-src 'self'; script-src 'self'; connect-src 'self'; img-src 'self' data:`; Fastify giới hạn body 4 KB; Socket.IO `maxHttpBufferSize` 4 KB.
- **Secrets / tokens:** token không hết hạn trong MVP (Q9); không ghi log (pino `redact: ['req.headers.authorization', 'auth.token', 'handshake.auth.token', '*.auth.token', '*.handshake.auth.token']`); mật khẩu Postgres qua biến môi trường trong `.env` (không commit, có `.env.example`).

| Threat (STRIDE) | Where | Mitigation |
|-----------------|-------|------------|
| Spoofing | Dùng token người khác; mạo tên người khác | Token 256-bit không đoán được; tên duy nhất không phân biệt hoa thường; token chỉ trong localStorage của chủ |
| Tampering | Client gửi loài/cân nặng/xu giả, lực > 100 %, trang bị đồ không có | Server-authoritative (ADR 0001); zod; kẹp lực; mọi quyền sở hữu kiểm trong DB; client không nhận seed RNG |
| Repudiation | Tranh cãi "tôi mất xu" | Log JSON mọi giao dịch kinh tế (playerId, loại, số xu trước/sau, catchId); `catch_records` không bao giờ xoá |
| Information disclosure | Lộ token qua log/DB; XSS đọc localStorage | Chỉ lưu hash; redact log; CSP chặt; không render HTML từ người dùng; DB không publish cổng |
| Denial of service | Spam thông điệp, chat, tạo tên; payload lớn; giữ ghế bằng AFK | Cửa sổ cố định 20 thông điệp/s/socket (mọi event, kể cả event lạ), chat bucket dung lượng 1 nạp 1/s; tạo tên không giới hạn theo IP (chỉ LAN, Q39 — rủi ro chấp nhận); giới hạn kích thước payload; AFK 5 phút; tối đa 8 ghế mỗi phòng |
| Elevation of privilege | Visitor gọi API của player; player thao tác dữ liệu người khác; tab cũ bị thay vẫn thao tác | `requirePlayer` + socket middleware; playerId luôn từ phiên; socket `replaced` bị bỏ mọi event |

## Observability [S F]

| Signal | Kind | Where | Alert / used for |
|--------|------|-------|------------------|
| `economy` log (buy/sell/land/bait, trước/sau) | log JSON | EconomyService | điều tra mất xu (NFR4), Repudiation |
| `client_fps`, `client_rtt_ms` | log JSON từ `telemetry` | Socket handler | đo NFR1, NFR2 sau buổi chơi thử (`jq` p5/p95) |
| `tick_duration_ms` mỗi phòng | log mẫu 1/giây | Room | phát hiện tick > 50 ms (NFR3) |
| `rejected_message` (code, playerId) | log warn | handlers | phát hiện gian lận / bug client (NFR5) |
| `rooms`, `players_online` | log mỗi 30 s | RoomManager | quan sát tải |
| `db_errors`, `auth_db_errors`, `save_failed`, `ticks_over_50ms` | bộ đếm trong log tổng hợp 30 s | server | log `warn` ngay khi bộ đếm nào > 0 trong chu kỳ, để operator biết xu/cá có thể đang bị ảnh hưởng (NFR4) |
| Overlay F3 (FPS, RTT, tick, 4 bộ đếm trên) | UI debug | client | chơi thử |

## Performance & capacity [F]

- Quy mô MVP: một máy, ≤ 4 phòng × 8 người (NFR3). Mỗi phòng tick 20 Hz; một snapshot ≈ 8 × 60 B nén JSON ≈ 0.5 KB → 8 người × 20/s × 0.5 KB ≈ 80 KB/s mỗi phòng, không đáng kể trên LAN.
- Hot path server: `Room.tick` (8 bước mô phỏng thuần, O(1) mỗi ghế) — ngân sách < 2 ms/tick; đo bằng `tick_duration_ms`.
- Hot path client: render 60 FPS; dây câu vẽ bằng một `Graphics` mỗi ghế, cập nhật đường cong mỗi frame từ trạng thái dự đoán; ảnh trong một atlas; không cấp phát object trong `update()`.
- DB: tối đa vài giao dịch/giây (mua/bán/cá lên bờ); pool 10 kết nối.
- Đo: NFR1/NFR2 bằng telemetry trong buổi chơi thử 8 client; NFR3 bằng `scripts/bots.ts` (32 bot quăng/kéo ngẫu nhiên) với `pidstat`/`docker stats`.

## Configuration & flags [F]

Toàn bộ trong `config/game.json` (FR24), giá trị ban đầu — tinh chỉnh khi chơi thử (SPEC Constraints & assumptions):

| Key | Default | Where set | Purpose |
|-----|---------|-----------|---------|
| `startingCoins` | 100 | config/game.json | BR2 |
| `basketCapacity` | 20 | config/game.json | BR3 |
| `rods[].price` / `castMult` / `reelSpeedMps` | 0/600/2500 · 1.0/1.3/1.6 · 1.5/1.9/2.3 | config/game.json | BR4, FR7, FR32 |
| `lines[].price` / `strengthKg` | 0/400/1800 · 3/6/12 | config/game.json | BR5 |
| `baits.normal` / `baits.premium` | 20 xu/10 lần, ×1.8 · 80 xu/10 lần, ×3.0 (hệ số cho hiếm + huyền thoại) | config/game.json | BR6, FR31 |
| `rarityWeights` | thường 60, khá 28, hiếm 10, huyền thoại 2 | config/game.json | FR8, FR31 |
| `species[]` | bảng BR8 (id, tên, độ hiếm, minKg, maxKg, pricePerKg) | config/game.json | BR8 |
| `castBaseMaxM` | 20 (cần 1/2/3 ×1.0/1.3/1.6 → 20/26/32 m; cần 1 chỉ chạm mép vùng xa, nên nâng cần mở vùng xa) | config/game.json | FR7, FR45 |
| `zones` | gần [0, 10), giữa [10, 20), xa [20, ∞) m; hệ số hiếm + huyền thoại ×1.0 / ×1.4 / ×2.0; hệ số cân nặng ×0.8 / ×1.0 / ×1.3 (zod bắt buộc tăng dần) | config/game.json | FR45 |
| `beginner.castCap` / `beginner.reelMult` / `beginner.runs` | 0.4 / 2.0 / 1 | config/game.json | FR36 |
| `biteWaitSec` / `maxWaitSec` | [3, 12] / 30 | config/game.json | FR8, UC3 3b |
| `strikeWindowMs` / `wideStrikeWindowMs` / `strikeLateAllowanceMaxMs` | 900 / 1500 / 150 | config/game.json | FR9, FR43 |
| `beginner.biteWaitSec` / `beginner.maxWeightKg` / `beginner.strikeWindowMs` | 3 / 1.0 / 1500 | config/game.json | FR36 |
| `baits[].waitFactor` | cơ bản 1.0, thường 0.8, xịn 0.6 (zod bắt buộc giảm dần) | config/game.json | FR40 |
| `reactions.windowSec` / `reactions.showSec` | 10 / 2 | config/game.json | FR38 |
| `fight.pullFactor` / `fight.burstChance` / `fight.reelTensionKg` / `fight.slackFactor` / `fight.tireSecBase` / `fight.tireSecPerKg` / `fight.tiredPullMax` / `fight.runSpeedMps` | [0.4, 1.3] / 0.25 / 0.8 / 0.35 / 4 / 1.5 / 0.6 / 1.2 | config/game.json | FR10 |
| `tickHz` | 20 | config/game.json | NFR2 |
| `seatHoldSec` | 30 | config/game.json | BR10 |
| `afkWarnSec` / `afkKickSec` | 240 / 300 | config/game.json | BR11 |
| `chat.maxLen` / `chat.perSec` | 200 / 1 | config/game.json | BR12 |
| `rateLimit.msgPerSec` | 20 | config/game.json | NFR6 |
| `saveRetrySec` / `saveRetryEveryMs` | 30 / 2000 | config/game.json | BR18 |
| `fightTimeoutSec` | 60 | config/game.json | FR10 (Q65) |
| `tensionWarn` | 0.85 | config/game.json | FR44 (Q69) |
| `profanity[]` | danh sách từ | config/profanity.json (được game.json tham chiếu) | BR1, BR12 |
| `PORT`, `DATABASE_URL`, `POSTGRES_PASSWORD` | 3000, compose, `.env` | env | FR26 |

Mô hình kéo (FR10): mỗi tick, nếu cá đang "giật" (xác suất `burstChance` mỗi giây, kéo 1–2 s) thì lực cá = cân nặng × pullFactor cao, ngược lại thấp; sau `tireSecBase + tireSecPerKg × kg` giây lực tối đa giảm về `tiredPullMax × kg`. Giữ cuốn: độ căng = lực cá + `reelTensionKg`, khoảng cách giảm `reelSpeedMps` của cần; nhả: độ căng = lực cá × `slackFactor`, khoảng cách tăng `runSpeedMps` khi cá đang giật. Độ căng > `strengthKg` của dây → đứt. Kiểm tra với số trên: chép 2 kg dây 3 kg đứt nếu giữ cuốn lúc cá giật (2.6 + 0.8 = 3.4) nhưng an toàn nếu nhả đúng lúc (AC-FR10.1/10.2); rô phi 1.5 kg không bao giờ đứt dây 3 kg (người mới); cá lăng 15 kg chỉ lên được với dây 12 kg khi đã mệt (9 + 0.8 < 12) — EC13.

## Alternatives considered [S F]

| Option | Pros | Cons | Why not chosen |
|--------|------|------|----------------|
| Colyseus thay Socket.IO | Có sẵn room và state sync | Thêm framework phải học, ẩn đúng phần muốn học | Người dùng chọn Socket.IO (Q8) |
| Menu vẽ bằng Phaser | Một công nghệ render | Bàn phím Tab/Enter và tương phản phải tự làm | FR27, NFR9 dễ đạt với HTML thật |
| Prisma ORM | Kiểu tự sinh | Khó viết `FOR UPDATE`, `DISTINCT ON`; thêm bước generate | SQL thuần qua `pg` + migration đánh số dễ hiểu hơn để học |
| Mô phỏng chỉ trên server | Đơn giản | Thanh độ căng trễ | Xem ADR 0001 |
| JWT | Không tra DB | Không thu hồi, vẫn phải tra phiên | Xem ADR 0002 |
| Phaser 3.90 | Nhiều ví dụ hơn | FX/pipeline cũ, Phaser khuyên không dùng cho dự án mới | Xem ADR 0003 |
| Camera zoom vào làn mình khi kéo | Kịch tính | Cắt 7 làn khác, chuyển động không do người chơi gây ra (GAG, XAG 117) | Q58: camera cố định, nhấn mạnh trong làn |
| Hai service (nginx + api) | Tách tĩnh/động | Thêm cấu hình CORS/proxy | Một cổng cho LAN là đủ (FR26) |

## Test strategy [S F]

| Level | Scope | Tool / command |
|-------|-------|----------------|
| unit | `shared`: NameRules, Profanity ("lon bia", "du lịch", "các bạn" không bị che), Config schema, FishingSim (seed cố định), chọn cá, mô hình kéo, giá bán | `pnpm -F @fish/shared test` (Vitest) |
| integration | `server` với Postgres thật (compose service `db-test`) + `socket.io-client` thật: HTTP, phòng, câu, kinh tế, phiên, rate limit, thông điệp giả | `pnpm -F @fish/server test:int` |
| e2e | Playwright: luồng bàn phím, màn hình, mute, hai tab | `pnpm -F @fish/client test:e2e` |
| load | 32 bot | `pnpm bots --rooms 4 --per-room 8` |
| manual | Buổi chơi thử 8 client 15 phút, 3 trình duyệt, máy thứ hai trong LAN, tương phản | checklist trong `artifacts/reviews/fishing-web-verify.md` |

Để test thời gian (30 s, 4–5 phút, cửa sổ giật) mà không chờ thật, Room và SessionRegistry nhận một `Clock` tiêm vào; test dùng fake clock và RNG có seed cố định.

| FR / AC | Test level | Test |
|---------|------------|------|
| FR1 (AC-FR1.1–1.5) | integration | `apps/server/test/players.int.test.ts` |
| FR2 (AC-FR2.1–2.8) | unit + integration | `packages/shared/test/name.test.ts` (gồm "Cá1" dạng NFD dài 3), `players.int.test.ts: "NFC and NFD collide"` |
| FR3 (AC-FR3.1–3.4) | integration + e2e | `players.int.test.ts: "GET /api/me"`, `dbDown.int.test.ts: "auth while DB down keeps token"`, `apps/client/e2e/resume.spec.ts` |
| FR4 (AC-FR4.1–4.3) | integration | `apps/server/test/lobby.int.test.ts` |
| FR5 (AC-FR5.1–5.2) | unit + integration | `apps/server/test/roomManager.test.ts`, `lobby.int.test.ts` |
| FR6 (AC-FR6.1–6.2) | unit | `roomManager.test.ts: "never exceeds 8"`, `roomManager.test.ts: "held seats keep room and count"` |
| FR7 (AC-FR7.1–7.3) | unit + integration | `packages/shared/test/sim.cast.test.ts`, `apps/server/test/fishing.int.test.ts` |
| FR8 (AC-FR8.1–8.2) | unit + integration | `sim.bite.test.ts`, `fishing.int.test.ts: "ignores forged fish"` |
| FR9 (AC-FR9.1–9.3) | unit | `sim.strike.test.ts` |
| FR33 (AC-FR33.1–33.5) | integration | `lobby.int.test.ts: "leave room"`, `dbDown.int.test.ts: "leave while saving, rejoin, cannot cast"` |
| FR34 (AC-FR34.1–34.3) | unit + integration | `sim.wait.test.ts` (fake clock), `fishing.int.test.ts: "reel in keeps bait spent"` |
| FR10 (AC-FR10.1–10.3) | unit | `sim.fight.test.ts` |
| FR11 (AC-FR11.1–11.4) | integration | `apps/server/test/forgery.int.test.ts` |
| FR12 (AC-FR12.1–12.6) | integration | `fishing.int.test.ts: "basket"`, `dbDown.int.test.ts`, `dbDown.int.test.ts: "late commit + retry stores one fish"` |
| FR13 (AC-FR13.1–13.3) | integration + unit + e2e + telemetry | `room.int.test.ts: "snapshots per room"`; `apps/client/test/laneLayout.test.ts` (mọi ghế × d × wobble: phao, ngọn cần và dây nằm trong làn; hai làn không giao nhau); `apps/client/e2e/eight-players.spec.ts` (8 client, ảnh chụp không đè nhau); `room.int.test.ts: "other sees cast < 200 ms"` + `telemetry` đo p95 |
| FR35 (AC-FR35.1–35.3) | unit + e2e | `laneLayout.test.ts`, `eight-players.spec.ts`, `session.int.test.ts: "seat lane stable on reconnect"` |
| FR14 (AC-FR14.1–14.6) | integration | `chat.int.test.ts` |
| FR15 (AC-FR15.1–15.3) | integration | `room.int.test.ts: "announce"` |
| FR16 (AC-FR16.1–16.5) | integration | `economy.int.test.ts: "buy"`, `dbDown.int.test.ts` |
| FR17 (AC-FR17.1–17.4) | integration | `economy.int.test.ts: "equip"`, `fishing.int.test.ts: "next cast uses newly equipped line"` |
| FR18 (AC-FR18.1–18.3) | integration | `economy.int.test.ts: "bait"` |
| FR19 (AC-FR19.1–19.4) | integration | `economy.int.test.ts: "sell"` |
| FR20 (AC-FR20.1–20.3) | integration + e2e | `economy.int.test.ts: "shop only idle"`, `apps/client/e2e/shop.spec.ts` |
| FR21 (AC-FR21.1–21.8) | integration | `leaderboard.int.test.ts` |
| FR22 (AC-FR22.1–22.3) | integration | `session.int.test.ts: "seat hold"` |
| FR23 (AC-FR23.1–23.4) | integration | `room.int.test.ts: "afk"` (fake clock) |
| FR24 (AC-FR24.1–24.2) | unit + integration | `packages/shared/test/config.test.ts`, `startup.int.test.ts` |
| FR25 (AC-FR25.1–25.3) | integration + e2e | `session.int.test.ts: "replace"`, `apps/client/e2e/two-tabs.spec.ts` |
| FR26 (AC-FR26.1–26.3) | manual | checklist `docker compose up` sạch, máy thứ hai LAN, cổng bị chiếm, 3 máy LAN tạo tên trong cùng một phút |
| FR27 (AC-FR27.1–27.5) | e2e | `apps/client/e2e/keyboard.spec.ts` (tên → sảnh → phòng; cửa hàng mua/trang bị/bán; bảng xếp hạng) |
| FR28 (AC-FR28.1–28.3) | e2e | `apps/client/e2e/mute.spec.ts` |
| FR31 (AC-FR31.1–31.3) | unit + integration | `sim.species.test.ts` (10 000 mẫu seed cố định mỗi loại mồi, so từng cặp), `economy.int.test.ts: "select bait only idle"`, `forgery.int.test.ts` |
| FR32 (AC-FR32.1–32.2) | unit + integration | `sim.fight.test.ts: "rod 3 faster"`, `forgery.int.test.ts` |
| FR36 (AC-FR36.1–36.6) | unit + integration + e2e | `sim.beginner.test.ts`, `fishing.int.test.ts: "first catch is sure"`, `apps/client/e2e/first-catch.spec.ts` (bot làm theo gợi ý, cá vào giỏ ≤ 25 s) |
| FR45 (AC-FR45.1–45.3) | unit + integration | `sim.zones.test.ts` (10 000 mẫu mỗi vùng), `forgery.int.test.ts: "zone from server"` |
| FR23 / R66 | integration | `room.int.test.ts: "telemetry does not reset afk"` (chỉ telemetry 5 phút → bị đưa ra sảnh) |
| FR23 (AC-FR23.5–23.6) | integration | `room.int.test.ts: "afk while waiting returns to idle"`, `"held reel counts as activity"` |
| FR10 (AC-FR10.4) | unit | `sim.fight.test.ts: "fish escapes after fightTimeoutSec"` |
| FR12 / BR18 (AC-FR12.7–12.8) | integration | `dbDown.int.test.ts: "late commit yields landed"`, `"room deleted during saving still saves"` (DB container paused, không stop) |
| BR15 (AC-FR16.6) | integration | `shop.int.test.ts: "repeated requestId charges once"` |
| FR11 (AC-FR11.1) | integration | `forgery.int.test.ts: "unknown event logged and rate-limited"` |
| FR27 (AC-FR27.7–27.8), FR46 (AC-FR46.1–46.3) | e2e | `apps/client/e2e/keyboard-only.spec.ts` (chuột lên nước không quăng; luồng chỉ bàn phím), `one-screen.spec.ts` (3 cỡ cửa sổ, `document.scrollingElement.scrollHeight <= innerHeight`) |
| R128 / BR18 | integration | `dbDown.int.test.ts: "reconnect during saving cannot cast"` |
| BR15 (AC-FR16.6) | integration | `shop.int.test.ts: "resend after reconnect from lobby charges once"`, `"resend after server restart charges once"` |
| BR20 (AC-FR46.3–46.5) | e2e | `apps/client/e2e/overlay-keys.spec.ts` (mở sổ tay khi chờ, cá cắn, Space giật được; focus nút thì Space bấm nút), `fullscreen.spec.ts` |
| FR49 (AC-FR49.3–49.4) | integration + unit | `players.int.test.ts: "look persists"`, `looks.test.ts: "no idle anim at motion 0"` |
| FR47 (AC-FR47.1–47.5) | integration + e2e | `card.int.test.ts: "same room only"`, `apps/client/e2e/player-card.spec.ts` |
| FR48 (AC-FR48.1–48.3), FR49 (AC-FR49.1–49.2) | unit + e2e | `ambient.test.ts` (không gọi socket; M=0 thì vị trí không đổi), `looks.test.ts` (8 tổ hợp khác nhau), `fishing.int.test.ts: "same results with ambient off"` |
| FR27 (AC-FR27.6), FR44 (AC-FR44.7–44.8), FR35 (AC-FR35.4) | e2e | `apps/client/e2e/settings-keyboard.spec.ts`, `bite-feedback.spec.ts`, `lane-depth.spec.ts` |
| FR25 / R71 | integration + e2e | `session.int.test.ts: "replaced tab does not reconnect"`, `"attach order by handshake seq"` |
| FR37 (AC-FR37.1–37.3) | integration + e2e | `fishlog.int.test.ts`, `apps/client/e2e/fishlog.spec.ts` |
| FR38 (AC-FR38.1–38.3) | integration | `room.int.test.ts: "reactions"` |
| FR39 (AC-FR39.1–39.4) | unit | `apps/client/test/nextGoal.test.ts` |
| FR40 (AC-FR40.1–40.2) | unit + integration | `sim.wait.test.ts: "bait shortens wait"` (10 000 mẫu), `forgery.int.test.ts` |
| FR41 (AC-FR41.1–41.3) | unit + e2e | `settings.test.ts`, `apps/client/e2e/reduced-motion.spec.ts` (emulate `prefers-reduced-motion`, ảnh chụp không rung) |
| FR42 (AC-FR42.1–42.3) | e2e | `keyboard.spec.ts: "toggle reel"` |
| FR43 (AC-FR43.1–43.4) | integration | `fishing.int.test.ts: "wide strike"`, `forgery.int.test.ts: "wide strike only boolean"` |
| FR44 (AC-FR44.1–44.6) | unit + e2e | `feedbackDirector.test.ts` (mọi sự kiện chính có ≥ 1 cue hình và ≥ 1 cue âm; sự kiện người khác −12 dB, không sáng làn mình), `apps/client/e2e/muted-readability.spec.ts`, kiểm ảnh xám own vs others |
| NFR1, NFR2 | manual + telemetry | buổi chơi thử, `jq` trên log; NFR1 đo cả lúc 8 người cùng kéo cá (nhiều hạt, rung) |
| NFR3 | load | `scripts/bots.ts` |
| NFR4 | integration + manual | `restart.int.test.ts`, kill server khi chơi thử |
| NFR6, NFR7 | integration | `forgery.int.test.ts: "rate limit"`, `players.int.test.ts: "token hashed, not logged (HTTP and socket handshake)"`, `players.int.test.ts: "409 when already registered"` |

## Rollout & rollback [S F]

- **Rollout:** mỗi ticket merge vào `main` khi test xanh và chơi thử được; chạy `docker compose up --build`; migration tự chạy lúc `app` khởi động.
- **Rollback:** `git checkout <tag trước>` rồi `docker compose up --build`; nếu migration mới cần huỷ: `pnpm -F @fish/server migrate:down`. Dữ liệu người chơi giữ nguyên qua rollback code nếu không có migration down.

## Open questions [S F]

| Question | Blocks | Owner |
|----------|--------|-------|
| Filter nước Phaser 4 có giữ ≥ 55 FPS trên GPU tích hợp không | no (spike đầu PLAN, có phương án hạ cấp) | người làm, đo bằng telemetry |
| Hệ số mô hình kéo và trọng số độ hiếm có cho cảm giác "giống thật" không | no | chủ dự án tinh chỉnh trong `config/game.json` khi chơi thử |

## ADR links [F]

- `docs/adr/0001-server-authoritative-simulation-in-shared-package.md` — mô phỏng thuần trong `packages/shared`, server chạy thật 20 Hz, client dùng để dự đoán hình ảnh.
- `docs/adr/0002-guest-identity-by-hashed-bearer-token.md` — token ngẫu nhiên 256-bit, DB chỉ lưu SHA-256, một phiên mỗi người chơi.
- `docs/adr/0003-phaser-4-for-client-rendering.md` — Phaser 4 (Filter API) thay Phaser 3 trước khi có code (Q52).

## Approval [opt]

- **Approved by:** Project owner (chat, `/wf:greenfield`)
- **Date:** 2026-12-05
- **Notes:** Duyệt sau review vòng 4 (AskUserQuestion: "Duyệt cả ba" — DESIGN, các phần sửa SPEC FR27/FR46–FR49/BR20/SCR9, ADR 0001–0003).
