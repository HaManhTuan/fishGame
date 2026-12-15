# Tickets: Fishing web — câu cá online nhiều người, giống thật

- **Slug:** `fishing-web`
- **Template:** v2
- **Plan:** `artifacts/plans/fishing-web.md`
- **SPEC:** `artifacts/specs/fishing-web.md`

Ticket `T<n>` ứng với step `S<n>` của PLAN (T21, T22 tách từ T19 sau review); file, lệnh chạy và thứ tự chi tiết nằm ở step đó. Mọi ticket: viết test trước và thấy đỏ, `pnpm lint && pnpm typecheck` xanh, `wf:dual-review` trước khi merge. Ticket có UI áp dụng skill `frontend-design`.

## Dependency graph [L S F]

```mermaid
flowchart LR
  T1 --> T11
  T2 --> T3 --> T4 --> T5 --> T6 --> T9
  T3 --> T7 --> T8 --> T9
  T9 --> T10 --> T18
  T10 --> T16
  T9 --> T11 --> T12 --> T13
  T13 --> T16 --> T19
  T13 --> T17
  T13 --> T21
  T13 --> T22
  T9 --> T14 --> T15
  T12 --> T15
  T14 --> T17
  T12 --> T18
  T13 --> T20
  T15 --> T20
  T17 --> T20
  T18 --> T20
  T19 --> T20
  T21 --> T20
  T22 --> T20
```

## Ready frontier [L S F]

Tickets whose **Blocked by** are all done:

- T1 (spike nước, chạy song song)
- T2 (khung monorepo)

## Tickets [L S F]

### T1 — Đo Filter nước Phaser 4 với 8 làn trên máy tham chiếu

- **Kind:** chore
- **Priority:** Must
- **Size:** S
- **Covers:** NFR1
- **Goal:** Biết sớm Filter nước của Phaser 4 có giữ ≥ 55 FPS trên GPU tích hợp không, và chọn mức chất lượng mặc định cùng cách hạ cấp trước khi viết cảnh thật.
- **Acceptance criteria:**
  - Given trang spike chạy 5 phút trên laptop tham chiếu ở từng mức chất lượng, when đo FPS mỗi giây, then README ghi p5 FPS của từng mức và mức mặc định được chọn có p5 ≥ 55.
  - Given p5 FPS < 57 trong 5 giây, when bộ hạ cấp tự động chạy, then chuyển sang nước nửa độ phân giải, rồi nếu vẫn thấp thì bỏ lệch noise (giữ phản chiếu), theo DESIGN.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T1.1 | positive | mức 2 (Filter + 16 gợn + 8 dây + 40 sprite), 300 s | `p5Fps` in ra; nếu ≥ 55 thì chọn mức 2 | manual |
  | TC-T1.2 | negative | tăng tải GPU (64 gợn, `devicePixelRatio` 2) | trong ≤ 5 s chuyển nửa độ phân giải, rồi bỏ noise; FPS ≥ 55 lại | manual |

- **Out of scope:** code sản phẩm trong `apps/client`; nhân vật thật; mạng.
- **Files:** `spikes/water-filter/package.json`, `spikes/water-filter/index.html`, `spikes/water-filter/src/main.ts`, `spikes/water-filter/README.md`
- **Verify:** `cd spikes/water-filter && pnpm i --ignore-workspace && pnpm dev`; README có bảng p5 FPS theo mức và cấu hình máy
- **Edge cases:** none
- **Blocked by:** —
- **Blocks:** T11
- **Parallel?** yes
- **Status:** todo

### T2 — Dựng monorepo, compose và migration đầu tiên

- **Kind:** migration
- **Priority:** Must
- **Size:** M
- **Covers:** FR26, AC-FR26.1, AC-FR26.2, AC-FR26.3, NFR10
- **Goal:** Operator chạy `docker compose up` từ repo sạch và mở được trang client từ máy khác trong LAN; DB có đủ bảng và ràng buộc của DESIGN.
- **Acceptance criteria:**
  - AC-FR26.1, AC-FR26.2, AC-FR26.3 từ SPEC (bản đầy đủ chơi được kiểm lại ở T20).
  - Given DB mới, when migration up rồi down rồi up, then mọi bảng, check, unique và index có mặt và không lỗi.
  - Given cột `coins`, when ghi giá trị âm, then DB từ chối.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T2.1 | positive | `db-test` trống, chạy `migrate up` | đủ 6 bảng (`players`, `shop_requests`, `owned_gear`, `bait_stock`, `catch_records`, `basket_fish`) và index trong DESIGN | integration |
  | TC-T2.2 | positive | up → down → up | không lỗi, schema giống lần đầu | integration |
  | TC-T2.3 | negative | `UPDATE players SET coins = -1` | lỗi check 23514 | integration |
  | TC-T2.4 | positive | `SELECT lower('Đ')` trên DB ICU `und` | `đ` | integration |
  | TC-T2.5 | positive | `docker compose up --build`, máy B mở `http://<IP A>:3000` | trang client tải, `GET /api/health` 200 | manual |
  | TC-T2.6 | negative | cổng 3000 đã bị chiếm | log nêu rõ cổng bị chiếm, thoát mã khác 0 | manual |
  | TC-T2.7 | positive | `smoke.spec.ts` mở trang | tải được, header CSP `default-src 'self'` | e2e |
  | TC-T2.8 | positive | `pauseDb()` rồi `unpauseDb()` | query lỗi timeout khi pause, chạy lại sau unpause | integration |

- **Out of scope:** route nghiệp vụ, socket, cảnh game. Trong phạm vi: script `test`/`test:int`/`test:e2e`/`migrate:down`/`bots`, Playwright config, `.gitignore`, CSP và `bodyLimit`.
- **Files:** xem PLAN S2
- **Verify:** `docker compose --profile test up -d db-test && pnpm -F @fish/server test:int -- migrate && pnpm -F @fish/client test:e2e -- smoke` exit 0; `docker compose up --build` mở được từ máy khác
- **Edge cases:** EC10
- **Blocked by:** —
- **Blocks:** T3
- **Parallel?** no
- **Status:** todo

### T3 — Nạp và kiểm cấu hình game, mở cấu hình công khai

- **Kind:** contract
- **Priority:** Must
- **Size:** S
- **Covers:** FR24, AC-FR24.2, BR8
- **Goal:** Mọi số của game (xu, giá, loài, vùng, mồi, thời gian) nằm trong `config/game.json`, được kiểm chặt lúc khởi động, và client đọc phần công khai qua một endpoint.
- **Acceptance criteria:**
  - AC-FR24.2 từ SPEC (AC-FR24.1 cần tạo người chơi nên nằm ở T4).
  - Given config mặc định, when `GET /api/config/public`, then có `tensionWarn`, `reactions`, `looksCount`, `fightTimeoutSec`, số loài và giá đồ, và không có biến môi trường hay mật khẩu.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T3.1 | positive | `config/game.json` mặc định | `loadConfig` trả object đúng kiểu; bảng loài khớp BR8 | unit |
  | TC-T3.2 | negative | thiếu `species` | `ConfigError` nêu `species` | unit |
  | TC-T3.3 | negative | `zones` giảm dần hoặc giá âm | `ConfigError` nêu key | unit |
  | TC-T3.4 | negative | server khởi động với config hỏng | thoát mã khác 0, log nêu key | integration |
  | TC-T3.6 | positive | `GET /api/config/public` | các trường công khai, không có `DATABASE_URL` | integration |

- **Out of scope:** dùng các số này trong mô phỏng (T7, T8).
- **Files:** xem PLAN S3
- **Verify:** `pnpm -F @fish/shared test -- config && pnpm -F @fish/server test:int -- startup` exit 0
- **Edge cases:** EC11
- **Blocked by:** T2
- **Blocks:** T4, T7
- **Parallel?** no
- **Status:** todo

### T4 — Tạo người chơi khách bằng tên, quay lại bằng token

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR1, FR2, FR3, FR24, FR27, FR49, AC-FR24.1, AC-FR1.1, AC-FR1.2, AC-FR1.3, AC-FR1.4, AC-FR1.5, AC-FR2.1, AC-FR2.2, AC-FR2.3, AC-FR2.4, AC-FR2.5, AC-FR2.6, AC-FR2.7, AC-FR2.8, AC-FR3.1, AC-FR3.2, AC-FR3.3, AC-FR3.4, AC-FR49.3, BR1, BR2, NFR7
- **Goal:** Người chơi gõ tên là vào game với 100 xu và bộ đồ cấp 1; lần sau mở trang thì vào thẳng sảnh; tên sai luật bị báo đúng luật; dáng nhân vật được gán một lần và giữ mãi.
- **Acceptance criteria:**
  - AC-FR1.1 – AC-FR1.5, AC-FR2.1 – AC-FR2.8, AC-FR3.1 – AC-FR3.4 từ SPEC.
  - AC-FR24.1 từ SPEC.
  - AC-FR49.3 phần dữ liệu: `players.look` được gán khi tạo và không đổi qua các lần `GET /api/me`.
  - Given bất kỳ request tạo hay xác thực, when đọc toàn bộ log server, then không có chuỗi token gốc.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T4.1 | positive | `POST /api/players {name:"Tuan_99"}` | 201, token 64 hex; DB: 100 xu, cần 1, dây 1, mồi cơ bản, `look` trong [0, looksCount) | integration |
  | TC-T4.2 | negative | tên "ab", tên 17 ký tự, tên có "@", tên chứa từ tục | 400 nêu đúng luật; không có dòng mới | unit + integration |
  | TC-T4.3 | negative | "Cá1" dạng NFD sau khi đã có "Cá1" dạng NFC | 409 `NAME_TAKEN` | integration |
  | TC-T4.4 | negative | hai `POST` cùng tên song song | đúng một 201, một `NAME_TAKEN` | integration |
  | TC-T4.5 | positive | `GET /api/me` với Bearer hợp lệ | dữ liệu player, cùng `look` như lúc tạo | integration |
  | TC-T4.6 | negative | Bearer không khớp ai | 401; client xoá token, hiện màn tên | integration + e2e |
  | TC-T4.7 | negative | DB bị pause, Bearer hợp lệ | 503 "Lỗi máy chủ, thử lại sau" | integration |
  | TC-T4.8 | negative | grep log HTTP sau TC-T4.1 – T4.7 | không có token gốc | integration |
  | TC-T4.9 | positive | có token trong localStorage, mở trang | không thấy màn tên; `GET /api/me` ok (vào sảnh kiểm ở T6) | e2e |
  | TC-T4.10 | positive | màn tên chỉ dùng bàn phím: gõ tên, Enter | tạo được người chơi, màn tên đóng | e2e |
  | TC-T4.11 | negative | DB bị pause, `POST /api/players {name:"Lan_01"}` | 503 "Lỗi máy chủ, thử lại sau"; không token, không dòng | integration |
  | TC-T4.12 | negative | trình duyệt đã có token hợp lệ gửi `POST /api/players` | 409, không tạo người chơi thứ hai | integration |
  | TC-T4.13 | positive | tên đúng 16 ký tự hợp lệ | 201 | unit + integration |
  | TC-T4.14 | positive | `startingCoins = 250`, khởi động lại, tạo player | 250 xu | integration |
  | TC-T4.15 | negative | `GET /api/config/public` không token | 401 | integration |
  | TC-T4.16 | negative | đã có "Tuan_99", `POST {name:"tuan_99"}` | 409 `NAME_TAKEN`, số dòng không đổi | integration |
  | TC-T4.17 | negative | tên "tuan 99!" | "Tên chỉ gồm chữ, số và _" | unit |
  | TC-T4.18 | negative | tên dính từ tục "abcxyz1", "ab_xyz" (danh sách thử có "abcxyz", "xyz") | bị chặn | unit |
  | TC-T4.19 | edge | chat "abcxyz là gì" với danh sách thử chỉ có "xyz" | không bị che | unit |
  | TC-T4.20 | negative | DB pause, mở trang có token | "Lỗi máy chủ, thử lại sau" + nút thử lại; token còn; unpause, thử lại → vào được | e2e |
  | TC-T4.21 | edge | xoá localStorage, gửi lại tên "Tuan_99" | hiện màn tên, báo "Tên đã có người dùng" | e2e |

- **Out of scope:** socket, phòng, màn sảnh (T6); vẽ dáng nhân vật (T21).
- **Files:** xem PLAN S4
- **Verify:** `pnpm -F @fish/shared test -- name profanity && pnpm -F @fish/server test:int -- players dbDown && pnpm -F @fish/client test:e2e -- resume` exit 0
- **Edge cases:** EC1, EC12
- **Blocked by:** T3
- **Blocks:** T5
- **Parallel?** no
- **Status:** todo

### T5 — Mở kết nối socket có xác thực, phiên, giới hạn tần suất và chặn thông điệp giả

- **Kind:** contract
- **Priority:** Must
- **Size:** M
- **Covers:** FR11, AC-FR11.1, AC-FR11.4, NFR5, NFR6, NFR7
- **Goal:** Mọi event socket có hợp đồng zod chung giữa client và server; server chỉ nhận input hợp lệ từ phiên đã xác thực, ở tần suất cho phép.
- **Acceptance criteria:**
  - AC-FR11.1, AC-FR11.4 từ SPEC.
  - Given event không có trong `ClientEvents`, when gửi, then bị bỏ, log `rejected_message` có playerId, và tính vào rate limit.
  - Given hai handshake cùng token, when xác thực xong theo thứ tự ngược, then thứ tự gắn phiên theo số thứ tự handshake.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T5.1 | negative | handshake không token hoặc token sai | kết nối bị từ chối | integration |
  | TC-T5.2 | negative | `{event:"coins:add", amount:1000}` | bị bỏ, log `rejected_message`, xu không đổi | integration |
  | TC-T5.3 | negative | `fish:castRelease {power:"abc"}` | ack `BAD_REQUEST` | integration |
  | TC-T5.4 | negative | 30 event hợp lệ trong 1 s | 20 được xử lý, 10 bị bỏ với `RATE_LIMITED`; kết nối vẫn giữ | integration |
  | TC-T5.5 | positive | kết nối đúng token | `SessionRegistry` có một phiên; PlayerState tạo một lần | integration |
  | TC-T5.6 | edge | handshake 1 rồi 2, xác thực 2 xong trước | phiên của handshake 2 thắng | integration |
  | TC-T5.7 | negative | event 5 KB | bị ngắt/từ chối, server không đổi | integration |
  | TC-T5.8 | negative | grep log sau handshake | không có token gốc | integration |

- **Out of scope:** hành vi phòng và câu; thay phiên giữa hai tab (T18).
- **Files:** xem PLAN S5
- **Verify:** `pnpm -F @fish/server test:int -- forgery session players` exit 0
- **Edge cases:** EC4, EC5
- **Blocked by:** T4
- **Blocks:** T6
- **Parallel?** no
- **Status:** todo

### T6 — Sảnh live, Câu ngay, vào và rời phòng

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR4, FR5, FR6, FR33, AC-FR4.1, AC-FR4.2, AC-FR4.3, AC-FR5.1, AC-FR5.2, AC-FR6.1, AC-FR6.2, AC-FR33.1, AC-FR33.3, AC-FR33.4, BR9
- **Goal:** Người chơi thấy danh sách phòng cập nhật tức thì, bấm Câu ngay là vào phòng đông nhất còn chỗ, phòng không bao giờ quá 8 người, rời phòng là giải phóng ghế ngay.
- **Acceptance criteria:**
  - AC-FR4.1 – AC-FR4.3, AC-FR5.1 – AC-FR5.2, AC-FR6.1 – AC-FR6.2, AC-FR33.1, AC-FR33.3, AC-FR33.4 từ SPEC.
  - Given hai phòng cùng 5/8, when Câu ngay, then vào phòng tạo trước.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T6.1 | positive | Phòng #1 3/8, Phòng #2 6/8 | Câu ngay → Phòng #2 | unit |
  | TC-T6.2 | negative | 9 client Câu ngay cùng lúc | hai phòng, không phòng nào > 8 | integration |
  | TC-T6.3 | negative | `lobby:join` vào phòng 8/8 | `ROOM_FULL`, không đổi gì | integration |
  | TC-T6.4 | edge | phòng có 1 ghế Held, 0 Connected | phòng vẫn còn, hiện 1/8 | unit |
  | TC-T6.5 | positive | A rời Phòng #1 5/8 | sảnh thấy "Phòng #1 — 4/8" trong ≤ 1 s | integration |
  | TC-T6.6 | negative | A ở sảnh gửi `room:leave` | không đổi gì; B vẫn ở ghế 2 | integration |
  | TC-T6.7 | edge | người cuối rời Phòng #2 | Phòng #2 biến mất khỏi danh sách | integration |
  | TC-T6.8 | negative | Phòng #1 7/8, hai client `lobby:join` cùng lúc | đúng một vào, một `ROOM_FULL` | integration |
  | TC-T6.9 | positive | phòng 8/8 | sảnh hiện "Phòng #n — 8/8 (đầy)" | e2e |
  | TC-T6.10 | negative | token bị từ chối khi kết nối | client về màn nhập tên | e2e |
  | TC-T6.11 | positive | "Tuan_99" có 340 xu, 3 cá, token trong localStorage, mở trang | vào thẳng sảnh, thấy 340 xu và 3 cá | e2e |

- **Out of scope:** câu cá trong phòng (T9); giữ ghế khi mất mạng (T18); hủy trận khi rời (T9/T10).
- **Files:** xem PLAN S6
- **Verify:** `pnpm -F @fish/server test -- roomManager && pnpm -F @fish/server test:int -- lobby && pnpm -F @fish/client test:e2e -- lobby` exit 0
- **Edge cases:** EC2
- **Blocked by:** T5
- **Blocks:** T9
- **Parallel?** no
- **Status:** todo

### T7 — Mô phỏng quăng, vùng nước, chờ, cá cắn, giật và chọn loài

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR7, FR8, FR9, FR31, FR34, FR40, FR45, AC-FR7.1, AC-FR7.2, AC-FR7.3, AC-FR8.1, AC-FR9.1, AC-FR9.2, AC-FR9.3, AC-FR31.1, AC-FR31.2, AC-FR40.1, AC-FR45.1, AC-FR45.2, BR4, BR6, BR8, BR19
- **Goal:** Một hàm mô phỏng thuần, có seed, quyết định khoảng cách quăng, vùng, thời gian chờ, cá cắn, cửa sổ giật và loài/cân nặng, đúng mọi luật tỉ lệ của SPEC.
- **Acceptance criteria:**
  - AC-FR7.1 – AC-FR7.3, AC-FR8.1, AC-FR9.1 – AC-FR9.3, AC-FR31.1 – AC-FR31.2, AC-FR40.1, AC-FR45.1 – AC-FR45.2 từ SPEC (AC-FR40.2 là thông điệp giả, kiểm ở T9).
  - Given cùng seed và cùng chuỗi input, when chạy hai lần, then mọi sự kiện giống hệt (BR19).
  - Given đang Waiting quá `maxWaitSec`, when tick, then sim tự về Idle với sự kiện `autoReelIn`.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T7.1 | positive | lực 100 % với cần 1/2/3 | 20 / 26 / 32 m | unit |
  | TC-T7.2 | positive | khoảng cách 9.9 / 10 / 20 m | vùng gần / giữa / xa | unit |
  | TC-T7.3 | negative | giật trước khi phao nhúng, hoặc sau 900 ms + dung sai | không dính, kết quả `escaped` | unit |
  | TC-T7.4 | positive | 10 000 lần quăng mỗi loại mồi, seed cố định | tỉ lệ hiếm + huyền thoại: cơ bản < thường < xịn | unit |
  | TC-T7.5 | positive | 10 000 lần mỗi loại mồi | thời gian chờ trung bình: cơ bản > thường > xịn | unit |
  | TC-T7.6 | positive | 10 000 lần mỗi vùng | tỉ lệ hiếm và cân nặng tăng dần gần → xa | unit |
  | TC-T7.7 | edge | cấu hình chờ dài hơn `maxWaitSec` | `autoReelIn` đúng lúc `maxWaitSec` | unit |
  | TC-T7.8 | positive | cùng seed, cùng input, chạy hai lần | sự kiện giống hệt | unit |
  | TC-T7.9 | negative | Fighting, gửi castStart/castRelease | không vào Casting; xử lý như cuốn | unit |

- **Out of scope:** trận kéo (T8); socket và DB (T9).
- **Files:** xem PLAN S7
- **Verify:** `pnpm -F @fish/shared test -- sim` exit 0
- **Edge cases:** none
- **Blocked by:** T3
- **Blocks:** T8
- **Parallel?** yes
- **Status:** todo

### T8 — Mô phỏng kéo cá, cần cuốn nhanh, luật người mới và hết giờ kéo

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR10, FR32, FR36, AC-FR10.1, AC-FR10.2, AC-FR10.4, AC-FR32.1, AC-FR36.1, AC-FR36.2, AC-FR36.4, BR5
- **Goal:** Trận kéo có cảm giác giữ/nhả thật: cá giật, mệt dần, dây đứt khi căng quá, cần tốt cuốn nhanh hơn, người mới chắc chắn câu được con đầu, cá thoát sau 60 giây.
- **Acceptance criteria:**
  - AC-FR10.1, AC-FR10.2, AC-FR10.4, AC-FR32.1, AC-FR36.1, AC-FR36.2, AC-FR36.4 từ SPEC (các AC về thông điệp giả AC-FR32.2, AC-FR36.3 kiểm ở server, T9).
  - Given luật người mới, when kéo, then cá giật đúng `beginner.runs` lần.
  - Given cá lăng 15 kg với dây 12 kg, when giữ cuốn lúc cá còn khoẻ, then đứt; khi cá đã mệt thì lên được (EC13).
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T8.1 | positive | chép 2 kg, dây 3 kg, nhả khi cá giật | cá lên bờ | unit |
  | TC-T8.2 | negative | trắm cỏ 8 kg, dây 3 kg, giữ cuốn liên tục | `lineBreak` | unit |
  | TC-T8.3 | positive | cùng con cá, cần 1 vs cần 3, cuốn liên tục an toàn | cần 3 về 0 m sớm hơn | unit |
  | TC-T8.4 | edge | hooked, không cuốn 60 s | kết quả `fightTimeout` | unit |
  | TC-T8.5 | positive | `isBeginner` | cắn sau 3 s, loài thường ≤ 1 kg, cửa sổ 1.5 s, quăng ≤ 40 % | unit |
  | TC-T8.6 | edge | người mới giữ cuốn liên tục | dây không đứt | unit |
  | TC-T8.7 | negative | không phải người mới, gọi sim với cờ người mới từ input | sim chỉ đọc `isBeginner` từ trạng thái, bỏ qua input | unit |
  | TC-T8.8 | edge | người mới giật trượt rồi quăng lại | vẫn luật người mới | unit |
  | TC-T8.9 | edge | lăng 15 kg, dây 12 kg, cuốn khi khoẻ vs khi mệt | đứt vs lên bờ | unit |
  | TC-T8.10 | positive | người mới kéo con đầu | đúng 1 lần cá giật | unit |

- **Out of scope:** nạp `isBeginner` từ DB (T9); gợi ý trên màn hình (T13).
- **Files:** xem PLAN S8
- **Verify:** `pnpm -F @fish/shared test -- sim.fight sim.beginner` exit 0
- **Edge cases:** EC13
- **Blocked by:** T7
- **Blocks:** T9
- **Parallel?** yes
- **Status:** todo

### T9 — Câu cá end to end trên server: tick, snapshot, mồi, giỏ, cá lên bờ

- **Kind:** behavior
- **Priority:** Must
- **Size:** L
- **Covers:** FR7, FR8, FR11, FR12, FR13, FR18, FR32, FR34, FR36, FR40, FR43, FR45, AC-FR32.2, AC-FR36.3, AC-FR40.2, AC-FR8.2, AC-FR11.2, AC-FR11.3, AC-FR12.1, AC-FR12.2, AC-FR12.3, AC-FR13.1, AC-FR13.2, AC-FR13.3, AC-FR18.1, AC-FR18.2, AC-FR18.3, AC-FR34.1, AC-FR34.2, AC-FR34.3, AC-FR43.1, AC-FR43.2, AC-FR43.3, AC-FR45.3, BR3, BR6
- **Goal:** Hai client socket thật cùng phòng: một người quăng, cá cắn, giật, kéo, cá vào giỏ trong DB; người kia thấy cả quá trình qua snapshot; mọi kết quả do server quyết.
- **Acceptance criteria:**
  - AC-FR8.2, AC-FR11.2, AC-FR11.3, AC-FR12.1 – AC-FR12.3, AC-FR13.1 – AC-FR13.3, AC-FR18.1 – AC-FR18.3, AC-FR34.1 – AC-FR34.3 (34.2 qua TC-T9.19), AC-FR43.1 – AC-FR43.3, AC-FR45.3, AC-FR32.2, AC-FR36.3, AC-FR40.2 từ SPEC.
  - Given người mới chọn mồi xịn 10 lần, when câu con đầu, then mồi xịn vẫn 10.
  - Given người chơi chưa có cá nào trong `catch_records`, when kết nối và quăng, then dùng luật người mới; sau lần `landFish` đầu thì tắt.
  - Given kết quả `consumeBait` về sau khi ghế đã đổi `generation`, when xử lý, then bị bỏ.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T9.1 | positive | A quăng, giật đúng lúc, kéo tới 0 m | `fish:result landed`; `basket_fish` +1; `catch_records` +1 | integration |
  | TC-T9.2 | negative | client gửi `fish:landed {speciesId}` | bị bỏ, giỏ không đổi | integration |
  | TC-T9.3 | negative | `castRelease {power: 2.5}` | kẹp về 1.0 | integration |
  | TC-T9.4 | negative | 50 `fish:strike` trong 1 s | chỉ lần đầu được xử lý | integration |
  | TC-T9.5 | negative | giỏ 20/20, `castStart` | `BASKET_FULL` "Giỏ đầy — vào cửa hàng bán cá" | integration |
  | TC-T9.6 | edge | giỏ 19, cá lên bờ | giỏ 20, lần quăng sau bị khoá | integration |
  | TC-T9.7 | positive | A, B cùng Phòng #1; C ở Phòng #2; A quăng | B nhận snapshot có phao A trong < 200 ms; C không nhận | integration |
  | TC-T9.8 | positive / negative | mồi thường 10 lần / mồi xịn 0 lần / mồi cơ bản 50 lần | còn 9 / `NO_BAIT` không quăng / không giảm | integration |
  | TC-T9.9 | edge | Waiting, `fish:reelIn` | Idle, mồi đã mất, không tính giật hụt | integration |
  | TC-T9.10 | negative | Fighting, `fish:reelIn` | không tác dụng | integration |
  | TC-T9.11 | positive / negative | `settings:set {wideStrike:true}` giật sau 1.2 s / `false` / `{wideStrike: 10000}` | dính / "Cá đã chạy mất" / `BAD_REQUEST`, cửa sổ vẫn 1.5 s | integration |
  | TC-T9.12 | negative | client gửi `zone:"far"` | bị bỏ; vùng do server tính | integration |
  | TC-T9.13 | positive | player mới, quăng lần đầu | cắn sau 3 s (fake clock); sau khi lên bờ, lần sau dùng luật thường | integration |
  | TC-T9.14 | negative | người chơi đã có cá gửi `{beginner:true}` kèm castRelease | bị bỏ, luật thường | integration |
  | TC-T9.15 | negative | cần cấp 1, `fish:reel {rodTier:3}` | trường lạ bị từ chối, tốc độ cuốn cấp 1 | integration |
  | TC-T9.16 | negative | client gửi `{waitSec:0.5}` | bị từ chối, thời gian chờ do server | integration |
  | TC-T9.17 | positive | người mới, mồi xịn 10 (fixture), câu con đầu | mồi xịn vẫn 10 | integration |
  | TC-T9.18 | positive | A quăng 100 lần, B đo từ nhả tới snapshot có phao A | p95 < 200 ms | integration |
  | TC-T9.19 | edge | cấu hình thử: chờ cắn dài hơn `maxWaitSec`, Waiting | server tự thu, "Không có cá cắn", mồi đã dùng | integration |

- **Out of scope:** DB lỗi khi lưu (T10); mua và trang bị (T14); vẽ cảnh (T11).
- **Files:** xem PLAN S9
- **Verify:** `pnpm -F @fish/server test:int -- fishing room economy forgery` exit 0
- **Edge cases:** EC4, EC8
- **Blocked by:** T6, T8
- **Blocks:** T10, T11, T14, T16
- **Parallel?** no
- **Status:** todo

### T10 — Giữ cá an toàn khi DB lỗi, không mất dữ liệu khi server chết

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR12, FR33, FR36, AC-FR12.4, AC-FR12.5, AC-FR12.6, AC-FR12.7, AC-FR12.8, AC-FR33.2, AC-FR33.5, AC-FR36.6, BR15, BR18, NFR4
- **Goal:** Cá đã lên bờ không bao giờ bị mất hay nhân đôi khi DB chập chờn, khi người chơi rời phòng, mất mạng hay mở tab mới; server chết giữa chừng không làm lệch xu, đồ, giỏ.
- **Acceptance criteria:**
  - AC-FR12.4 – AC-FR12.8, AC-FR33.2, AC-FR33.5, AC-FR36.6 từ SPEC.
  - Given `landFish` commit xong nhưng phản hồi trễ quá timeout, when thử lại cùng `catchId`, then chỉ có một dòng `catch_records`.
  - Given kill server khi 4 client đang chơi, when khởi động lại, then xu, đồ, giỏ trong DB khớp ack cuối mỗi client nhận.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T10.1 | edge | pause `db-test`, cá lên bờ, unpause sau 10 s | "Đang lưu cá…", không quăng được, rồi cá vào giỏ | integration |
  | TC-T10.2 | negative | DB pause 31 s | "Lỗi máy chủ, cá chưa được lưu"; không có dòng cá | integration |
  | TC-T10.3 | edge | thử lại bắt đầu giây 28, commit giây 30.5 | cá vào giỏ; không thấy thông báo lỗi | integration |
  | TC-T10.4 | edge | commit xong, phản hồi trễ 3 s, thử lại | đúng một `catch_records` | integration |
  | TC-T10.5 | edge | đang lưu, A rời phòng (phòng bị xoá), DB về sau 10 s | cá vẫn vào giỏ | integration |
  | TC-T10.6 | negative | đang lưu, A rời, Câu ngay, giữ Space | `SAVING` "Đang lưu cá…" ở phòng mới | integration |
  | TC-T10.7 | negative | đang lưu, A mất mạng rồi kết nối lại | PlayerState giữ `pendingSave`, vẫn không quăng được | integration |
  | TC-T10.8 | edge | A Fighting, mồi thường 9, bấm Rời phòng | không ghi cá, mồi vẫn 9 | integration |
  | TC-T10.9 | edge | người mới, cá đầu không lưu được sau 30 s | lần quăng sau vẫn luật người mới | integration |
  | TC-T10.10 | positive | kill server giữa buổi, khởi động lại | snapshot DB khớp ack cuối | integration |
  | TC-T10.11 | positive | một lỗi DB trong chu kỳ 30 s | log tổng hợp có `db_errors` > 0 và một dòng `warn` | integration |

- **Out of scope:** chống mua lặp (T14).
- **Files:** xem PLAN S10
- **Verify:** `docker compose --profile test up -d db-test && pnpm -F @fish/server test:int -- dbDown restart metrics` exit 0
- **Edge cases:** EC9, EC10, EC15
- **Blocked by:** T9
- **Blocks:** T16, T18
- **Parallel?** yes
- **Status:** todo

### T11 — Vẽ cảnh hồ Phaser 4 với 8 làn, dây, phao, nước và dự đoán

- **Kind:** behavior
- **Priority:** Must
- **Size:** L
- **Covers:** FR13, FR35, AC-FR35.1, AC-FR35.2, AC-FR35.4, NFR1, NFR2
- **Goal:** Người chơi thấy hồ nhìn từ sau lưng với 8 làn cố định, dây và phao của mọi người chuyển động mượt theo server, không bao giờ đè lên nhau, phao của mình nổi bật nhất.
- **Acceptance criteria:**
  - AC-FR35.1, AC-FR35.2, AC-FR35.4 từ SPEC.
  - Given thiếu một file asset, when tải cảnh, then cảnh vẫn chạy với hình thay thế và log `warn`.
  - Given đang chơi, when mỗi 10 s, then client gửi `telemetry {fps, rttMs}`; lần quăng đầu gửi `firstCast`.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T11.1 | positive | mọi ghế 0–7 × d ∈ [0, 32] × wobble ∈ [−1, 1] | phao, ngọn cần, dây nằm trong làn | unit |
  | TC-T11.2 | negative | hai ghế kề nhau ở mọi d | hình chữ nhật làn không giao nhau | unit |
  | TC-T11.3 | positive | 8 client quăng 100 % rồi kéo | ảnh chụp: không đè nhau | e2e |
  | TC-T11.4 | positive | quăng 20 % rồi 100 % | phao lần sau cao hơn và nhỏ hơn | e2e |
  | TC-T11.5 | negative | xoá một frame atlas | cảnh vẫn chạy, có `warn` | e2e |
  | TC-T11.6 | positive | chơi 30 s | server log có `client_fps`, `client_rtt_ms` | integration |
  | TC-T11.7 | positive | đưa chuỗi FPS có p5 < 57 trong 5 s | nước nửa độ phân giải; vẫn thấp → bỏ noise, giữ phản chiếu | unit |
  | TC-T11.8 | negative | chỉ gửi telemetry 5 phút | không reset AFK (kiểm lại ở T18); log có `client_first_cast_ms` sau lần quăng đầu | integration |

- **Out of scope:** phím và HUD (T12; e2e ở ticket này gửi input qua `window.__fishTest`); âm thanh (T13); nhân vật chi tiết (T21) và sinh vật (T22).
- **Files:** xem PLAN S11
- **Verify:** `pnpm -F @fish/server test:int -- telemetry && pnpm -F @fish/client test -- laneLayout waterQuality && pnpm -F @fish/client test:e2e -- eight-players lane-depth asset-fallback` exit 0
- **Edge cases:** none
- **Blocked by:** T1, T9
- **Blocks:** T12
- **Parallel?** no
- **Status:** todo

### T12 — Câu bằng bàn phím trên một màn hình có HUD và lớp phủ

- **Kind:** behavior
- **Priority:** Must
- **Size:** L
- **Covers:** FR27, FR46, FR10, AC-FR10.3, AC-FR27.1, AC-FR27.2, AC-FR27.7, AC-FR46.1, AC-FR46.2, AC-FR46.3, AC-FR46.5, BR20, NFR9
- **Goal:** Mọi thao tác câu làm bằng bàn phím, cả trò chơi nằm gọn một màn hình 16:9 với HUD trên cùng, lớp phủ mở mà vẫn câu được, chuột không bao giờ quăng câu.
- **Acceptance criteria:**
  - AC-FR10.3, AC-FR27.1, AC-FR27.2, AC-FR27.7, AC-FR46.1 – AC-FR46.3, AC-FR46.5 từ SPEC (AC-FR42.1, AC-FR42.3 cần công tắc Cài đặt nên ở T13). Lớp phủ ở ticket này chỉ có khung và tiêu đề.
  - Given mọi màn, when chạy axe, then 0 lỗi và focus luôn nhìn thấy.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T12.1 | positive | chỉ bàn phím, mồi cơ bản: tên → Câu ngay → giữ/nhả Space → Space → giữ Space | cá vào giỏ | e2e |
  | TC-T12.2 | negative | bấm, giữ, nhả chuột trên mặt nước | không có `fish:*` nào được gửi | e2e |
  | TC-T12.5 | positive | cửa sổ 1280×720, 1440×900, 1920×1080 | `scrollHeight <= innerHeight`, khung 16:9 có viền | e2e |
  | TC-T12.6 | negative | mở khung lớp phủ Sổ tay (N) khi chờ, cá cắn, Space | giật được cá | e2e |
  | TC-T12.8 | positive | F rồi F | vào rồi ra toàn màn hình | e2e |
  | TC-T12.9 | edge | độ căng server gửi | vòng đo khớp trong một khung hình | e2e |
  | TC-T12.10 | positive | axe trên sảnh, phòng, lớp phủ | 0 lỗi | e2e |
  | TC-T12.11 | positive | Idle, bấm N | khung lớp phủ mở bên phải, người khác vẫn cử động phía sau, Esc đóng | e2e |

- **Out of scope:** nội dung từng lớp phủ (T13, T15, T17); ô chat (T16); đổi mồi bằng phím 1/2/3 có hiệu lực (T14, T15); âm thanh (T13).
- **Files:** xem PLAN S12
- **Verify:** `pnpm -F @fish/client test:e2e -- keyboard-only one-screen overlay-keys fullscreen` exit 0
- **Edge cases:** EC14
- **Blocked by:** T11
- **Blocks:** T13, T15, T16, T17, T18, T19, T21, T22
- **Parallel?** no
- **Status:** todo

### T13 — Cảm giác từng pha: hình, âm, chuyển động và cài đặt

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR28, FR36, FR41, FR42, FR43, FR44, FR46, AC-FR42.1, AC-FR42.3, AC-FR46.4, AC-FR28.1, AC-FR28.3, AC-FR36.5, AC-FR41.1, AC-FR41.2, AC-FR41.3, AC-FR43.4, AC-FR44.1, AC-FR44.2, AC-FR44.3, AC-FR44.4, AC-FR44.5, AC-FR44.6, AC-FR44.7, AC-FR44.8, NFR9
- **Goal:** Mỗi khoảnh khắc quan trọng của dây mình có tín hiệu hình và âm riêng, đọc được cả khi tắt tiếng hay tắt chuyển động; người mới được dẫn từng bước tới con cá đầu.
- **Acceptance criteria:**
  - AC-FR28.1, AC-FR28.3, AC-FR36.5, AC-FR41.1 – AC-FR41.3, AC-FR43.4, AC-FR44.1 – AC-FR44.8, AC-FR46.4, AC-FR42.1, AC-FR42.3 từ SPEC (AC-FR28.2 cần thông báo cá hiếm nên nằm ở T16; AC-FR27.6 cần sổ tay nên nằm ở T17).
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T13.1 | positive | mọi sự kiện chính của dây mình | ≥ 1 cue hình và ≥ 1 cue âm; tiếng cá cắn, phao rơi, đứt dây, kèn độ hiếm là bốn âm khác nhau | unit |
  | TC-T13.2 | negative | ghế bên cạnh có cá cắn | không có tiếng cá cắn cho mình; không sáng làn mình | unit |
  | TC-T13.3 | positive | tắt tiếng, tải lại | vẫn tắt | e2e |
  | TC-T13.4 | negative | localStorage bị chặn, tắt tiếng / đổi chuyển động | áp dụng trong phiên, không lỗi; tải lại thì về mặc định | e2e |
  | TC-T13.5 | positive | emulate `prefers-reduced-motion`, lần đầu | chuyển động 0 %, ảnh chụp không rung | e2e |
  | TC-T13.6 | positive | tắt tiếng + 0 % chuyển động, đi qua mọi pha | mỗi pha có tín hiệu hình riêng | e2e |
  | TC-T13.7 | positive | bật dấu "!", tải lại, cá cắn | "!" hiện; mặc định thì không | e2e |
  | TC-T13.8 | positive | người chơi mới có 10 mồi xịn (fixture) làm theo gợi ý | cá vào giỏ ≤ 25 s, cá giật đúng một lần, mồi xịn vẫn 10 | e2e |
  | TC-T13.9 | edge | trong Cài đặt, Tab tới công tắc Tắt tiếng, Space; rồi bật nới cửa sổ giật, Esc, tải lại | công tắc đổi, không quăng; nới cửa sổ vẫn bật | e2e |
  | TC-T13.10 | positive | ảnh xám 8 người | phao, dây, nhân vật mình tương phản cao nhất | e2e |
  | TC-T13.11 | positive | 8 người, chuyển động 100 %, cá cắn câu A rồi A giật trúng | làn A sáng hơn, làn khác tối; hit-stop 60 ± 20 ms | e2e |
  | TC-T13.12 | edge | đặt chuyển động 40 %, tải lại | vẫn 40 % | unit + e2e |
  | TC-T13.13 | positive / edge | bật bấm-để-cuốn: bấm Space một lần khi kéo / trận sau | cuốn tới khi bấm lại / trận mới bắt đầu không cuốn | e2e |

- **Out of scope:** sinh vật hồ (T22).
- **Files:** xem PLAN S13
- **Verify:** `pnpm -F @fish/client test -- feedbackDirector settings && pnpm -F @fish/client test:e2e -- mute reduced-motion muted-readability bite-feedback settings-keyboard first-catch keyboard` exit 0
- **Edge cases:** none
- **Blocked by:** T12
- **Blocks:** T16, T17, T20, T21, T22
- **Parallel?** yes
- **Status:** todo

### T14 — Mua, trang bị, chọn mồi, bán cá trên server không bao giờ lệch xu

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR16, FR17, FR19, FR20, FR31, AC-FR16.1, AC-FR16.2, AC-FR16.3, AC-FR16.4, AC-FR16.5, AC-FR16.6, AC-FR17.1, AC-FR17.2, AC-FR17.3, AC-FR17.4, AC-FR19.1, AC-FR19.2, AC-FR19.3, AC-FR19.4, AC-FR20.3, AC-FR31.3, BR4, BR5, BR6, BR7, BR15, BR16
- **Goal:** Người chơi bán cá lấy xu và mua đồ tốt hơn; mọi thay đổi xu, đồ, giỏ nằm trong giao dịch, không âm, không lặp dù bấm hai lần, mất mạng hay server khởi động lại.
- **Acceptance criteria:**
  - AC-FR16.1 – AC-FR16.6, AC-FR17.1 – AC-FR17.4, AC-FR19.1 – AC-FR19.4, AC-FR20.3, AC-FR31.3 từ SPEC.
  - Given giá/kg 20 và cá 2.04 kg, when bán, then cộng 40 xu (làm tròn xuống).
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T14.1 | positive | 700 xu, mua cần 2 | 100 xu, sở hữu cần 2 | integration |
  | TC-T14.2 | negative | 500 xu, mua cần 2 | `NOT_ENOUGH_COINS`, 500 xu | integration |
  | TC-T14.3 | edge | 600 xu, hai `shop:buy` khác `requestId` song song | một lần mua, 0 xu | integration |
  | TC-T14.4 | negative | DB pause, mua | "Lỗi máy chủ, thử lại sau"; không đổi | integration |
  | TC-T14.5 | negative | đã có cần 2, mua lại | "Đã sở hữu", xu giữ nguyên | integration |
  | TC-T14.6 | negative | cùng `requestId` gửi lại sau mất kết nối ở sảnh / sau restart server | ack giống lần đầu, trừ xu một lần | integration |
  | TC-T14.7 | positive / negative | trang bị dây 2 đã có / cần 3 chưa có / đổi dây khi Fighting | lần kéo sau 6 kg / từ chối / `NOT_IDLE` | integration |
  | TC-T14.8 | negative | Waiting với mồi cơ bản, có 10 mồi xịn: chọn mồi xịn hoặc mua cần | `NOT_IDLE`, xu không đổi; lần cắn này dùng trọng số mồi cơ bản; mồi xịn vẫn 10 | integration |
  | TC-T14.9 | positive | bán hết: chép 2.0 kg + rô phi 0.5 kg, 100 xu | 145 xu, giỏ trống | integration |
  | TC-T14.10 | negative | bán lại con đã bán / bán cá của B | không cộng xu / từ chối | integration |
  | TC-T14.11 | positive | `price(20, 2040 g)` | 40 | unit |
  | TC-T14.12 | positive | giỏ 3 cá, bán một con | giỏ 2, xu tăng đúng giá con đó | integration |

- **Out of scope:** giao diện cửa hàng (T15).
- **Files:** xem PLAN S14
- **Verify:** `pnpm -F @fish/shared test -- price && pnpm -F @fish/server test:int -- economy shop fishing` exit 0
- **Edge cases:** EC3
- **Blocked by:** T9
- **Blocks:** T15, T17
- **Parallel?** yes
- **Status:** todo

### T15 — Mở cửa hàng bằng bàn phím và gợi ý món kế tiếp

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR20, FR27, FR39, AC-FR20.1, AC-FR20.2, AC-FR27.4, AC-FR27.8, AC-FR39.1, AC-FR39.2, AC-FR39.3, AC-FR39.4
- **Goal:** Người chơi mở cửa hàng khi rảnh tay, mua/trang bị/bán hoàn toàn bằng bàn phím, và sau mỗi lần bán biết còn thiếu bao nhiêu xu cho món tiếp theo.
- **Acceptance criteria:**
  - AC-FR20.1, AC-FR20.2, AC-FR27.4, AC-FR27.8, AC-FR39.1 – AC-FR39.4 từ SPEC.
  - Given mất kết nối giữa lúc mua, when kết nối lại, then client gửi lại đúng `requestId` cũ.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T15.1 | positive | Idle trong phòng, C | cửa hàng mở, vẫn giữ ghế | e2e |
  | TC-T15.2 | negative | Waiting rồi Fighting: bấm nút Cửa hàng hoặc C | nút bị khoá, cửa hàng không mở | e2e |
  | TC-T15.3 | positive | sảnh, 700 xu, 2 cá; chỉ bàn phím mua dây 2, trang bị, bán hết | xong không cần chuột | e2e |
  | TC-T15.4 | positive | cần 1, dây 1, còn 280 xu | "Dây cấp 2: cần thêm 120 xu" | unit |
  | TC-T15.5 | negative | đã có cần 3 và dây 3 | không gợi ý | unit |
  | TC-T15.6 | edge | 450 xu | "Đủ xu mua Dây cấp 2" | unit |
  | TC-T15.7 | edge | có cần 1 và 3, dây 3 | không gợi ý cần 2 | unit |
  | TC-T15.8 | positive | Idle, 9 mồi thường; chỉ bàn phím: 2, quăng, giật, cuốn tới khi lên bờ, C, bán | cá lên bờ, mồi thường còn 8, bán xong | e2e |
  | TC-T15.9 | edge | ngắt socket giữa lúc mua, kết nối lại | client gửi lại cùng `requestId`; xu trừ một lần | e2e |

- **Out of scope:** logic xu trên server (T14).
- **Files:** xem PLAN S15
- **Verify:** `pnpm -F @fish/client test -- nextGoal && pnpm -F @fish/client test:e2e -- shop` exit 0
- **Edge cases:** EC3
- **Blocked by:** T12, T14
- **Blocks:** T20
- **Parallel?** yes
- **Status:** todo

### T16 — Chat trong phòng, thông báo cá hiếm và phản ứng

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR14, FR15, FR27, FR28, FR38, FR42, BR18, AC-FR27.3, AC-FR28.2, AC-FR42.2, AC-FR14.1, AC-FR14.2, AC-FR14.3, AC-FR14.4, AC-FR14.5, AC-FR14.6, AC-FR15.1, AC-FR15.2, AC-FR15.3, AC-FR38.1, AC-FR38.2, AC-FR38.3, BR12, BR13
- **Goal:** Người cùng phòng nói chuyện được, cùng thấy khi ai đó câu được cá hiếm và vỗ tay chúc mừng, không lan sang phòng khác.
- **Acceptance criteria:**
  - AC-FR14.1 – AC-FR14.6, AC-FR15.1 – AC-FR15.3, AC-FR38.1 – AC-FR38.3, AC-FR27.3, AC-FR28.2, AC-FR42.2 từ SPEC.
  - Given cá hiếm lưu muộn sau khi người bắt đã rời, when lưu xong, then phòng nơi cá lên bờ thấy thông báo không có nút phản ứng; phòng đã xoá thì không gửi.
  - Given tên hoặc tin nhắn chứa HTML, when hiển thị, then hiện nguyên văn dạng chữ, không chạy.
  - Given người bắt đã rời phòng, when gửi `room:react`, then `NOT_FOUND`.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T16.1 | positive | A gửi "chào cả nhà" | B cùng phòng thấy; C phòng khác không | integration |
  | TC-T16.2 | negative | tin thứ hai sau 0.4 s / 201 code point | "Gửi chậm lại" / "Tối đa 200 ký tự" | integration |
  | TC-T16.3 | edge | tin có từ tục / "lon bia du lịch với các bạn" | `***` / nguyên văn | integration |
  | TC-T16.4 | edge | D vào sau | không thấy tin cũ | integration |
  | TC-T16.5 | positive | A kéo lăng 9.2 kg | 5 người cùng phòng thấy thông báo | integration |
  | TC-T16.6 | negative | A kéo rô phi / C ở phòng khác | không thông báo / C không nhận | integration |
  | TC-T16.7 | positive | B vỗ tay trong 10 s | mọi người thấy | integration |
  | TC-T16.8 | negative | A tự phản ứng / C phòng khác / B sau 10 s / B bấm 5 lần | bị bỏ / chỉ lần đầu | integration |
  | TC-T16.9 | negative | đang gõ chat, nhấn Space | chỉ thêm dấu cách, không quăng | e2e |
  | TC-T16.10 | negative | bật bấm-để-cuốn, đang gõ chat, Space | không đổi trạng thái cuốn | e2e |
  | TC-T16.11 | negative | tên/chat chuỗi HTML img có thuộc tính onerror gọi alert | hiện nguyên văn, không chạy script | e2e |
  | TC-T16.12 | edge | đã tắt tiếng, cá hiếm được thông báo | hiện chữ, không phát âm | e2e |
  | TC-T16.13 | edge | A rời phòng khi cá hiếm đang lưu; DB về | phòng cũ thấy thông báo, `reactable:false` | integration |
  | TC-T16.14 | negative | như trên nhưng phòng đã bị xoá | không gửi thông báo, không lỗi | integration |

- **Out of scope:** nút phản ứng trên thẻ người chơi (T19, sau ticket này).
- **Files:** xem PLAN S16
- **Verify:** `pnpm -F @fish/server test:int -- chat announce && pnpm -F @fish/client test:e2e -- chat` exit 0
- **Edge cases:** EC5, EC14
- **Blocked by:** T9, T10, T12, T13
- **Blocks:** T19, T20
- **Parallel?** yes
- **Status:** todo

### T17 — Xem bảng xếp hạng và sổ tay cá

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR21, FR27, FR37, AC-FR27.6, AC-FR21.1, AC-FR21.2, AC-FR21.3, AC-FR21.4, AC-FR21.5, AC-FR21.6, AC-FR21.7, AC-FR21.8, AC-FR27.5, AC-FR37.1, AC-FR37.2, AC-FR37.3, BR14, BR20
- **Goal:** Người chơi thấy mình đứng đâu theo tổng xu và cá nặng nhất mỗi loài, và có sổ tay khoe các loài đã câu, mở xem bất cứ lúc nào mà không gián đoạn việc câu.
- **Acceptance criteria:**
  - AC-FR21.1 – AC-FR21.8, AC-FR27.5, AC-FR27.6, AC-FR37.1 – AC-FR37.3 từ SPEC.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T17.1 | positive | 25 người có cá lóc | 20 dòng giảm dần | integration |
  | TC-T17.2 | edge | kỷ lục đã bán / cá vừa lên bờ chưa bán | vẫn đứng đầu / đứng đầu ngay | integration |
  | TC-T17.3 | edge | chưa ai câu lăng | "Chưa có ai câu được loài này" | integration |
  | TC-T17.4 | positive | mua cần 2 / bán thêm 150 | tổng xu giữ 900 / thành 1050 | integration |
  | TC-T17.5 | negative | không có token | 401 | integration |
  | TC-T17.6 | positive | A hạng 5 | dòng A nổi bật | e2e |
  | TC-T17.7 | positive | bàn phím: mở Xếp hạng, sang tab Cá lóc | thấy bảng | e2e |
  | TC-T17.8 | positive / negative | sổ tay: loài đã câu / chưa câu | tên, độ hiếm, nặng nhất, số con / bóng đen | integration + e2e |
  | TC-T17.9 | positive | bàn phím: Cài đặt, bật nới cửa sổ, Esc, Sổ tay cá | cả hai thao tác được không cần chuột | e2e |
  | TC-T17.10 | negative | mở Sổ tay khi chờ, cá cắn, Space | giật được | e2e |
  | TC-T17.11 | edge | người chơi mới mở sổ tay | mọi loài là bóng đen | integration + e2e |
  | TC-T17.12 | edge | 3 chép, kỷ lục 2.4 kg, bán hết | sổ tay vẫn "Kỷ lục 2.4 kg", "3 con" | integration |

- **Out of scope:** thẻ người chơi (T19).
- **Files:** xem PLAN S17
- **Verify:** `pnpm -F @fish/server test:int -- leaderboard fishlog && pnpm -F @fish/client test:e2e -- fishlog leaderboard` exit 0
- **Edge cases:** none
- **Blocked by:** T12, T13, T14
- **Blocks:** T20
- **Parallel?** yes
- **Status:** todo

### T18 — Giữ ghế khi mất mạng, thay phiên khi mở tab mới, đưa người AFK ra sảnh

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR22, FR23, FR25, FR35, AC-FR22.1, AC-FR22.2, AC-FR22.3, AC-FR23.1, AC-FR23.2, AC-FR23.3, AC-FR23.4, AC-FR23.5, AC-FR23.6, AC-FR25.1, AC-FR25.2, AC-FR25.3, AC-FR35.3, BR10, BR11, BR17
- **Goal:** Mất mạng ngắn thì về đúng ghế và làn cũ; mở tab thứ hai thì tab mới tiếp quản gọn gàng; người bỏ máy bị nhắc rồi đưa ra sảnh để nhường chỗ.
- **Acceptance criteria:**
  - AC-FR22.1 – AC-FR22.3, AC-FR23.1 – AC-FR23.6, AC-FR25.1 – AC-FR25.3, AC-FR35.3 từ SPEC.
  - Given chỉ có `telemetry` trong 5 phút, when hết 5 phút, then người chơi về sảnh.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T18.1 | positive | A ghế 3 mất mạng 10 s rồi về | ghế 3, làn 3, Idle | integration |
  | TC-T18.2 | negative | mất mạng 31 s | ghế trống, người khác vào được, A về sảnh | integration |
  | TC-T18.3 | edge | mất mạng khi đang kéo, về sau 5 s | trận bị huỷ, giỏ không đổi | integration |
  | TC-T18.4 | positive | Idle 4 phút không input (fake clock) | cảnh báo; thêm 1 phút → về sảnh | integration |
  | TC-T18.5 | negative | cảnh báo rồi `activity` | cảnh báo đóng, đồng hồ đặt lại | integration |
  | TC-T18.6 | negative | chỉ `telemetry` 5 phút | về sảnh | integration |
  | TC-T18.7 | edge | Waiting 5 phút / Fighting giữ Space 5 phút | về sảnh, Idle / không bị đá | integration |
  | TC-T18.8 | positive | tab 2 cùng token | tab 1 "Bạn đã mở game ở nơi khác", không tự kết nối lại; tab 2 vào ghế cũ | integration + e2e |
  | TC-T18.9 | negative | tab 1 đã bị thay gửi bán cá | bị bỏ | integration |
  | TC-T18.10 | edge | tab 1 Fighting, mở tab 2 | tab 2 ghế cũ, Idle; không có `catch_records` mới; giỏ giữ nguyên | integration |
  | TC-T18.11 | edge | cá đang lưu (DB pause), mở tab mới | tab mới không quăng được; DB về → cá vào giỏ, kết quả tới tab mới | integration |
  | TC-T18.12 | edge | tới hạn AFK khi cá đang lưu | chờ lưu xong mới về sảnh; cá vẫn được lưu | integration |
  | TC-T18.13 | positive | 3 phút 50 giây, chỉ di chuột / mở cửa hàng / chat (cấu hình AFK ngắn) | client gửi `activity`, đồng hồ đặt lại, không có cảnh báo | e2e + integration |
  | TC-T18.14 | negative | đang có cảnh báo AFK, bấm phím | client gửi `activity`, cảnh báo đóng | e2e |

- **Out of scope:** lưu cá khi DB lỗi (T10).
- **Files:** xem PLAN S18
- **Verify:** `pnpm -F @fish/server test:int -- session afk && pnpm -F @fish/client test:e2e -- two-tabs afk` exit 0
- **Edge cases:** EC6, EC7
- **Blocked by:** T10, T12
- **Blocks:** T20
- **Parallel?** yes
- **Status:** todo

### T19 — Bấm vào nhân vật để xem thẻ người chơi và phản ứng

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR47, FR38, AC-FR47.1, AC-FR47.2, AC-FR47.3, AC-FR47.4, AC-FR47.5
- **Goal:** Bấm vào ai trong phòng là thấy thành tích của người đó, và chúc mừng được ngay trên thẻ khi họ vừa câu cá hiếm.
- **Acceptance criteria:**
  - AC-FR47.1 – AC-FR47.5 từ SPEC.
  - Given B có thông báo cá hiếm < 10 s, when A bấm Vỗ tay trên thẻ B, then `room:react` (T16) được gửi và mọi người thấy.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T19.1 | positive | A bấm B cùng phòng | thẻ: chép 4,2 kg, cần 2, dây 1, 37 con, 5/8 loài, 2.400 xu từng kiếm | integration + e2e |
  | TC-T19.2 | edge | B vừa câu cá hiếm, A bấm sau 3 s rồi 12 s | lần đầu có 3 nút phản ứng, lần sau không | e2e |
  | TC-T19.3 | negative | bấm ghế trống / xin thẻ người phòng khác | không có thẻ / `403 NOT_SAME_ROOM` | integration + e2e |
  | TC-T19.4 | negative | A bấm chính mình sau khi câu lăng | không có nút phản ứng | e2e |
  | TC-T19.5 | edge | D chưa câu con nào | "Chưa có cá nào. Đang câu con đầu tiên.", 0 con, 0/8 loài | e2e |
  | TC-T19.6 | positive | B mở thẻ A trong 10 s sau cá hiếm, bấm Vỗ tay | C thấy "Vỗ tay" trên đầu A, biến mất sau `reactions.showSec` | e2e |

- **Out of scope:** vẽ dáng (T21), sinh vật (T22).
- **Files:** xem PLAN S19
- **Verify:** `pnpm -F @fish/server test:int -- card && pnpm -F @fish/client test:e2e -- player-card` exit 0
- **Edge cases:** none
- **Blocked by:** T12, T16
- **Blocks:** T20
- **Parallel?** yes
- **Status:** todo

### T21 — Vẽ dáng dân câu riêng cho mỗi người

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR49, AC-FR49.1, AC-FR49.2, AC-FR49.4
- **Goal:** Mỗi người có dáng dân câu hồ dịch vụ riêng, dễ nhận ra, giữ nguyên qua các phòng; động tác rảnh tay làm cảnh sống động mà không gây rối khi kéo cá hay khi tắt chuyển động.
- **Acceptance criteria:**
  - AC-FR49.1, AC-FR49.2, AC-FR49.4 từ SPEC (AC-FR49.3 phần dữ liệu ở T4, phần hình kiểm lại ở đây).
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T21.1 | positive | 8 người, hai người cùng dáng | 8 ghế khác nhau, người vào sau đổi màu | unit |
  | TC-T21.2 | negative | B Fighting 30 s | không có động tác rảnh tay | unit |
  | TC-T21.3 | negative | chuyển động 0 %, B Idle 2 phút | không có động tác rảnh tay | unit |
  | TC-T21.4 | positive | A đổi phòng rồi tải lại | cùng mũ, áo, ghế, đồ | e2e |

- **Out of scope:** gán `look` khi tạo (T4).
- **Files:** xem PLAN S21
- **Verify:** `pnpm -F @fish/client test -- looks && pnpm -F @fish/client test:e2e -- looks` exit 0
- **Edge cases:** none
- **Blocked by:** T12, T13
- **Blocks:** T20
- **Parallel?** yes
- **Status:** todo

### T22 — Thêm sinh vật hồ chỉ để trang trí

- **Kind:** behavior
- **Priority:** Must
- **Size:** M
- **Covers:** FR48, AC-FR48.1, AC-FR48.2, AC-FR48.3, BR19
- **Goal:** Hồ có nhiều sinh vật cho cảm giác thật, phản ứng nhẹ với dây câu của mình, nhưng không bao giờ ảnh hưởng kết quả câu và đứng yên khi tắt chuyển động.
- **Acceptance criteria:**
  - AC-FR48.1 – AC-FR48.3 từ SPEC.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T22.1 | positive | chuyển động 100 %, 5 phút | đủ danh sách AC-FR48.1; ếch nhảy khi phao rơi trong 90 px | unit + manual |
  | TC-T22.2 | negative | hai phòng cùng seed, sinh vật bật vs tắt, 200 lần quăng | kết quả giống hệt; AmbientLife không gọi socket | unit + integration |
  | TC-T22.3 | edge | chuyển động 0 %, 1 phút | sinh vật đứng yên | unit |

- **Out of scope:** nhân vật (T21).
- **Files:** xem PLAN S22
- **Verify:** `pnpm -F @fish/client test -- ambient && pnpm -F @fish/server test:int -- determinism` exit 0
- **Edge cases:** none
- **Blocked by:** T12, T13
- **Blocks:** T20
- **Parallel?** yes
- **Status:** todo

### T20 — Chạy bot tải và buổi chơi thử, ghi số đo NFR

- **Kind:** observability
- **Priority:** Must
- **Size:** S
- **Covers:** NFR1, NFR2, NFR3, NFR4, NFR8, NFR10, FR26
- **Goal:** Có số đo thật cho hiệu năng, độ trễ, tải server, trình duyệt và thời gian khởi động, ghi vào file verify; operator có overlay F3 để xem tình trạng khi chơi.
- **Acceptance criteria:**
  - Given 4 phòng × 8 bot trong 10 phút, when đo, then CPU server < 70 % một nhân và không tick nào > 50 ms kéo dài.
  - Given buổi chơi thử 8 client 15 phút, when chạy `telemetry-report.sh`, then p5 FPS ≥ 55 và p95 RTT < 150 ms.
  - Given repo sạch trên máy có mạng, when `docker compose up`, then chơi được trong ≤ 5 phút, từ máy thứ hai trong LAN.
- **Test cases:**

  | ID | Type | Given / input | Expected | Level |
  |----|------|---------------|----------|-------|
  | TC-T20.1 | positive | `pnpm bots --rooms 4 --per-room 8 --duration 600` | không lỗi; `docker stats` CPU < 70 % | load |
  | TC-T20.2 | positive | 8 client 15 phút trên laptop tham chiếu | p5 FPS ≥ 55, p95 RTT < 150 ms | manual + telemetry |
  | TC-T20.3 | positive | Chrome, Firefox, Edge ở 1280×720 | chơi trọn một vòng câu-bán-mua | manual |
  | TC-T20.4 | positive | repo sạch, `docker compose up` | chơi được ≤ 5 phút; máy B vào cùng phòng | manual |
  | TC-T20.5 | negative | bot gửi 30 event/giây | bị giới hạn, server không quá tải | load |
  | TC-T20.6 | positive | kill container `app` giữa buổi, khởi động lại | xu, đồ, giỏ trong DB khớp ack cuối | manual |
  | TC-T20.7 | positive | 3 máy LAN tạo tên trong cùng một phút | cả 3 tạo được, không bị chặn theo IP | manual |

- **Out of scope:** chỉnh hệ số game (làm trong config sau buổi chơi thử).
- **Files:** xem PLAN S20
- **Verify:** `docker compose up --build -d && pnpm bots --rooms 4 --per-room 8 --duration 600 && scripts/telemetry-report.sh`; bảng NFR trong `artifacts/reviews/fishing-web-verify.md` có số đo
- **Edge cases:** none
- **Blocked by:** T13, T15, T16, T17, T18, T19, T21, T22
- **Blocks:** —
- **Parallel?** no
- **Status:** todo
