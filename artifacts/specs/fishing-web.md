# SPEC: Fishing web — câu cá online nhiều người, giống thật

- **Slug:** `fishing-web`
- **Template:** v2
- **Profile:** full
- **Status:** approved
- **Date:** `2026-12-05`
- **Owner:** Project owner (user who ran `/wf:greenfield`)
- **Supersedes:** none
- **Research:** `artifacts/research/fishing-web.md`

## Problem & context [L S F]

Câu cá đang là thú vui được nhiều người trẻ tham gia, nhưng đi câu thật cần thời gian, chỗ câu và đồ nghề. Chưa có một web câu cá mà bạn bè có thể cùng ngồi một phòng câu, thấy nhau câu, khoe cá to và nâng cấp đồ câu. Dự án này làm một web game câu cá 2D trên máy tính, trong đó cảm giác "giống thật" đến từ cơ chế quăng → chờ phao → giật → kéo căng dây (Q1, Q11), chơi cùng tối đa 8 người một hồ theo thời gian thực (Q2, Q7).

Mục tiêu dự án là vừa vui vừa học, nhưng phải ra được bản chơi được, chơi mượt và có cửa hàng đồ câu ảo bằng xu trong game (Q4, Q5). Bằng chứng và mọi câu trả lời: `artifacts/research/fishing-web.md`.

## Goals & non-goals [S F]

**Goals**

- G1: một người chơi mới gõ tên và đang câu trong một phòng trong vòng 30 giây kể từ khi mở trang.
- G2: tám người cùng một phòng câu suốt 15 phút mà không giật hình và không ai mất xu, đồ hay cá đã lưu.
- G3: vòng chơi câu → giỏ → bán → mua đồ tốt hơn → câu cá to hơn chạy trọn, đủ lý do để chơi tiếp.
- G4: không ai gian lận được kết quả câu (loài, cân nặng, xu) bằng cách sửa code phía trình duyệt.

**Non-goals**

- Chơi trên điện thoại / màn cảm ứng (Q3, Q26).
- Kiếm tiền thật hoặc bất kỳ thanh toán nào (Q5, Q26).
- Tài khoản bền vững qua nhiều máy (email, Google, mã khôi phục) (Q6, Q9, Q26).
- Đồ hoạ 3D (Q1).

## Stakeholders & roles [S F]

| Role | Who / how many | Needs from this feature | Served when |
|------|----------------|-------------------------|-------------|
| Guest player | người trẻ chơi trên máy tính; MVP: bạn bè cùng LAN, tối đa 8 người/phòng | Vào nhanh bằng tên, câu cá cùng người khác, bán cá, mua đồ, leo bảng xếp hạng | Câu được cá, xu và đồ còn nguyên khi quay lại cùng trình duyệt |
| Visitor (chưa có token) | bất kỳ ai mở trang lần đầu | Chọn một tên để trở thành guest player | Vào sảnh sau khi tên được chấp nhận |
| Operator | chủ dự án, 1 người | Chạy toàn bộ hệ thống bằng một lệnh, chỉnh số kinh tế/loài cá không sửa code | `docker compose up` chạy được; đổi file cấu hình và khởi động lại là có hiệu lực |
| Approver | chủ dự án | Đồng ý phạm vi MVP, luật kinh tế, cách chống gian lận | Approval ghi bên dưới |

## Success metrics [S F]

| Metric | Unit | Baseline | Target | Measured when / how |
|--------|------|----------|--------|---------------------|
| Frame rate với 8 người trong một phòng | FPS (p5 của mẫu mỗi giây) | unmeasured | ≥ 55 | Buổi chơi thử 15 phút, 8 client, đồng hồ FPS trong client ghi log |
| Độ trễ thao tác → phản hồi server | ms, p95 | unmeasured | < 150 | Cùng buổi chơi thử; client ghi round-trip của mọi thao tác câu |
| Mất dữ liệu đã lưu | sự cố | unmeasured | 0 | So sánh xu/đồ/giỏ trước và sau buổi chơi thử, có khởi động lại server giữa chừng |
| Thời gian từ mở trang tới lần quăng đầu (người mới) | s, trung vị | unmeasured | ≤ 30 | Buổi chơi thử; client ghi mốc mở trang và lần quăng đầu (Q36) |
| Vòng câu → bán → mua | lần chạy trọn | unmeasured | ≥ 1 mỗi người chơi thử | Log server: mỗi người có ít nhất một lần bán cá và một lần mua đồ |

- **Not success:** game chạy mượt khi chỉ có 1–2 người nhưng giật khi đủ 8 người; hoặc mượt nhưng xu/đồ bị lệch sau khi mất kết nối.

## Scope [L S F]

**In scope**

- Must: thông báo cá hiếm trong phòng (FR15), bảng xếp hạng (FR21), đá người treo máy (FR23), hiệu ứng mồi và cần (FR31, FR32), vào chơi bằng tên khách và token (FR1–FR3, FR25), sảnh và danh sách phòng, câu ngay (FR4–FR6), vòng câu quăng/chờ/giật/kéo (FR7–FR10), server quyết định kết quả (FR11), giỏ cá (FR12), thấy nhau câu (FR13), chat (FR14), cửa hàng mua/trang bị/bán và mồi tiêu hao (FR16–FR20), kết nối lại (FR22), file cấu hình kinh tế (FR24), chạy bằng Docker Compose (FR26), điều khiển bàn phím và tắt tiếng (FR27, FR28).
- Must (thêm sau review và research trải nghiệm): rời phòng (FR33), thu dây (FR34), làn cố định (FR35), lần câu đầu chắc chắn (FR36), sổ tay cá (FR37), phản ứng (FR38), mục tiêu kế tiếp (FR39), mồi rút ngắn chờ (FR40), trợ năng chuyển động / bấm để cuốn / nới cửa sổ giật (FR41–FR43), một màn hình + HUD trên (FR46), thẻ người chơi (FR47), sinh vật trong hồ (FR48), dáng người riêng (FR49), tín hiệu đa kênh (FR44), vùng xa gần (FR45).
- Should: none (Q35 — mọi tính năng đã chọn là Must).

**Out of scope**

- Won't (this iteration): bản mobile / cảm ứng (FR29) — quay lại khi có bản desktop ổn định (Q26).
- Won't: nạp tiền thật / thanh toán (FR30) — quay lại nếu dự án chuyển sang thương mại (Q5, Q26).
- Won't: tài khoản email/Google, khôi phục tài khoản qua máy khác (Q26).
- Won't: thời tiết/ngày đêm, nhiệm vụ, bạn bè, giao dịch giữa người chơi, admin panel, triển khai cloud (Q26).
- Won't: cấu hình đồ hoạ Thấp do người chơi chọn (Q55 không chọn; client tự hạ cấp để giữ NFR1); hiệu chỉnh độ trễ âm/hình.
- Won't: nhiều hồ khác nhau (Q12), đồ trang trí bán trong cửa hàng (Q13), tự chọn dáng người (Q76), tranh cá giữa người chơi (Q14), lưu lịch sử chat (Q22).

## Use cases [S F]

### UC1 — Vào game bằng tên khách

- **Actor:** Visitor / Guest player
- **Preconditions:** server đang chạy.
- **Trigger:** người dùng mở trang game.
- **Main flow:**
  1. Trình duyệt không có token; người dùng thấy màn nhập tên (SCR1) và gõ một tên.
  2. Server kiểm tra tên theo BR1, tạo người chơi với 100 xu và đồ cấp 1 (BR2), trả token.
  3. Trình duyệt lưu token; người chơi vào sảnh (SCR2).
- **Alternate flows:**
  - 1a. Trình duyệt đã có token hợp lệ → bỏ qua màn tên, vào thẳng sảnh với xu/đồ/giỏ của người chơi đó (FR3).
  - 1b. Server xác nhận token không thuộc người chơi nào (ví dụ DB đã bị xoá) → xoá token, quay về bước 1.
  - 1c. Server không kiểm được token vì DB lỗi → "Lỗi máy chủ, thử lại sau", nút thử lại; **giữ token** (AC-FR3.4).
- **Exception flows:**
  - 2a. Tên trùng (không phân biệt hoa thường) → "Tên đã có người dùng", không tạo gì.
  - 2b. Tên ngắn hơn 3, dài hơn 16 ký tự, có ký tự không cho phép hoặc từ tục → thông báo lỗi tương ứng, không tạo gì.
  - 2c. Không kết nối được server → "Không kết nối được máy chủ", nút thử lại.
- **Postconditions:** có đúng một người chơi với tên đó; trình duyệt giữ token của họ.

### UC2 — Vào một phòng câu

- **Actor:** Guest player
- **Preconditions:** người chơi ở sảnh.
- **Trigger:** bấm "Câu ngay" hoặc chọn một phòng trong danh sách.
- **Main flow:**
  1. Người chơi bấm "Câu ngay".
  2. Server chọn phòng còn chỗ có nhiều người nhất (BR9); nếu mọi phòng đầy hoặc chưa có phòng, tạo phòng mới; gán một chỗ ngồi trống.
  3. Người chơi thấy phòng câu (SCR3), chỗ ngồi của mình và những người đang câu khác.
- **Alternate flows:**
  - 1a. Người chơi chọn một phòng trong danh sách (vd "Phòng #1 — 5/8") → vào phòng đó ở chỗ trống.
- **Exception flows:**
  - 2a. Phòng đã chọn vừa đầy (người khác lấy chỗ cuối) → "Phòng đã đầy", người chơi ở lại sảnh, danh sách cập nhật.
- **Postconditions:** người chơi chiếm một chỗ ngồi; phòng không vượt 8 người.

### UC3 — Câu một con cá

- **Actor:** Guest player
- **Preconditions:** người chơi ngồi trong phòng, trạng thái câu là Idle (BR16), giỏ chưa đầy (BR3).
- **Trigger:** người chơi nhấn giữ phím Space.
- **Main flow:**
  1. Người chơi giữ Space, vòng đo lực trên đầu nhân vật tăng; nhả Space để quăng.
  2. Server nhận lực quăng, tính điểm rơi phao theo cần đang trang bị, trừ một lần mồi nếu mồi không phải mồi cơ bản (BR6); mọi người trong phòng thấy dây và phao.
  3. Sau một thời gian chờ, server quyết định có cá cắn và loài/cân nặng (BR8, mồi ảnh hưởng tỉ lệ cá hiếm); phao nhúng.
  4. Người chơi bấm Space trong cửa sổ giật; server xác nhận cá dính câu.
  5. Cá vùng vẫy; người chơi giữ Space để cuốn, nhả để thả dây; server tính độ căng và gửi về; vòng đo trên đầu nhân vật chuyển sang hiện độ căng.
  6. Khoảng cách về 0 → cá lên bờ; server lưu cá vào giỏ và bản ghi câu (BR3, BR14).
  7. Người chơi thấy loài, cân nặng, giá ước tính; trạng thái về Idle.
- **Alternate flows:**
  - 3a. Người chơi muốn thu dây khi đang chờ → bấm nút "Thu dây" (phím R) → về Idle, mồi đã dùng mất. Bấm Space khi phao chưa nhúng là giật hụt (4a).
  - 3b. (Lưới an toàn — với cấu hình mặc định cá luôn cắn trước thời gian chờ tối đa, Q64) Không có cá cắn trong thời gian chờ tối đa (cấu hình) → server tự thu dây, về Idle, thông báo "Không có cá cắn", mồi đã dùng mất.
  - 6a. Cá thuộc độ hiếm "hiếm" hoặc "huyền thoại" → mọi người trong cùng phòng nhận thông báo (FR15, Q33).
- **Exception flows:**
  - 4a. Click quá sớm (phao chưa nhúng) hoặc quá muộn (hết cửa sổ giật) → "Cá đã chạy mất", về Idle, mồi đã dùng mất.
  - 5a. Độ căng vượt sức chịu của dây đang trang bị (BR5) → "Đứt dây!", cá thoát, về Idle; dây không mất (chỉ mất mồi).
  - 5b. Người chơi mất kết nối giữa trận kéo → trận kéo huỷ, cá thoát (BR10).
- **Postconditions:** hoặc giỏ có thêm đúng một con cá với loài/cân nặng do server quyết, hoặc không có gì thay đổi ngoài số mồi.

### UC4 — Mua và trang bị đồ câu

- **Actor:** Guest player
- **Preconditions:** người chơi ở sảnh, hoặc trong phòng với trạng thái Idle (Q30).
- **Trigger:** bấm nút "Cửa hàng".
- **Main flow:**
  1. Người chơi thấy cần, dây, mồi với giá, chỉ số và món đang sở hữu (SCR4).
  2. Người chơi bấm "Mua" một món.
  3. Server kiểm tra đủ xu, trừ xu và thêm món trong cùng một giao dịch (BR15).
  4. Người chơi thấy số xu mới và có thể bấm "Trang bị".
- **Alternate flows:**
  - 2a. Món là mồi → mua thêm 10 lần dùng, cộng vào số lần còn lại.
  - 2b. Món cần/dây đã sở hữu → nút "Mua" thay bằng "Trang bị" hoặc "Đang dùng".
- **Exception flows:**
  - 3a. Không đủ xu → "Không đủ xu", không trừ gì.
  - 3b. Bấm mua hai lần liên tiếp → chỉ một giao dịch được thực hiện (BR15).
- **Postconditions:** xu không bao giờ âm; mỗi giao dịch hoặc trọn vẹn hoặc không xảy ra.

### UC5 — Bán cá

- **Actor:** Guest player
- **Preconditions:** giỏ có ít nhất một con cá; người chơi đang mở cửa hàng.
- **Trigger:** bấm "Bán" ở một con hoặc "Bán hết".
- **Main flow:**
  1. Người chơi thấy danh sách cá trong giỏ với loài, cân nặng, giá bán (BR7).
  2. Người chơi bấm "Bán hết".
  3. Server xoá các con đó khỏi giỏ và cộng tổng giá vào xu trong cùng một giao dịch.
  4. Người chơi thấy giỏ trống và số xu mới.
- **Alternate flows:**
  - 2a. Bán một con → chỉ con đó rời giỏ.
- **Exception flows:**
  - 3a. Con cá đã được bán ở tab khác / yêu cầu lặp lại → không cộng xu lần hai.
- **Postconditions:** bản ghi câu cho bảng xếp hạng vẫn còn sau khi bán.

### UC6 — Xem bảng xếp hạng

- **Actor:** Guest player
- **Preconditions:** người chơi ở sảnh hoặc trong phòng.
- **Trigger:** bấm "Bảng xếp hạng".
- **Main flow:**
  1. Người chơi chọn tab "Tổng xu từng kiếm" hoặc một loài cá.
  2. Hệ thống hiện top 20 (BR14), dòng của người chơi được tô đậm nếu có trong top.
- **Alternate flows:**
  - 2a. Loài chưa ai câu được → "Chưa có ai câu được loài này".
- **Exception flows:**
  - 2b. Không tải được → thông báo lỗi và nút thử lại.
- **Postconditions:** không có gì thay đổi.

### UC7 — Mất kết nối và quay lại

- **Actor:** Guest player
- **Preconditions:** người chơi đang ở trong phòng.
- **Trigger:** mạng rớt hoặc đóng tab.
- **Main flow:**
  1. Server phát hiện mất kết nối, giữ chỗ ngồi 30 giây (BR10), huỷ trận kéo dở nếu có.
  2. Người chơi kết nối lại trong 30 giây với cùng token.
  3. Người chơi về đúng phòng, đúng chỗ ngồi, trạng thái Idle.
- **Alternate flows:**
  - 2a. Quá 30 giây → chỗ ngồi được giải phóng; lần kết nối sau vào sảnh.
- **Exception flows:**
  - 2b. Người chơi mở tab thứ hai cùng token → tab mới nhận phiên và tiếp quản chỗ ngồi, tab cũ bị ngắt với "Bạn đã mở game ở nơi khác" (BR17).
- **Postconditions:** xu, đồ, giỏ đã lưu không thay đổi do mất kết nối.

### UC8 — Vận hành hệ thống

- **Actor:** Operator
- **Preconditions:** máy có Docker và repo đã clone.
- **Trigger:** operator muốn chạy game hoặc đổi số kinh tế.
- **Main flow:**
  1. Operator sửa `config/game.json` (tuỳ chọn).
  2. Operator chạy `docker compose up`.
  3. Server đọc và kiểm tra cấu hình, chạy migration DB, mở cổng; client được phục vụ.
  4. Người chơi trên máy đó hoặc máy khác trong LAN mở trang và chơi.
- **Alternate flows:**
  - 1a. Không sửa cấu hình → dùng giá trị mặc định trong repo (BR2–BR8).
- **Exception flows:**
  - 3a. Cấu hình hỏng → server dừng với lỗi nêu khoá sai (AC-FR24.2).
  - 3b. Cổng bị chiếm → báo lỗi rõ ràng (AC-FR26.3).
- **Postconditions:** hệ thống chạy với cấu hình đã kiểm tra.

## Functional requirements [L S F]

| ID | Requirement | Priority | Source | Use case |
|----|-------------|----------|--------|----------|
| FR1 | The system shall create a guest player from a name that satisfies BR1 and return a secret token for that player. | Must | Q6, Q9, Q10 | UC1 |
| FR2 | The system shall reject a name that breaks BR1 with a message naming the broken rule, creating nothing. | Must | Q10 | UC1 |
| FR3 | The system shall resume a returning guest player from the token stored in the browser, skipping the name screen. | Must | Q9 | UC1 |
| FR4 | The system shall show in the lobby a live list of rooms with their occupancy (e.g. "Phòng #1 — 5/8"). | Must | Q17 | UC2 |
| FR5 | The system shall place a player who presses "Câu ngay" in the non-full room with the most players, creating a new room when none has a free seat. | Must | Q17, BR9 | UC2 |
| FR6 | The system shall never seat more than 8 players in one room. | Must | Q7, BR9 | UC2 |
| FR7 | The system shall let a player charge cast power by holding the Space key and cast on release, with distance set by power and the equipped rod. | Must | Q11, Q13, Q32, Q71 | UC3 |
| FR8 | The system shall decide on the server whether and when a fish bites, its species and its weight, and show the bite as a float dip. | Must | Q11, Q21, Q25 | UC3 |
| FR9 | The system shall hook the fish only when the player strikes (presses Space) inside the strike window after the float dips. | Must | Q11, Q71 | UC3 |
| FR10 | The system shall run the reel fight on the server: holding reels in, releasing gives line, the line breaks when tension exceeds the equipped line's strength (BR5), and a fish still hooked 60 seconds after the strike gets away (bait used). | Must | Q11, Q21, Q24, Q65 | UC3 |
| FR11 | The system shall accept from the client only player inputs (for example: join/leave room, cast power, strike, reel hold/release, reel in, chat, shop actions, activity signal) and compute all outcomes and coin changes on the server. | Must | Q21 | UC3, UC4, UC5 |
| FR12 | The system shall store a landed fish in the player's basket and block casting while the basket is at capacity (default 20, BR3), telling the player to sell. | Must | Q18, Q24, Q29 | UC3 |
| FR13 | The system shall show every player in a room the avatar, line and float of every other player in that room in real time (a cast visible to others within 200 ms p95 on LAN). | Must | Q2, Q14, Q50 | UC3 |
| FR14 | The system shall relay text chat messages to everyone in the same room under BR12. | Must | Q14, Q22 | UC3 |
| FR15 | The system shall announce to everyone in the same room, and to no other room, when a player lands a fish of rarity "hiếm" or "huyền thoại". | Must | Q14, Q25, Q33, Q35 | UC3 |
| FR16 | The system shall let a player buy a rod, line or bait pack at the BR4/BR5/BR6 price when they have enough coins. | Must | Q5, Q13, Q24 | UC4 |
| FR17 | The system shall let a player equip any rod and line they own and pick which bait they fish with. | Must | Q13 | UC4 |
| FR18 | The system shall consume one use of the selected bait on every cast, except the basic bait which is unlimited. | Must | Q13, Q24 | UC3 |
| FR19 | The system shall let a player sell one fish or all fish in the basket for the BR7 price. | Must | Q18, Q24 | UC5 |
| FR20 | The system shall open the shop from the lobby and from the room only while the player's fishing state is Idle, keeping their seat. | Must | Q30 | UC4, UC5 |
| FR21 | The system shall show two top-20 leaderboards: lifetime coins earned from selling fish (BR14), and heaviest fish per species. | Must | Q15, Q34, Q35 | UC6 |
| FR22 | The system shall hold a disconnected player's seat for 30 seconds and restore them to it on reconnect with the same token. | Must | Q20 | UC7 |
| FR23 | The system shall warn a player with no input (BR11) for 4 minutes and return them to the lobby at 5 minutes. | Must | Q27, Q35, Q48 | UC2 |
| FR24 | The system shall read starting coins, basket capacity, gear prices and stats, bait packs and weights, species table, zone limits and factors (FR45), bait wait factors (FR40), tension warning threshold (FR44), profanity list and timing values from a configuration file at server start. | Must | Q24, Q25, Q67 | UC8 |
| FR25 | The system shall end the older session when the same token opens a second session, showing "Bạn đã mở game ở nơi khác" in the older tab, and give the new session the older session's seat. | Must | Q31, Q38 | UC7 |
| FR26 | The system shall start database, server and client with one `docker compose up` and be reachable from other machines on the same LAN. | Must | Q23 | UC8 |
| FR27 | The system shall let the name screen, lobby, shop, fish log and settings be operated with Tab/Enter (name screen, lobby, shop, leaderboard, fish log, settings), and shall run every fishing action on the keyboard only (Space to charge, cast, strike and reel; R to reel in; 1/2/3 to choose bait while Idle; Enter to chat; C, B, N to open shop, leaderboard and fish log; Esc to open settings or close the open overlay; F for browser fullscreen); overlays other than the shop open in any fishing state and never take the fishing keys: Space and R keep acting on fishing unless keyboard focus is on a control inside the overlay (BR20); the mouse is used only for menus and for clicking a player (FR47) and never casts, strikes or reels. | Must | Q32, Q71, Q75 | UC1, UC3, UC4 |
| FR28 | The system shall provide a mute/unmute sound toggle that persists in the browser. | Must | Q32 | UC2, UC3 |
| FR31 | The system shall weight species selection by the bait locked in at cast so that the share of "hiếm" and "huyền thoại" fish is strictly ordered basic < normal < premium, with weights from the configuration file. | Must | Q13, Q24, Q45 | UC3 |
| FR32 | The system shall reel a hooked fish in faster with a higher-tier rod, with reel speed per tier from the configuration file. | Must | Q13, Q24 | UC3 |
| FR33 | The system shall let a player leave the room at any time, cancelling any cast or fight in progress without refunding the bait already used, freeing the seat at once and updating the lobby; a fish already being saved is still saved. | Must | Q43 | UC2 |
| FR35 | The system shall show the room from behind the players, give each of the 8 seats its own fixed lane, and keep every player's avatar, rod, line and float inside that seat's lane so that no two players ever overlap. | Must | Q42 | UC3 |
| FR34 | The system shall let a player reel in while waiting for a bite ("Thu dây" button or R key) and shall reel in automatically when no fish bites within the configured maximum wait; in both cases the bait used is not refunded. | Must | Q46 | UC3 |
| FR36 | The system shall give a player who has never landed a fish an easy, sure first catch: the fish bites after 3 seconds, is a common species of at most 1 kg, the strike window is 1.5 seconds, the cast reaches at most 40 % of the rod's range, reeling is twice as fast, the fish makes exactly one run so the player learns to give line, the line cannot break, and no paid bait is used. These rules hold until a first fish is saved to the basket; a first fish that fails to save (BR18) leaves the player a newcomer. | Must | Q53, Q60 | UC3 |
| FR37 | The system shall show each player a fish log of all species, with species they have never landed shown only as a silhouette, and for landed species the name, rarity, their heaviest weight and how many they have landed. | Must | Q54 | UC6 |
| FR38 | The system shall let players in the same room, other than the catcher, react to a rare or legendary catch with one of three reactions ("Vỗ tay", "Wow", "Ghen tị") within 10 seconds of the announcement, at most one reaction per player per catch, shown above the catcher's avatar for 2 seconds; reactions come only from real players. | Must | Q54, Q61 | UC3 |
| FR39 | The system shall, after a sale, show the cheapest rod or line tier above the highest tier the player owns of that kind (line first when prices are equal, Q69) with the coins still needed, or "Đủ xu mua {món}" when the player can already afford it, and no hint when both kinds are at the top tier. | Must | Q54 | UC5 |
| FR40 | The system shall shorten the bite wait with better bait, ordered basic > normal > premium in expected wait, with factors from the configuration file. | Must | Q54 | UC3 |
| FR41 | The system shall provide a motion setting from 0 to 100 % that scales shake, pulsing, water motion and decorative creature motion, defaulting (Q69) to 0 % when the operating system asks for reduced motion and to 100 % otherwise, persisted in the browser; at 0 % every cue of FR44 keeps a still form. | Must | Q55, Q62 | UC3 |
| FR42 | The system shall provide a toggle-reel setting, persisted in the browser, in which one press starts reeling and the next press stops, instead of holding; reeling stops when the fight ends. | Must | Q55 | UC3 |
| FR43 | The system shall provide a wide-strike-window setting, persisted in the browser, that lengthens that player's strike window from the normal 0.9 seconds to 1.5 seconds. | Must | Q55, Q60 | UC3 |
| FR44 | The system shall signal each key fishing moment of the player's own line (float landing, bite, hook set, tension above the warning threshold (default 85 % of line strength, Q69), line break, fish landed, rare or legendary fish landed) with at least one visual cue and one sound cue, never by colour alone, so every moment stays readable with sound muted and motion at 0 %; another player's bite makes no sound and only a faint ripple for others; an optional "!" mark over the float on a bite can be turned on in Settings, off by default and persisted in the browser. | Must | Q58, Q62, Q66 | UC3 |
| FR45 | The system shall divide the water into near, middle and far zones by cast distance (defaults: under 10 m, 10–20 m, 20 m and beyond; rod ranges 20 / 26 / 32 m, so the tier-1 rod at full power just reaches the far edge), with the far zone giving a higher share of rare and legendary fish and heavier fish than the middle, and the middle than the near, with factors from the configuration file; the zone is decided on the server from cast power and the equipped rod; heavier far-zone fish pull harder and so fight longer, with no separate break factor. | Must | Q59, Q67 | UC3 |
| FR46 | The system shall show the room as one full-window screen with no page scrolling, scaled to fit the window at 16:9 (letterboxed), with the player's coins, basket and bait and a row of HUD buttons along the top edge (shop, leaderboard, fish log, settings, leave room) that open overlays over the scene while the scene keeps running, plus a "Toàn màn hình" button (key F) that switches the browser to fullscreen and back. | Must | Q70, Q77 | UC3, UC4 |
| FR47 | The system shall show a card when the player clicks another player (or themself) in the room, with the name, heaviest fish (species and weight), equipped rod and line tiers, total fish landed, species unlocked out of 8 and lifetime coins earned, plus the three reactions of FR38 when that player is not the viewer, is still seated in the room, and landed a rare or legendary fish in the last 10 seconds; species unlocked is shown out of the number of species in the configuration. | Must | Q72, Q79 | UC3 |
| FR48 | The system shall animate decorative pond life in the room (a fish school, rising fish, a turtle, tadpoles, ducks, water striders, lily pads with flowers, dragonflies including one that perches on the player's own rod tip while waiting, a kingfisher dive, an egret on the far bank, butterflies, frogs that jump off their lily pad when a float lands near, and cicada and frog sounds); this life runs on the client only and never changes any fishing outcome. | Must | Q73 | UC3 |
| FR49 | The system shall give each player a look (hat, top, chair type and colour, and a side prop such as an iced-tea jug, bait bucket, landing net, radio or thermos) assigned when the player is created and kept across rooms and sessions; when two players in a room share a look, the one who joined later is drawn with a different top and chair colour, so no two occupied seats look the same; and shall play short idle animations (scratching the head, drinking, glancing at a neighbour) only while that player is Idle or Waiting, never at motion 0 % and at a rate scaled by the motion setting. | Must | Q74, Q76, Q80 | UC3 |
| FR29 | The system shall support touch screens and mobile browsers. | Won't | Q3, Q26 | UC3 |
| FR30 | The system shall sell coins or items for real money. | Won't | Q5, Q26 | UC4 |

## Acceptance criteria [L S F]

| ID | FR | Type | Given | When | Then |
|----|----|------|-------|------|------|
| AC-FR1.1 | FR1 | positive | trình duyệt không có token, chưa có người chơi tên "Tuan_99" | gửi tên "Tuan_99" | tạo người chơi với 100 xu, cần/dây cấp 1, mồi cơ bản; trả token; vào sảnh |
| AC-FR1.2 | FR1 | negative | đã có người chơi "Tuan_99" | người khác gửi tên "tuan_99" | báo "Tên đã có người dùng"; số người chơi trong DB không đổi |
| AC-FR1.3 | FR1 | edge | hai trình duyệt gửi cùng tên "CaLoc" trong cùng một lúc | cả hai yêu cầu tới server | đúng một người chơi được tạo; yêu cầu kia nhận "Tên đã có người dùng" |
| AC-FR2.1 | FR2 | negative | màn nhập tên | gửi "ab" (2 ký tự) | báo "Tên cần 3–16 ký tự"; không tạo gì |
| AC-FR2.2 | FR2 | negative | màn nhập tên | gửi một tên chứa từ trong danh sách từ tục | báo "Tên không phù hợp"; không tạo gì |
| AC-FR2.4 | FR2 | negative | màn nhập tên | gửi 17 ký tự "abcdefghijklmnopq" | báo "Tên cần 3–16 ký tự" |
| AC-FR2.5 | FR2 | edge | màn nhập tên | gửi "Cá1" (3 ký tự, có dấu) | tên được chấp nhận |
| AC-FR2.6 | FR2 | negative | màn nhập tên | gửi "tuan 99!" (dấu cách, !) | báo "Tên chỉ gồm chữ, số và _" |
| AC-FR2.3 | FR2 | edge | màn nhập tên | gửi tên đúng 16 ký tự "abcdefghijklmnop" | tên được chấp nhận |
| AC-FR3.1 | FR3 | positive | người chơi "Tuan_99" có 340 xu, 3 cá trong giỏ, token trong localStorage | mở lại trang | vào thẳng sảnh, thấy 340 xu và 3 cá |
| AC-FR3.2 | FR3 | negative | localStorage có token không khớp người chơi nào | mở trang | token bị xoá, hiện màn nhập tên |
| AC-FR3.3 | FR3 | edge | người chơi "Tuan_99" tồn tại; localStorage đã bị xoá | mở trang rồi gửi tên "Tuan_99" | hiện màn nhập tên; tên bị báo "Tên đã có người dùng" |
| AC-FR4.1 | FR4 | positive | có Phòng #1 với 5 người và Phòng #2 với 8 người | mở sảnh | danh sách hiện "Phòng #1 — 5/8" và "Phòng #2 — 8/8 (đầy)" |
| AC-FR4.2 | FR4 | edge | đang xem sảnh, Phòng #1 có 5 người | một người vào Phòng #1 | danh sách cập nhật "6/8" trong ≤ 2 giây mà không tải lại trang |
| AC-FR4.3 | FR4 | negative | trình duyệt không có token hợp lệ | mở kết nối socket để lấy danh sách phòng, vào phòng, chat hoặc mua | kết nối bị từ chối, không có dữ liệu nào; client về màn nhập tên |
| AC-FR5.1 | FR5 | positive | Phòng #1 có 3 người, Phòng #2 có 6 người | bấm "Câu ngay" | vào Phòng #2 |
| AC-FR5.2 | FR5 | negative | mọi phòng đều 8/8 | bấm "Câu ngay" | phòng mới được tạo và người chơi vào phòng đó |
| AC-FR6.1 | FR6 | negative | Phòng #1 có 8 người | người thứ 9 chọn Phòng #1 trong danh sách | báo "Phòng đã đầy", người chơi ở lại sảnh |
| AC-FR6.2 | FR6 | edge | Phòng #1 có 7 người | hai người cùng chọn Phòng #1 trong cùng một lúc | đúng một người vào; người kia nhận "Phòng đã đầy" |
| AC-FR7.1 | FR7 | positive | cần cấp 1, trạng thái Idle | giữ Space tới lực 100% rồi nhả | phao rơi ở khoảng cách tối đa của cần cấp 1; mọi người trong phòng thấy phao ở cùng vị trí |
| AC-FR7.2 | FR7 | positive | cần cấp 3, trạng thái Idle | giữ Space tới lực 100% rồi nhả | phao rơi xa hơn khoảng cách tối đa của cần cấp 1 |
| AC-FR7.3 | FR7 | negative | trạng thái đang Fighting | giữ Space rồi nhả | không có lần quăng mới; Space được hiểu là cuốn dây |
| AC-FR8.1 | FR8 | positive | phao đã nằm trên mặt nước | server quyết định cá cắn | phao nhúng trên màn hình của người câu và của người khác trong phòng |
| AC-FR8.2 | FR8 | negative | client bị sửa để gửi "loài = Cá lăng, 15 kg" | client gửi thông điệp đó | server bỏ qua; loài và cân nặng chỉ đến từ server |
| AC-FR9.1 | FR9 | positive | phao vừa nhúng | bấm Space trong cửa sổ giật | cá dính câu, trạng thái chuyển Fighting |
| AC-FR9.2 | FR9 | negative | phao chưa nhúng | bấm Space | "Cá đã chạy mất", về Idle, mồi lần đó đã dùng mất |
| AC-FR9.3 | FR9 | negative | phao nhúng, cửa sổ giật đã hết | bấm Space | "Cá đã chạy mất", về Idle |
| AC-FR10.1 | FR10 | positive | đang kéo cá chép 2 kg bằng dây cấp 1 (3 kg), nhả dây khi độ căng gần ngưỡng | tiếp tục cuốn tới khoảng cách 0 | cá lên bờ, vào giỏ |
| AC-FR10.2 | FR10 | negative | đang kéo cá trắm cỏ 8 kg bằng dây cấp 1 (3 kg) | giữ cuốn liên tục | độ căng vượt 3 kg → "Đứt dây!", cá thoát, giỏ không đổi, dây vẫn còn |
| AC-FR10.3 | FR10 | edge | đang kéo, độ căng hiện trên vòng đo | server gửi giá trị độ căng | vòng đo độ căng trên đầu nhân vật khớp giá trị server trong vòng một khung cập nhật |
| AC-FR11.1 | FR11 | negative | client gửi "cộng 1000 xu" hoặc "thêm cá vào giỏ" | server nhận thông điệp | server từ chối, xu và giỏ không đổi, ghi log cảnh báo |
| AC-FR11.2 | FR11 | negative | client gửi lực quăng 250% | server nhận | lực bị kẹp về 100% |
| AC-FR11.3 | FR11 | negative | client gửi thao tác "giật" 50 lần trong một giây | server nhận | chỉ thao tác đầu tiên hợp lệ được xử lý; phần còn lại bị bỏ |
| AC-FR12.1 | FR12 | positive | giỏ có 5 cá | kéo lên một cá rô phi 0.8 kg | giỏ có 6 cá, con mới là rô phi 0.8 kg |
| AC-FR12.2 | FR12 | negative | giỏ có 20 cá | giữ Space để quăng | không quăng; hiện "Giỏ đầy — vào cửa hàng bán cá" |
| AC-FR12.4 | FR12 | edge | DB tạm lỗi, A vừa kéo cá chép 2 kg lên bờ | DB hoạt động lại sau 10 giây | A thấy "Đang lưu cá…" rồi cá vào giỏ; trong lúc chờ không quăng được |
| AC-FR12.5 | FR12 | negative | DB lỗi liên tục | A kéo cá lên bờ và 30 giây trôi qua | A thấy "Lỗi máy chủ, cá chưa được lưu"; giỏ và bản ghi câu không có con cá đó; A về Idle |
| AC-FR16.4 | FR16 | negative | DB không sẵn sàng, A có 700 xu | A mua cần cấp 2 | báo "Lỗi máy chủ, thử lại sau"; xu và đồ không đổi |
| AC-FR1.4 | FR1 | negative | DB không sẵn sàng | Visitor gửi tên hợp lệ | báo "Lỗi máy chủ, thử lại sau"; không có token nào được trả |
| AC-FR12.3 | FR12 | edge | giỏ có 19 cá, người chơi đang kéo cá | cá lên bờ | giỏ có 20 cá; lần quăng sau bị khoá |
| AC-FR13.1 | FR13 | positive | A và B cùng Phòng #1 | A quăng | B thấy nhân vật A vung cần và phao A rơi xuống |
| AC-FR13.2 | FR13 | negative | A ở Phòng #1, C ở Phòng #2 | A quăng | C không nhận gì về A |
| AC-FR14.1 | FR14 | positive | A và B cùng Phòng #1 | A gửi "chào cả nhà" | B thấy "A: chào cả nhà" |
| AC-FR14.2 | FR14 | negative | A vừa gửi tin cách đây 0.4 giây | A gửi tin tiếp | tin bị chặn, A thấy "Gửi chậm lại" |
| AC-FR14.3 | FR14 | negative | khung chat | A gửi tin 201 ký tự | tin bị từ chối với "Tối đa 200 ký tự" |
| AC-FR14.4 | FR14 | edge | A gửi tin có từ tục | tin tới người khác | từ tục hiện thành *** |
| AC-FR14.5 | FR14 | edge | phòng đã có chat trước | D vừa vào phòng | D không thấy tin cũ, chỉ thấy tin từ lúc vào |
| AC-FR15.1 | FR15 | positive | A ở Phòng #1 với 4 người khác | A kéo lên cá lăng 9.2 kg | cả 5 người thấy thông báo "A vừa câu được Cá lăng 9.2 kg!" |
| AC-FR15.2 | FR15 | negative | A ở Phòng #1 | A kéo lên rô phi | không có thông báo |
| AC-FR15.3 | FR15 | negative | A ở Phòng #1, C ở Phòng #2 | A kéo lên cá lăng | C không nhận thông báo |
| AC-FR16.1 | FR16 | positive | người chơi có 700 xu, chưa có cần cấp 2 | mua cần cấp 2 (600) | còn 100 xu, sở hữu cần cấp 2 |
| AC-FR16.2 | FR16 | negative | người chơi có 500 xu | mua cần cấp 2 (600) | "Không đủ xu", xu vẫn 500, không có cần mới |
| AC-FR16.3 | FR16 | edge | người chơi có 600 xu | bấm "Mua" cần cấp 2 hai lần thật nhanh | chỉ một lần mua; còn 0 xu; xu không âm |
| AC-FR17.1 | FR17 | positive | sở hữu dây cấp 1 và cấp 2, đang dùng cấp 1 | trang bị dây cấp 2 | lần kéo sau dùng ngưỡng 6 kg |
| AC-FR17.2 | FR17 | negative | không sở hữu cần cấp 3 | gửi yêu cầu trang bị cần cấp 3 | server từ chối, trang bị không đổi |
| AC-FR17.3 | FR17 | negative | A đang Fighting với dây cấp 1, sở hữu dây cấp 3 | client gửi thẳng thông điệp trang bị dây cấp 3 qua socket | server từ chối (BR16); trận kéo vẫn dùng dây cấp 1 |
| AC-FR20.3 | FR20 | negative | A đang Waiting, có 700 xu | client gửi thẳng thông điệp mua cần cấp 2 qua socket | server từ chối; xu vẫn 700 |
| AC-FR18.1 | FR18 | positive | chọn mồi thường còn 10 lần | quăng | còn 9 lần |
| AC-FR18.2 | FR18 | negative | chọn mồi xịn còn 0 lần | quăng | không quăng; nhắc "Hết mồi — mua thêm hoặc đổi mồi cơ bản" |
| AC-FR18.3 | FR18 | edge | chọn mồi cơ bản | quăng 50 lần | mồi cơ bản không giảm |
| AC-FR19.1 | FR19 | positive | giỏ có chép 2.0 kg (20/kg) và rô phi 0.5 kg (10/kg), 100 xu | bấm "Bán hết" | giỏ trống, xu = 100 + 40 + 5 = 145 |
| AC-FR19.2 | FR19 | negative | con cá X đã được bán | gửi lại yêu cầu bán X | không cộng xu lần hai |
| AC-FR19.4 | FR19 | negative | con cá X nằm trong giỏ của B | A gửi yêu cầu bán X | server từ chối; giỏ của B và xu của A không đổi |
| AC-FR19.3 | FR19 | positive | giỏ có 3 cá | bán một con | giỏ còn 2 cá, xu tăng đúng giá con đó |
| AC-FR20.1 | FR20 | positive | trong phòng, trạng thái Idle | bấm "Cửa hàng" | cửa hàng mở, người chơi vẫn giữ chỗ ngồi |
| AC-FR20.2 | FR20 | negative | trong phòng, trạng thái Waiting hoặc Fighting | bấm "Cửa hàng" | nút bị khoá, cửa hàng không mở |
| AC-FR21.1 | FR21 | positive | đã có 25 người câu được cá lóc | mở tab "Cá lóc" | thấy 20 dòng xếp theo cân nặng giảm dần |
| AC-FR21.2 | FR21 | edge | A đã bán con cá lóc 3.9 kg kỷ lục | mở tab "Cá lóc" | con 3.9 kg của A vẫn đứng đầu |
| AC-FR21.4 | FR21 | positive | A có tổng xu từng kiếm 900, đứng hạng 3; A có 900 xu | A mua cần cấp 2 (600) | A vẫn hạng 3 với 900 trên bảng tổng xu |
| AC-FR21.5 | FR21 | edge | A có tổng xu từng kiếm 900 | A bán cá được 150 xu rồi mở bảng xếp hạng | bảng hiện 1050 cho A |
| AC-FR21.6 | FR21 | edge | A câu được cá lóc 4.0 kg, nặng hơn kỷ lục 3.9 kg | A mở tab "Cá lóc" ngay sau khi cá lên bờ (chưa bán) | A đứng đầu với 4.0 kg |
| AC-FR21.7 | FR21 | negative | trình duyệt không có token hợp lệ | gọi `GET /api/leaderboard` | bị từ chối (401), không trả dữ liệu |
| AC-FR21.3 | FR21 | edge | chưa ai câu được cá lăng | mở tab "Cá lăng" | "Chưa có ai câu được loài này" |
| AC-FR22.1 | FR22 | positive | A ngồi chỗ số 3 Phòng #1 | A mất mạng 10 giây rồi kết nối lại | A về chỗ số 3 Phòng #1, trạng thái Idle |
| AC-FR22.2 | FR22 | negative | A ngồi chỗ số 3, mất mạng | 31 giây trôi qua | chỗ số 3 trống; người khác vào được; A kết nối lại vào sảnh |
| AC-FR22.3 | FR22 | edge | A đang kéo cá thì mất mạng | A kết nối lại sau 5 giây | trận kéo đã bị huỷ, giỏ không đổi, A ở trạng thái Idle |
| AC-FR23.1 | FR23 | positive | A ngồi trong phòng, trạng thái Idle | 4 phút trôi qua không có input | A thấy cảnh báo "Bạn sẽ được đưa ra sảnh sau 1 phút" |
| AC-FR23.2 | FR23 | negative | A thấy cảnh báo AFK | A di chuột hoặc bấm phím | cảnh báo đóng, đồng hồ AFK đặt lại |
| AC-FR23.3 | FR23 | edge | A đã thấy cảnh báo AFK | thêm 1 phút trôi qua không có input (tổng 5 phút) | A về sảnh, chỗ ngồi được giải phóng |
| AC-FR24.1 | FR24 | positive | file cấu hình đặt xu khởi đầu = 250 | khởi động lại server, tạo người chơi mới | người chơi có 250 xu |
| AC-FR24.2 | FR24 | negative | file cấu hình thiếu bảng loài cá hoặc có giá âm | khởi động server | server dừng với lỗi nêu đúng khoá sai; không chạy với cấu hình hỏng |
| AC-FR25.1 | FR25 | positive | A đang chơi ở tab 1 | mở game ở tab 2 cùng trình duyệt | tab 2 vào game; tab 1 hiện "Bạn đã mở game ở nơi khác" và ngừng nhận dữ liệu |
| AC-FR25.3 | FR25 | edge | A ngồi ghế số 3 Phòng #1 ở tab 1, đang Fighting | A mở game ở tab 2 | tab 2 vào ghế số 3 Phòng #1, trạng thái Idle; trận kéo bị huỷ; giỏ không đổi |
| AC-FR25.2 | FR25 | negative | tab 1 đã bị ngắt | tab 1 gửi yêu cầu bán cá | server từ chối, không có gì thay đổi |
| AC-FR26.1 | FR26 | positive | máy có Docker, repo sạch | chạy `docker compose up` | DB, server, client chạy; mở `http://localhost:<port>` chơi được |
| AC-FR26.2 | FR26 | positive | hệ thống chạy trên máy A | máy B cùng LAN mở `http://<IP máy A>:<port>` | máy B vào game và vào cùng phòng với người trên máy A |
| AC-FR26.3 | FR26 | negative | cổng client đã bị chương trình khác chiếm | chạy `docker compose up` | lỗi nêu rõ cổng bị chiếm |
| AC-FR27.1 | FR27 | positive | màn nhập tên | chỉ dùng bàn phím: gõ tên, Enter; Tab tới "Câu ngay", Enter | vào phòng không cần chuột |
| AC-FR27.2 | FR27 | positive | trong phòng, Idle | giữ Space rồi nhả, Space khi phao nhúng, giữ Space để cuốn | câu được cá chỉ bằng phím Space |
| AC-FR27.3 | FR27 | negative | đang gõ chat | nhấn Space | Space chỉ gõ dấu cách vào ô chat, không quăng câu |
| AC-FR28.1 | FR28 | positive | âm thanh đang bật | bấm nút tắt tiếng rồi tải lại trang | không có âm thanh; nút vẫn ở trạng thái tắt |
| AC-FR31.1 | FR31 | positive | mô phỏng chọn cá với seed cố định, 10 000 lần cắn | so mồi xịn với mồi cơ bản | tỉ lệ hiếm + huyền thoại của mồi xịn cao hơn mồi cơ bản, đúng theo trọng số cấu hình (sai số ≤ 2 điểm %) |
| AC-FR31.2 | FR31 | negative | client gửi "mồi = xịn" khi BaitStock mồi xịn = 0 | quăng | server từ chối lần quăng; không dùng trọng số mồi xịn |
| AC-FR32.1 | FR32 | positive | cùng một con cá, cùng khoảng cách, giữ cuốn liên tục không vượt ngưỡng (mô phỏng seed cố định) | so cần cấp 3 với cần cấp 1 | cần cấp 3 kéo về tới 0 trong thời gian ngắn hơn theo hệ số cấu hình |
| AC-FR32.2 | FR32 | negative | không sở hữu cần cấp 3 | client gửi thông điệp cuốn kèm "cần = 3" | server dùng cần đang trang bị, bỏ qua giá trị client |
| AC-FR28.3 | FR28 | negative | localStorage bị chặn (chế độ riêng tư nghiêm ngặt) | bấm tắt tiếng | âm thanh tắt trong phiên hiện tại; không lỗi; tải lại thì về mặc định bật |
| AC-FR28.2 | FR28 | edge | đã tắt tiếng | cá hiếm được thông báo | thông báo hiện chữ, không phát âm |
| AC-FR3.4 | FR3 | negative | localStorage có token hợp lệ của "Tuan_99"; DB không sẵn sàng | mở trang | hiện "Lỗi máy chủ, thử lại sau" và nút thử lại; token vẫn còn trong localStorage; khi DB hoạt động lại và bấm thử lại thì vào sảnh với dữ liệu cũ |
| AC-FR1.5 | FR1 | negative | trình duyệt đã có token hợp lệ của "Tuan_99" | client gửi thẳng yêu cầu tạo người chơi "Tuan_2" kèm token đó | server từ chối "Bạn đã có tên trên trình duyệt này"; không tạo người chơi nào (Q41) |
| AC-FR12.6 | FR12 | edge | A vừa kéo cá chép 2 kg lên bờ, DB lỗi, A thấy "Đang lưu cá…" | A mất mạng (hoặc mở tab mới, hoặc bấm "Rời phòng"); DB hoạt động lại sau 10 giây | cá vẫn được lưu vào giỏ; lần sau A thấy cá trong giỏ (Q29, Q37) |
| AC-FR14.6 | FR14 | negative | A gửi "lon bia du lịch với các bạn" | tin tới người khác | tin hiện nguyên văn, không có `***` (Q40) |
| AC-FR17.4 | FR17 | negative | A đang Waiting với mồi cơ bản, có 10 lần mồi xịn | client gửi thẳng thông điệp chọn mồi xịn | server từ chối; lần cá cắn này dùng trọng số mồi cơ bản; mồi xịn vẫn 10 lần (Q44) |
| AC-FR27.4 | FR27 | positive | trong sảnh, có 700 xu và 2 cá trong giỏ | chỉ dùng bàn phím: Tab tới "Cửa hàng", Enter; mua dây cấp 2, trang bị, sang tab Bán, bán 1 con | cả ba thao tác xong không cần chuột |
| AC-FR27.5 | FR27 | positive | trong sảnh | chỉ dùng bàn phím: mở "Xếp hạng", chuyển qua tab "Cá lóc" | thấy bảng cá lóc không cần chuột |
| AC-FR31.3 | FR31 | positive | mô phỏng chọn cá với seed cố định, 10 000 lần cắn mỗi loại mồi | so mồi thường với mồi cơ bản, và mồi xịn với mồi thường | tỉ lệ hiếm + huyền thoại: cơ bản < thường < xịn, mỗi cặp đúng theo trọng số cấu hình (sai số ≤ 2 điểm %) (Q45) |
| AC-FR33.1 | FR33 | positive | A ngồi ghế số 3 Phòng #1 (5/8), Idle | bấm "Rời phòng" | A về sảnh; ghế số 3 trống; sảnh hiện "Phòng #1 — 4/8" |
| AC-FR33.2 | FR33 | edge | A đang Fighting, mồi thường còn 9 lần | bấm "Rời phòng" | trận kéo bị huỷ, không ghi cá, mồi vẫn 9 lần (lần đã dùng không hoàn); A về sảnh; ghế trống ngay (Q43) |
| AC-FR33.3 | FR33 | edge | A là người cuối cùng trong Phòng #2 | bấm "Rời phòng" | Phòng #2 biến mất khỏi danh sách sảnh |
| AC-FR34.1 | FR34 | edge | trạng thái Waiting, phao chưa nhúng | bấm "Thu dây" (phím R) | về Idle, không tính là giật hụt, mồi lần đó đã dùng mất |
| AC-FR34.2 | FR34 | edge | cấu hình thử nghiệm có thời gian chờ cá cắn dài hơn thời gian chờ tối đa; trạng thái Waiting | hết thời gian chờ tối đa | server tự thu dây, hiện "Không có cá cắn", về Idle, mồi lần đó đã dùng mất |
| AC-FR33.4 | FR33 | negative | A đang ở sảnh, B ngồi ghế số 2 Phòng #1 | client của A gửi thẳng thông điệp rời phòng | không có gì thay đổi; B vẫn ở ghế số 2; sảnh vẫn hiện số người cũ |
| AC-FR34.3 | FR34 | negative | A đang Fighting | bấm "Thu dây" (phím R) | không có tác dụng; trận kéo tiếp tục; độ căng do giữ/nhả Space quyết định |
| AC-FR35.1 | FR35 | positive | 8 người trong Phòng #1 | cả 8 cùng quăng 100 % lực rồi cùng kéo cá | ở mọi khung hình, không có hai nhân vật, cần, dây hay phao nào chạm nhau; phao của mỗi người nằm trong làn của ghế đó |
| AC-FR35.2 | FR35 | negative | A ngồi ghế số 3, cá của A vùng vẫy sang ngang khi kéo | B ở ghế số 4 nhìn | phao và dây của A không bao giờ sang làn ghế số 4 |
| AC-FR35.3 | FR35 | edge | A ngồi ghế số 3, mất mạng rồi kết nối lại (hoặc mở tab mới) | A vào lại phòng | A vẫn ở làn số 3; các người khác không đổi làn |
| AC-FR2.7 | FR2 | negative | "xyz" có trong danh sách từ tục | gửi tên "abcxyz1" (dính liền) hoặc "ab_xyz" | báo "Tên không phù hợp"; không tạo gì (Q47) |
| AC-FR2.8 | FR2 | edge | "xyz" có trong danh sách từ tục | gửi chat "abcxyz là gì" | tin hiện nguyên văn vì chat chỉ khớp nguyên từ (Q40) |
| AC-FR23.4 | FR23 | edge | A trong phòng, Idle, đã 3 phút 50 giây không thao tác câu | A chỉ di chuột trong tab (hoặc mở cửa hàng, hoặc chat) | đồng hồ AFK đặt lại; không có cảnh báo ở phút 4 (Q48) |
| AC-FR11.4 | FR11 | negative | A ở trong phòng | client gửi 30 thông điệp game hợp lệ trong 1 giây | 20 thông điệp đầu được xử lý; 10 thông điệp sau bị bỏ với lỗi RATE_LIMITED; kết nối vẫn giữ (Q49) |
| AC-FR13.3 | FR13 | positive | A và B cùng Phòng #1 trên LAN | A quăng 100 lần trong buổi đo | B thấy phao A xuất hiện trong < 200 ms ở p95 (đo từ lúc A nhả Space tới lúc snapshot có phao A tới B) (Q50) |
| AC-FR16.5 | FR16 | negative | A đã sở hữu cần cấp 2, có 700 xu | client gửi thẳng thông điệp mua cần cấp 2 | server từ chối "Đã sở hữu"; xu vẫn 700 |
| AC-FR21.8 | FR21 | positive | A đứng hạng 5 bảng tổng xu | A mở bảng xếp hạng | dòng của A được làm nổi bật |
| AC-FR33.5 | FR33 | edge | A vừa kéo cá lên, DB lỗi, A thấy "Đang lưu cá…" | A bấm "Rời phòng", rồi "Câu ngay", rồi giữ Space để quăng | A rời được và vào được phòng mới; quăng bị từ chối với "Đang lưu cá…" tới khi lưu xong hoặc hết 30 giây; giỏ không bao giờ vượt sức chứa (Q51) |
| AC-FR36.1 | FR36 | positive | người chơi mới "Lan_01" chưa từng kéo được cá | Lan quăng | cá cắn sau đúng 3 giây; loài thuộc độ hiếm "thường", nặng ≤ 1 kg; cửa sổ giật 1.5 giây; phao không quá 40 % tầm cần |
| AC-FR36.2 | FR36 | edge | Lan đang kéo con cá đầu tiên | Lan giữ cuốn liên tục không nhả | dây không đứt; cá lên bờ; lần quăng sau dùng luật thường |
| AC-FR36.3 | FR36 | negative | A đã từng kéo được cá | client gửi thông điệp xin "luật người mới" | server bỏ qua; A câu theo luật thường |
| AC-FR36.4 | FR36 | edge | Lan giật trượt con cá đầu tiên | Lan quăng lại | lần quăng này vẫn dùng luật người mới |
| AC-FR36.5 | FR36 | positive | người chơi mới vừa vào phòng, chọn mồi xịn còn 10 lần | làm theo gợi ý (giữ quăng, bấm khi phao chìm, giữ cuốn, nhả khi dây đỏ) | con cá đầu tiên vào giỏ trong ≤ 25 giây kể từ lúc vào phòng; cá vùng vẫy đúng một lần; mồi xịn vẫn 10 lần |
| AC-FR36.6 | FR36 | edge | người chơi mới kéo con cá đầu tiên lên khi DB lỗi liên tục 30 giây | cá không lưu được, người chơi quăng lại | lần quăng này vẫn dùng luật người mới |
| AC-FR37.1 | FR37 | positive | A đã kéo được 3 con chép, nặng nhất 2.4 kg, chưa từng câu cá lăng | A mở "Sổ tay cá" | chép hiện tên, độ hiếm "khá", "Kỷ lục 2.4 kg", "3 con"; cá lăng chỉ hiện bóng đen và "?" |
| AC-FR37.2 | FR37 | negative | B đã câu được cá lăng, A thì chưa | A mở "Sổ tay cá" | cá lăng của A vẫn là bóng đen |
| AC-FR37.3 | FR37 | edge | A đã bán hết cá chép | A mở "Sổ tay cá" | chép vẫn hiện kỷ lục và số con (bán không xoá) |
| AC-FR38.1 | FR38 | positive | A và B cùng Phòng #1; A vừa câu được trắm cỏ (hiếm) | B bấm vào A, rồi bấm "Vỗ tay" trên thẻ của A trong 10 giây | mọi người trong Phòng #1 thấy chữ "Vỗ tay" của B trên đầu A trong 2 giây |
| AC-FR38.2 | FR38 | negative | A vừa câu được cá hiếm | A tự bấm phản ứng cho cá của mình, hoặc C ở Phòng #2 gửi phản ứng, hoặc B gửi sau 10 giây | server bỏ qua; không ai thấy phản ứng |
| AC-FR38.3 | FR38 | edge | A vừa câu được cá hiếm | B bấm phản ứng 5 lần | chỉ phản ứng đầu tiên của B được hiện |
| AC-FR39.1 | FR39 | positive | A có cần cấp 1, dây cấp 1, bán cá xong còn 280 xu | xem kết quả bán | hiện "Dây cấp 2: cần thêm 120 xu" |
| AC-FR39.2 | FR39 | negative | A đã sở hữu cần cấp 3 và dây cấp 3 | A bán cá | không hiện gợi ý mục tiêu |
| AC-FR39.3 | FR39 | edge | A có cần cấp 1, dây cấp 1, bán cá xong có 450 xu | xem kết quả bán | hiện "Đủ xu mua Dây cấp 2" |
| AC-FR40.1 | FR40 | positive | mô phỏng seed cố định, 10 000 lần quăng mỗi loại mồi, luật thường | so thời gian chờ cá cắn trung bình | cơ bản > thường > xịn, đúng theo hệ số cấu hình (sai số ≤ 5 %) |
| AC-FR40.2 | FR40 | negative | A chọn mồi cơ bản | client gửi thông điệp xin rút ngắn thời gian chờ | server bỏ qua; thời gian chờ theo mồi cơ bản |
| AC-FR41.1 | FR41 | positive | hệ điều hành bật "giảm chuyển động", A mở game lần đầu | A vào phòng và kéo cá lúc độ căng > 85 % | thanh chuyển động ở 0 %; màn hình không rung, làn không nhấp nháy, nước không gợn; độ căng vẫn hiện bằng thanh và tiếng |
| AC-FR41.2 | FR41 | edge | A đặt chuyển động 40 % rồi tải lại trang | A vào phòng | thanh vẫn ở 40 % |
| AC-FR41.3 | FR41 | negative | localStorage bị chặn | A đổi thanh chuyển động | áp dụng trong phiên hiện tại; không lỗi |
| AC-FR42.1 | FR42 | positive | A bật "Bấm để cuốn", đang Fighting | A bấm Space một lần rồi thả tay | cuộn tiếp tục cuốn tới khi A bấm Space lần nữa |
| AC-FR42.2 | FR42 | negative | A bật "Bấm để cuốn", đang gõ chat | A nhấn Space | Space chỉ gõ dấu cách, không đổi trạng thái cuốn |
| AC-FR43.1 | FR43 | positive | A bật "Nới cửa sổ giật" | phao nhúng, A giật sau 1.2 giây | cá dính câu |
| AC-FR43.2 | FR43 | negative | A tắt "Nới cửa sổ giật" | phao nhúng, A giật sau 1.2 giây | "Cá đã chạy mất" |
| AC-FR43.3 | FR43 | negative | A bật "Nới cửa sổ giật" | client gửi độ dài cửa sổ 10 giây | server chỉ chấp nhận bật/tắt; cửa sổ là 1.5 giây |
| AC-FR44.1 | FR44 | positive | A đã tắt tiếng | cá cắn câu A, A giật trúng, độ căng vượt 85 %, cá lên bờ | mỗi khoảnh khắc có tín hiệu hình riêng (phao chìm + vòng gợn, khung hình dừng ngắn, dây rung + thanh đỏ, cá vọt khỏi nước + thẻ kết quả) |
| AC-FR44.2 | FR44 | positive | A bật tiếng | cá cắn câu A | phát tiếng "tõm" riêng cho cá cắn, khác tiếng phao rơi |
| AC-FR44.3 | FR44 | negative | B ở ghế bên cạnh có cá cắn, A đang chờ | A nhìn và nghe | không có tiếng cá cắn nào phát cho A; ở làn B chỉ có một vòng gợn mờ; làn của A không sáng lên |
| AC-FR44.4 | FR44 | positive | A đã tắt tiếng, chuyển động 0 % | phao rơi, cá cắn, giật trúng, độ căng > 85 %, đứt dây, cá lên bờ, cá hiếm lên bờ | mỗi khoảnh khắc vẫn có tín hiệu hình tĩnh riêng: vòng gợn tĩnh khi phao rơi; phao chìm + vòng tĩnh + vòng đếm ngược khi cá cắn; dây căng thẳng khi giật trúng; dây và thanh độ căng đổi sang đỏ kèm biểu tượng cảnh báo khi > 85 %; dây đứt rơi xuống + "Đứt dây!"; thẻ kết quả; thẻ có viền và nhãn độ hiếm |
| AC-FR44.5 | FR44 | positive | A bật tiếng | phao rơi, đứt dây, cá hiếm lên bờ | mỗi khoảnh khắc có tiếng riêng (tõm nhẹ, phựt, kèn theo độ hiếm), khác tiếng cá cắn |
| AC-FR44.6 | FR44 | positive | 8 người trong phòng, ảnh chụp chuyển sang thang xám | so độ sáng | đầu phao, dây và nhân vật của A có tương phản với nền cao nhất trong cảnh; đầu phao của A ≥ 3:1 so với mặt nước ở mọi khoảng cách |
| AC-FR45.1 | FR45 | positive | mô phỏng seed cố định, 10 000 lần cắn mỗi vùng, cùng mồi | so tỉ lệ hiếm + huyền thoại và cân nặng trung bình | gần < giữa < xa, đúng theo hệ số cấu hình (sai số ≤ 2 điểm %) |
| AC-FR45.2 | FR45 | negative | A dùng cần cấp 1 (tầm mặc định 20 m) | client gửi thông điệp xin "vùng xa" hoặc khoảng cách 30 m | server tính vùng từ lực quăng và cần đang trang bị; phao không quá 20 m |
| AC-FR45.3 | FR45 | edge | A dùng cần cấp 2 | quăng 100 % lực | phao rơi ở vùng xa (≥ 20 m) |
| AC-FR43.4 | FR43 | edge | A bật "Nới cửa sổ giật" rồi tải lại trang | A câu tiếp | cài đặt vẫn bật |
| AC-FR10.4 | FR10 | edge | A giật trúng cá, không cuốn dây | 60 giây trôi qua | "Cá đã thoát"; A về Idle; giỏ không đổi; mồi đã dùng |
| AC-FR23.6 | FR23 | edge | A đang Fighting và giữ Space liên tục 5 phút | hết 5 phút | A không bị cảnh báo AFK hay đưa ra sảnh vì giữ nút |
| AC-FR23.5 | FR23 | edge | A đang Waiting, không input 5 phút | hết 5 phút | A về sảnh; trạng thái câu Idle; mồi đã dùng không hoàn |
| AC-FR44.7 | FR44 | positive | A bật dấu "!" trong Cài đặt rồi tải lại trang | cá cắn câu A | dấu "!" hiện trên phao A; cài đặt vẫn bật; mặc định (chưa bật) thì không hiện |
| AC-FR44.8 | FR44 | positive | 8 người trong phòng, chuyển động 100 % | cá cắn câu A, A giật trúng | khi cá cắn, làn A sáng hơn và các làn khác tối đi; khi giật trúng, hình dừng 60 ms (±20 ms) |
| AC-FR27.6 | FR27 | positive | trong sảnh | chỉ dùng bàn phím: Tab tới "Cài đặt", Enter, bật "Nới cửa sổ giật", Esc; Tab tới "Sổ tay cá", Enter | cả hai màn thao tác được không cần chuột |
| AC-FR12.7 | FR12 | edge | DB lỗi; A kéo cá lên bờ; lần thử lưu bắt đầu ở giây 28 commit thành công ở giây 30.5 | hết giờ | A thấy cá vào giỏ, không thấy "cá chưa được lưu" |
| AC-FR12.8 | FR12 | edge | A ngồi một mình, kéo cá lên bờ khi DB lỗi, rồi bấm "Rời phòng" (phòng bị xoá) | DB hoạt động lại sau 10 giây | cá vẫn được lưu vào giỏ |
| AC-FR16.6 | FR16 | negative | A có 300 xu, mua gói mồi thường; mất kết nối trước khi nhận ack (kể cả khi đang ở sảnh hoặc server khởi động lại giữa hai lần); client gửi lại cùng mã yêu cầu | server nhận lần hai | chỉ trừ xu và cộng lượt một lần |
| AC-FR35.4 | FR35 | positive | A quăng 20 % lực rồi 100 % lực | so phao hai lần | phao lần sau cao hơn trên màn hình và vẽ nhỏ hơn |
| AC-FR27.7 | FR27 | negative | A trong phòng, Idle | A bấm chuột lên mặt nước, giữ chuột rồi nhả | không quăng, không giật, không cuốn; chỉ thẻ người chơi (nếu bấm trúng người) hay menu phản hồi chuột |
| AC-FR27.8 | FR27 | positive | A trong phòng, Idle, có 9 mồi thường | chỉ dùng bàn phím: 2, giữ Space rồi nhả, chờ phao nhúng, Space, giữ Space tới khi cá lên bờ, C, Esc | đổi mồi, quăng, giật, kéo, mở và đóng cửa hàng không cần chuột |
| AC-FR46.1 | FR46 | positive | cửa sổ 1280×720, 1440×900 và 1920×1080 | vào phòng | cảnh lấp đầy khung theo 16:9 (viền hai bên hoặc trên dưới nếu khác tỉ lệ); không có thanh cuộn; mọi nút HUD và chip xu, giỏ, mồi đều thấy |
| AC-FR46.2 | FR46 | positive | A trong phòng, Idle | A bấm "Sổ tay cá" (hoặc N) | sổ tay mở thành lớp phủ phía phải; người khác vẫn câu và cử động phía sau; Esc đóng lớp phủ |
| AC-FR46.3 | FR46 | negative | A đang chờ phao, mở Sổ tay cá (N); cá cắn | A bấm Space (focus không ở nút nào trong lớp phủ) | A giật được cá như khi không có lớp phủ; cá không bị mất vì lớp phủ (BR20) |
| AC-FR46.4 | FR46 | edge | A đang mở Cài đặt và Tab tới công tắc "Tắt tiếng" | A bấm Space | công tắc đổi; không có lần quăng nào |
| AC-FR46.5 | FR46 | positive | A trong phòng, cửa sổ thường | A bấm "Toàn màn hình" (hoặc F), rồi F lần nữa | trình duyệt vào toàn màn hình, cảnh lấp đầy màn; lần sau thoát toàn màn hình |
| AC-FR47.1 | FR47 | positive | A và B cùng Phòng #1; B có cá to nhất chép 4,2 kg, cần cấp 2, dây cấp 1, 37 con, 5 loài, 2.400 xu từng kiếm | A bấm vào nhân vật B | thẻ hiện "Chép 4,2 kg", cần cấp 2 và dây cấp 1, "37 con, 5/8 loài", "2.400 xu" |
| AC-FR47.2 | FR47 | edge | B vừa câu được trắm cỏ (hiếm) | A bấm vào B sau 3 giây, rồi lần nữa sau 12 giây | lần đầu thẻ có ba nút phản ứng; lần sau không có |
| AC-FR47.4 | FR47 | negative | A vừa câu được lăng (huyền thoại) | A bấm vào chính mình trong 10 giây | thẻ của A không có nút phản ứng |
| AC-FR47.5 | FR47 | edge | D mới vào, chưa câu con nào | A bấm vào D | thẻ hiện "Chưa có cá nào. Đang câu con đầu tiên.", 0 con, 0/8 loài |
| AC-FR47.3 | FR47 | negative | ghế số 7 trống; C ở Phòng #2 | A bấm vào ghế số 7; client của A xin thẻ của C | không có thẻ cho ghế trống; server từ chối thẻ của C (không cùng phòng) |
| AC-FR48.1 | FR48 | positive | phòng có người, chuyển động 100 % | quan sát 5 phút, A thả câu chờ | thấy đủ: đàn cá con, cá đớp mồi (vòng gợn), rùa nổi lên, nòng nọc, vịt mẹ và vịt con, cà niễng, lá sen có hoa súng, chuồn chuồn (một con đậu ngọn cần A khi A chờ, bay đi khi cá cắn), bói cá lao xuống, cò bờ xa, bướm, ếch trên lá sen; nghe tiếng ve và tiếng ếch; phao rơi cách lá sen có ếch ≤ 90 px trên màn hình (khung 1280×720) thì ếch nhảy xuống nước |
| AC-FR48.2 | FR48 | negative | hai phòng cùng seed server; một client tắt hiển thị sinh vật (chế độ test) | câu 200 lần mỗi phòng với cùng chuỗi lực quăng | kết quả câu của hai phòng giống hệt nhau; client không gửi thông điệp nào về sinh vật |
| AC-FR48.3 | FR48 | edge | chuyển động 0 % | quan sát 1 phút | sinh vật vẫn hiện nhưng đứng yên; không có vật nào bay ngang hay lướt qua |
| AC-FR49.1 | FR49 | positive | 8 người trong phòng, hai người trong đó cùng dáng | chụp cảnh | 8 ghế nhìn khác nhau; người vào sau trong hai người cùng dáng có màu áo và màu ghế khác |
| AC-FR49.3 | FR49 | positive | A câu ở Phòng #1 rồi chuyển sang Phòng #2, hôm sau vào lại | B nhìn A ở mỗi lần | A luôn cùng mũ, áo, ghế, đồ cạnh ghế |
| AC-FR49.4 | FR49 | negative | chuyển động 0 %, B Idle 2 phút | quan sát B | B không có động tác rảnh tay nào |
| AC-FR49.2 | FR49 | negative | B đang Fighting 30 giây | quan sát B | B không gãi đầu, uống nước hay ngoái nhìn; chỉ có tư thế kéo |
| AC-FR42.3 | FR42 | edge | A bật "Bấm để cuốn", đang cuốn | cá lên bờ rồi A quăng lần sau và cá cắn, A giật trúng | lần kéo mới bắt đầu ở trạng thái không cuốn |
| AC-FR39.4 | FR39 | edge | A sở hữu cần cấp 1 và 3, dây cấp 3 | A bán cá | không gợi ý cần cấp 2 (thấp hơn cấp cao nhất đang có); không hiện gợi ý |

## Business rules [S F]

| ID | Rule | Applies to | Source |
|----|------|------------|--------|
| BR1 | Tên người chơi: 3–16 ký tự, chỉ chữ cái (có dấu tiếng Việt), số, `_`; duy nhất không phân biệt hoa thường; không chứa từ trong danh sách từ tục (file cấu hình). Tên được chuẩn hoá Unicode NFC trước khi kiểm và lưu. Với **tên**, từ tục bị chặn nếu tên **chứa** từ đó ở bất kỳ vị trí nào (dính liền chữ khác hay nối bằng `_` đều bị chặn), không phân biệt hoa thường, **giữ dấu** (Q47). Với **chat** (BR12), từ tục so khớp **nguyên từ** (Q40). Dạng không dấu muốn chặn phải có trong danh sách. | FR1, FR2 | Q10, Q36, Q40, Q47 |
| BR2 | Người chơi mới nhận 100 xu, cần cấp 1, dây cấp 1, mồi cơ bản. | FR1 | Q24 |
| BR3 | Giỏ cá chứa tối đa 20 con (mặc định, cấu hình được); khi đầy thì không được quăng. | FR12 | Q24, Q29 |
| BR4 | Cần: cấp 1 miễn phí, cấp 2 = 600 xu, cấp 3 = 2500 xu. Cấp cao hơn quăng xa hơn và cuốn nhanh hơn; hệ số cụ thể nằm trong file cấu hình. | FR7, FR16 | Q13, Q24 |
| BR5 | Dây: cấp 1 miễn phí (chịu 3 kg), cấp 2 = 400 xu (6 kg), cấp 3 = 1800 xu (12 kg). Dây đứt khi độ căng vượt sức chịu (trừ con cá đầu tiên theo luật người mới, FR36); đứt dây không làm mất dây. | FR10, FR16 | Q24, Q36 |
| BR6 | Mồi: cơ bản miễn phí không giới hạn; mồi thường 20 xu / 10 lần; mồi xịn 80 xu / 10 lần. Mỗi lần quăng dùng 1 lần mồi đang chọn; loại mồi được chốt lúc quăng và quyết định trọng số cá cắn của lần đó. Tỉ lệ cá hiếm + huyền thoại tăng nghiêm ngặt: cơ bản < thường < xịn; hệ số trong file cấu hình. | FR16, FR18, FR31 | Q13, Q24, Q44, Q45 |
| BR7 | Giá bán một con = giá/kg của loài × cân nặng (kg), làm tròn xuống số nguyên xu. | FR19 | Q24, Q36 |
| BR8 | Loài cá (độ hiếm, cân nặng, giá/kg): Rô phi (thường, 0.2–1.5, 10) · Diếc (thường, 0.1–0.8, 12) · Mè (thường, 0.5–3, 8) · Chép (khá, 0.5–5, 20) · Trê (khá, 0.3–2.5, 25) · Lóc (hiếm, 0.5–4, 40) · Trắm cỏ (hiếm, 2–10, 30) · Lăng (huyền thoại, 3–15, 80). Cân nặng làm tròn 0.1 kg. | FR8, FR24 | Q25 |
| BR9 | Một phòng tối đa 8 người; "Câu ngay" chọn phòng còn chỗ đông nhất, hoà thì phòng tạo trước; phòng trống được xoá. Ghế đang được giữ cho người mất kết nối (BR10) tính là có người: tính vào x/8 và giữ phòng không bị xoá. | FR5, FR6 | Q7, Q17, Q36 |
| BR10 | Mất kết nối: giữ chỗ 30 giây; trận kéo đang dở bị huỷ ngay (cá thoát), mồi đã dùng không hoàn lại. | FR22 | Q20 |
| BR11 | AFK: không có input 4 phút → cảnh báo; 5 phút → về sảnh. "Input" là mọi thao tác chuột hoặc phím trong tab game (kể cả di chuột, chat, mở cửa hàng, và đang giữ Space để cuốn); bị đá khi đang Charging/Waiting/Bite/Fighting thì về Idle như rời phòng (mồi không hoàn), cá đang Saving vẫn được lưu; client báo "còn hoạt động" cho server tối đa 1 lần / 10 giây. | FR23 | Q27, Q48, Q65 |
| BR12 | Chat: tối đa 200 ký tự, tối đa 1 tin mỗi giây mỗi người, từ tục thay bằng `***` (so khớp nguyên từ, giữ dấu), không lưu lịch sử. Tin vượt 1/giây bị bỏ và người gửi thấy "Gửi chậm lại". | FR14 | Q22, Q40 |
| BR13 | Thông báo cho mọi người trong cùng phòng (không gửi phòng khác) khi cá có độ hiếm "hiếm" hoặc "huyền thoại". | FR15 | Q14, Q25, Q33 |
| BR14 | Bảng xếp hạng top 20: (a) tổng xu từng kiếm được từ bán cá — mua đồ không làm giảm, tăng mỗi lần bán; (b) cá nặng nhất mỗi loài, mỗi người chơi một dòng (con nặng nhất của họ), cập nhật khi cá lên bờ. Hoà thì ai đạt trước đứng trên. Bán cá không xoá bản ghi câu. | FR21 | Q15, Q34, Q36 |
| BR15 | Mọi thay đổi xu, đồ, giỏ được ghi trong một giao dịch DB trước khi báo kết quả cho client; xu không bao giờ âm; yêu cầu lặp lại (cùng mã yêu cầu, kể cả mua gói mồi, Q69) không tạo thay đổi lần hai. | FR16, FR19, FR11 | Q16, Q21 |
| BR16 | Shop chỉ mở và mọi thao tác mua / trang bị / chọn mồi / bán chỉ được server chấp nhận khi người chơi ở sảnh hoặc trạng thái câu là Idle (dây đã thu). | FR20, FR17 | Q30, Q44 |
| BR17 | Một token chỉ có một phiên hoạt động; phiên mới thay phiên cũ và tiếp quản chỗ ngồi của phiên cũ nếu có; trận kéo dở bị huỷ, mồi đã dùng mất. | FR25 | Q31, Q38 |
| BR19 | (a) Tỉ lệ loài, cân nặng và thời gian chờ chỉ là hàm của mồi, vùng (FR45), luật người mới (FR36) và file cấu hình — không có đầu vào nào khác theo người chơi (kiểm bằng test: cùng seed + cùng đầu vào cho cùng kết quả với mọi người chơi). (b) Thời gian chờ không bao giờ vượt khoảng cấu hình. (c) Rời game không làm mất gì ngoài các luật đã ghi (BR10, FR33). (d) Phản ứng (FR38) và thông báo chỉ phát từ hành động của người chơi thật. | FR8, FR31, FR36, FR38, FR40, FR45 | Q63 |
| BR20 | Lớp phủ (xếp hạng, sổ tay, cài đặt) mở được ở mọi trạng thái câu và chỉ để xem: Space và R vẫn điều khiển việc câu, trừ khi focus bàn phím đang ở một nút hay ô trong lớp phủ; cửa hàng chỉ mở khi Idle (FR20); mỗi lúc một lớp phủ. | FR27, FR46 | Q75 |
| BR18 | Cá đã lên bờ mà DB lỗi: server giữ cá và thử ghi lại tới 30 giây; người chơi thấy "Đang lưu cá…" và chưa quăng được ở bất kỳ phòng nào, kể cả khi đã rời phòng (Q51); thông báo cá hiếm gửi về phòng nơi cá được kéo lên (nếu người câu đã rời phòng thì thông báo không có phản ứng; phòng đã bị xoá thì bỏ thông báo, Q79); quá 30 giây và lần thử đang chạy đã kết thúc mà vẫn chưa lưu được thì báo "Lỗi máy chủ, cá chưa được lưu" (Q68: thông báo luôn đúng; có thể muộn vài giây), cá mất, không ghi một nửa. | FR12, FR33 | Q37, Q51 |

## Roles & permissions [S F]

| Action / resource | Guest player | Visitor (no token) | Operator |
|-------------------|--------------|--------------------|----------|
| Tạo người chơi bằng tên | ❌ (đã có) | ✅ | ❌ |
| Vào sảnh / xem danh sách phòng | ✅ | ❌ | ❌ |
| Vào phòng, câu cá | ✅ | ❌ | ❌ |
| Chat trong phòng | ✅ (chỉ phòng mình đang ở) | ❌ | ❌ |
| Mua / trang bị / bán | own | ❌ | ❌ |
| Xem giỏ, xu, đồ | own | ❌ | ❌ |
| Xem bảng xếp hạng | ✅ | ❌ | ❌ |
| Xem sổ tay cá | own | ❌ | ❌ |
| Xem thẻ người chơi | ✅ (người cùng phòng, kể cả mình) | ❌ | ❌ |
| Gửi phản ứng cá hiếm | ✅ (cùng phòng, không phải cá của mình) | ❌ | ❌ |
| Đổi cài đặt (chuyển động, bấm để cuốn, nới cửa sổ giật) | own | ❌ | ❌ |
| Sửa file cấu hình, chạy/dừng hệ thống | ❌ | ❌ | ✅ (trên máy chủ, ngoài game) |

Mọi API HTTP (trừ `POST /api/players`) và mọi kết nối socket yêu cầu token hợp lệ; bảng xếp hạng không công khai. Từ chối được kiểm tra bởi AC-FR4.3 (Visitor vào sảnh/phòng/chat/cửa hàng qua socket không token), AC-FR21.7 (bảng xếp hạng không token), AC-FR3.2 (token sai), AC-FR13.2 (khác phòng), AC-FR17.2 (đồ không sở hữu), AC-FR25.2 (phiên cũ), AC-FR11.1 (thay đổi không hợp lệ), AC-FR1.5 (đã có tên thì không tạo người chơi thứ hai).

## Data requirements [S F]

| Entity | Field | Type | Required | Constraints / validation | Notes |
|--------|-------|------|----------|--------------------------|-------|
| Player | id | uuid | yes | primary key | |
| Player | name | string(16) | yes | BR1; unique on lower(name) | hiện công khai |
| Player | token_hash | string(64) | yes | unique; chỉ lưu hash của token | token gốc chỉ ở trình duyệt |
| Player | coins | integer | yes | ≥ 0 | BR15 — số dư hiện tại |
| Player | lifetime_earned | integer | yes | ≥ 0, chỉ tăng | BR14 — tổng xu từng kiếm từ bán cá |
| Player | lifetime_reached_at | timestamp | yes | cập nhật mỗi lần lifetime_earned tăng | BR14 — phân định hoà trên bảng tổng xu (ai đạt trước) |
| Player | equipped_rod | smallint | yes | 1–3, phải sở hữu | |
| Player | equipped_line | smallint | yes | 1–3, phải sở hữu | |
| Player | selected_bait | enum(basic, normal, premium) | yes | | |
| Player | look | smallint | yes | gán khi tạo, không đổi (FR49, Q76) | công khai trong phòng |
| ShopRequest | player_id, request_id | uuid, uuid | yes | khoá chính kép; ghi cùng giao dịch mua; xoá sau 1 ngày (BR15, Q78) | |
| Player | created_at, last_seen_at | timestamp | yes | | |
| OwnedGear | player_id + kind + tier | uuid, enum(rod, line), smallint | yes | unique (player_id, kind, tier) | cấp 1 tạo sẵn |
| BaitStock | player_id + bait | uuid, enum(normal, premium) | yes | uses ≥ 0 | mồi cơ bản không có dòng |
| BasketFish | id | uuid | yes | primary key | |
| BasketFish | player_id | uuid | yes | ≤ sức chứa giỏ mỗi người (BR3, mặc định 20) | |
| BasketFish | species_id | string | yes | thuộc bảng loài | |
| BasketFish | weight_g | integer | yes | trong khoảng của loài | |
| BasketFish | catch_id | uuid | yes | FK CatchRecord | |
| CatchRecord | id, player_id, species_id, weight_g, caught_at | uuid, uuid, string, int, timestamp | yes | không xoá khi bán | nguồn bảng xếp hạng |
| Room (bộ nhớ server) | id (số tăng dần, phòng tạo trước có id nhỏ hơn), seats[8], players | runtime | — | ≤ 8 người | không lưu DB; id dùng phân định hoà "Câu ngay" (BR9) |
| ChatMessage (bộ nhớ) | room_id, player_id, text | runtime | — | BR12 | không lưu |

```mermaid
erDiagram
  PLAYER ||--o{ OWNED_GEAR : owns
  PLAYER ||--o{ BAIT_STOCK : has
  PLAYER ||--o{ BASKET_FISH : holds
  PLAYER ||--o{ CATCH_RECORD : caught
  CATCH_RECORD ||--o| BASKET_FISH : "still in basket"
```

- **Retention / deletion:** dữ liệu người chơi giữ vô thời hạn trong MVP; không có chức năng xoá trong game (operator có thể xoá DB). Chat và phòng không lưu.
- **Migration of existing data:** none — dự án mới.

## State model [F]

Trạng thái câu của một người chơi (server giữ):

```mermaid
stateDiagram-v2
  [*] --> Idle
  Idle --> Charging : press (giỏ < sức chứa, có mồi)
  Charging --> Waiting : release (cast)
  Waiting --> Bite : server chọn cá cắn
  Waiting --> Idle : nút Thu dây (R) / hết thời gian chờ (tự thu)
  Bite --> Fighting : strike trong cửa sổ
  Bite --> Idle : strike sai / hết cửa sổ (cá chạy)
  Waiting --> Idle : strike khi chưa nhúng (cá chạy)
  Fighting --> Idle : landed (cá vào giỏ)
  Fighting --> Idle : line break
  Fighting --> Idle : disconnect / session replaced (huỷ)
  Charging --> Idle : disconnect
  Bite --> Idle : disconnect
  Waiting --> Idle : disconnect / session replaced / rời phòng
  Charging --> Idle : session replaced / rời phòng
  Bite --> Idle : session replaced / rời phòng
  Fighting --> Idle : rời phòng (huỷ)
  Fighting --> Idle : 60 s chưa lên bờ (cá thoát)
  Charging --> Idle : AFK 5 phút
  Waiting --> Idle : AFK 5 phút
  Bite --> Idle : AFK 5 phút
  Fighting --> Idle : AFK 5 phút
  Saving --> Saving : disconnect / session replaced / rời phòng / AFK (vẫn thử lưu)
  Fighting --> Saving : landed, DB lỗi
  Saving --> Idle : lưu được / 30s hết
```

| From | Event | Guard | To | Side effects |
|------|-------|-------|----|--------------|
| Idle | press | giỏ < sức chứa, mồi đã chọn còn lần dùng | Charging | khoá nút cửa hàng |
| Charging | release | lực kẹp 0–100% | Waiting | trừ 1 mồi (BR6); phát vị trí phao cho phòng |
| Waiting | bite | server timer | Bite | phát "phao nhúng"; mở cửa sổ giật |
| Waiting | nút "Thu dây" / phím R | — | Idle | không hoàn mồi |
| Waiting | hết thời gian chờ tối đa | không có cá cắn | Idle | server tự thu dây; "Không có cá cắn"; không hoàn mồi |
| Waiting | strike | phao chưa nhúng | Idle | "Cá đã chạy mất" |
| Bite | strike | trong cửa sổ | Fighting | bắt đầu mô phỏng kéo |
| Bite | window end / strike late | — | Idle | "Cá đã chạy mất" |
| Fighting | distance = 0 | độ căng chưa vượt | Idle | ghi CatchRecord + BasketFish trong 1 giao dịch; thông báo nếu hiếm |
| Fighting | tension > line strength | — | Idle | "Đứt dây!"; không ghi cá |
| Fighting | 60 s kể từ lúc giật trúng | cá chưa lên bờ | Idle | "Cá đã thoát"; không ghi cá, mồi đã dùng (Q65) |
| Charging / Waiting / Bite / Fighting | AFK 5 phút | — | Idle (về sảnh) | như rời phòng (Q65) |
| Fighting | disconnect / session replaced | — | Idle | huỷ trận, không ghi cá, mồi đã dùng mất |
| Charging | disconnect / session replaced | — | Idle | chưa quăng nên chưa trừ mồi |
| Waiting | disconnect / session replaced | — | Idle | thu dây; mồi đã dùng mất |
| Bite | disconnect / session replaced | — | Idle | cá chạy; mồi đã dùng mất |
| Charging | press | lực đã đạt 100 % | Charging | lực giữ ở 100 % tới khi nhả |
| Fighting | distance = 0 | DB lỗi | Saving | giữ cá trong bộ nhớ, thử ghi lại tới 30 s (BR18) |
| Saving | ghi DB thành công | ≤ 30 s | Idle | cá vào giỏ; như landed |
| Saving | 30 s hết | DB vẫn lỗi | Idle | "Lỗi máy chủ, cá chưa được lưu"; không ghi gì |
| Saving | disconnect / session replaced / rời phòng / AFK | — | Saving | việc thử lưu tiếp tục tới khi lưu được hoặc hết 30 s; kết quả gửi cho phiên hiện tại nếu có; AFK chờ Saving xong mới đưa về sảnh (Q29, Q37) |
| Charging / Waiting / Bite / Fighting | rời phòng | — | Idle | như disconnect: huỷ, không ghi cá, mồi đã dùng không hoàn (Q43) |

Kết nối của người chơi trong phòng:

```mermaid
stateDiagram-v2
  [*] --> Connected
  Connected --> Held : disconnect
  Held --> Connected : reconnect ≤ 30s
  Held --> Gone : 30s hết
  Connected --> Connected : tab mới cùng token tiếp quản ghế (tab cũ bị ngắt)
  Held --> Connected : tab mới cùng token tiếp quản ghế
  Connected --> Gone : rời phòng / AFK 5 phút
  Gone --> [*]
```

| From | Event | Guard | To | Side effects |
|------|-------|-------|----|--------------|
| Connected | disconnect | — | Held | giữ chỗ; huỷ trận kéo (cá đang Saving vẫn được lưu) |
| Held | reconnect | cùng token, ≤ 30 s | Connected | gửi lại trạng thái phòng |
| Held | timeout | > 30 s | Gone | giải phóng chỗ; cập nhật sảnh |
| Connected | leave / AFK | — | Gone | giải phóng chỗ ngay; cập nhật sảnh; xoá phòng nếu không còn ghế Connected hay Held (FR33, BR9) |
| Connected / Held | session replaced | cùng token | Connected (phiên mới) | tab cũ bị ngắt; tab mới tiếp quản đúng ghế; trận dở bị huỷ (Q38) |

## Interfaces [S F]

| Kind | Name | Direction | Consumer / provider | FRs |
|------|------|-----------|---------------------|-----|
| HTTP | `POST /api/players` (tạo từ tên) | inbound | web client | FR1, FR2 |
| HTTP | `GET /api/me` (theo token) | inbound | web client | FR3 |
| HTTP | `GET /api/leaderboard` | inbound | web client | FR21 |
| WebSocket | Socket.IO lobby events (room list, quick play, join) | both | web client | FR4–FR6 |
| WebSocket | Socket.IO room events (cast, strike, reel, state snapshots, chat, announce) | both | web client | FR7–FR15, FR22, FR23, FR25 |
| WebSocket | Socket.IO shop events (buy, equip, select bait, sell) | both | web client | FR16–FR20 |
| WebSocket | Socket.IO reactions, settings (wide strike), leave room, reel in | both | web client | FR33, FR34, FR38, FR43 |
| HTTP | `GET /api/fishlog` (sổ tay cá của mình) | inbound | web client | FR37 |
| HTTP | `GET /api/players/:id/card` (thẻ người chơi cùng phòng) | inbound | web client | FR47 |
| HTTP | `GET /api/config/public` (giá, loài, vùng, thời gian — không có seed RNG) | inbound | web client | FR24, FR39, FR45 |
| File | `config/game.json` (kinh tế, loài cá, thời gian) | inbound | server | FR24 |
| CLI | `docker compose up` | operator | operator | FR26 |

Chi tiết thông điệp nằm trong DESIGN.

## UI & screens [S F]

| ID | Screen | Roles | States | FRs |
|----|--------|-------|--------|-----|
| SCR1 | Nhập tên | Visitor | loading (đang kết nối), empty, error (tên sai/trùng, mất server), success | FR1, FR2, FR3, FR27 |
| SCR2 | Sảnh: xu, danh sách phòng, "Câu ngay", cửa hàng, bảng xếp hạng, sổ tay cá, cài đặt, tắt tiếng | Guest player | loading, empty (chưa có phòng — "Câu ngay" tạo phòng), error (mất kết nối), success | FR4, FR5, FR20, FR21, FR28 |
| SCR3 | Phòng câu (nút Toàn màn hình, phím F), nhìn từ sau lưng người câu, camera cố định, mỗi ghế một làn cố định (FR35); phong cách vẽ tay phẳng với mặt nước có phản chiếu và gợn (Q56); nắng ban ngày cố định với sinh vật nhỏ và âm nền (Q57); khi cá cắn câu của mình, làn của mình sáng lên và các làn khác tối nhẹ (Q58): một màn hình đầy khung, không cuộn trang (FR46, Q70): mỗi ghế một dáng người, ghế và đồ riêng (FR49), sinh vật trong hồ (FR48); HUD trên cùng gồm tên phòng, xu, giỏ x/sức chứa, mồi đang chọn + số lần còn (phím 1/2/3), các nút Cửa hàng (C, khoá khi không Idle), Xếp hạng (B), Sổ tay cá (N), Cài đặt (Esc), Rời phòng, mở dạng lớp phủ trên cảnh; vòng đo trên đầu nhân vật của mình hiện lực khi lấy đà và độ căng khi kéo; gợi ý phím ngay trên làn mình; bấm chuột vào một người mở thẻ thông tin (FR47, có nút phản ứng khi người đó vừa câu được cá hiếm); chat mở bằng Enter ở góc dưới trái; thông báo | Guest player | loading (vào phòng), success, reconnecting overlay, error (mất kết nối quá 30 s → về sảnh; thao tác bị server từ chối → toast lỗi), giỏ đầy, hết mồi, "Đang lưu cá…", AFK warning, "đã mở nơi khác" | FR7–FR15, FR20, FR21, FR22, FR23, FR25, FR28, FR33, FR34, FR35, FR36, FR38, FR41–FR44, FR46–FR49 |
| SCR4 | Cửa hàng (lớp phủ trên SCR3 khi mở từ phòng, FR46): tab Mua (cần/dây/mồi), Trang bị, Bán (giỏ; sau khi bán hiện mục tiêu kế tiếp FR39) | Guest player | loading, empty (giỏ trống ở tab Bán), error (không đủ xu, mất kết nối), success | FR16–FR20 |
| SCR5 | Bảng xếp hạng (lớp phủ khi mở từ phòng): tab Tổng xu từng kiếm + 8 tab loài | Guest player | loading, empty (chưa ai câu loài này), error, success | FR21 |
| SCR7 | Sổ tay cá (lớp phủ): 8 loài, bóng đen nếu chưa câu được; tên, độ hiếm, kỷ lục, số con | Guest player | loading, empty (chưa câu được con nào — "Quăng câu để mở trang đầu tiên"), error, success | FR37 |
| SCR8 | Cài đặt (lớp phủ; có bảng phím): âm thanh, chuyển động 0–100 %, bấm để cuốn, nới cửa sổ giật, dấu "!" khi cá cắn | Guest player | success, error (lưu "nới cửa sổ giật" lên server thất bại: "Chưa lưu được, thử lại", công tắc trở về giá trị cũ) | FR28, FR41, FR42, FR43, FR44, FR27 |
| SCR9 | Thẻ người chơi: tên, cá to nhất, đồ đang dùng, số cá, số loài / số loài trong cấu hình, tổng xu từng kiếm; ba nút phản ứng trong 10 giây sau cá hiếm của người đó | Guest player | loading, empty (chưa câu được con nào: "Chưa có cá nào. Đang câu con đầu tiên."), success, error (không tải được: "Chưa xem được thông tin, thử lại") | FR47, FR38 |
| SCR6 | Kết quả câu (popup): loài, cân nặng, giá ước tính / "Đứt dây!" / "Cá đã chạy mất" / "Không có cá cắn" / "Lỗi máy chủ, cá chưa được lưu" | Guest player | success, fail | FR9, FR10, FR12 |

- **Copy that must not change:** "Giỏ đầy — vào cửa hàng bán cá", "Bạn đã mở game ở nơi khác", "Đứt dây!", "Cá đã chạy mất".
- **Accessibility:** chữ và HUD tương phản ≥ 4.5:1; SCR1, SCR2, SCR4, SCR5, SCR7, SCR8 thao tác được hoàn toàn bằng Tab/Enter; mọi thao tác câu chỉ bằng bàn phím (FR27); nút tắt tiếng (Q32). Màn hình tối thiểu 1280×720.

## Notifications [F]

| Trigger | Channel | Recipient | Content | FR |
|---------|---------|-----------|---------|----|
| Cá hiếm/huyền thoại lên bờ | in-app toast | mọi người trong phòng | "{tên} vừa câu được {loài} {cân nặng} kg!" | FR15 |
| Không input 4 phút | in-app dialog | người chơi đó | "Bạn sẽ được đưa ra sảnh sau 1 phút" | FR23 |
| Phiên bị thay bởi tab mới | in-app overlay | tab cũ | "Bạn đã mở game ở nơi khác" | FR25 |
| Mất kết nối | in-app overlay | người chơi đó | "Đang kết nối lại…" (đếm 30 giây) | FR22 |
| Giỏ đầy | in-app HUD | người chơi đó | "Giỏ đầy — vào cửa hàng bán cá" | FR12 |

## Non-functional requirements [S F]

| ID | Category | Requirement | Measure / threshold | How verified |
|----|----------|-------------|---------------------|--------------|
| NFR1 | performance | Client giữ khung hình ổn định khi phòng đủ 8 người | ≥ 55 FPS (p5) trong 15 phút trên máy tham chiếu: laptop 4 nhân, 8 GB RAM, GPU tích hợp, Chrome mới nhất (Q36) | Buổi chơi thử 8 client, log FPS |
| NFR2 | performance | Phản hồi thao tác câu | round-trip p95 < 150 ms trên LAN | Client đo round-trip mọi thao tác, xuất log |
| NFR3 | performance | Server xử lý nhiều phòng | 4 phòng × 8 bot (32 kết nối) với CPU server < 70 % một nhân (Q36) | Script bot tải |
| NFR4 | reliability | Không mất dữ liệu đã xác nhận | 0 lệch xu/đồ/giỏ sau khi kill server giữa buổi chơi thử | Test khởi động lại; so snapshot DB |
| NFR5 | security | Server không tin client | 100 % thông điệp được kiểm schema và trạng thái; thông điệp sai bị bỏ | Test tích hợp với thông điệp giả mạo (AC-FR8.2, AC-FR11.x) |
| NFR6 | security | Giới hạn tần suất | ≤ 20 thông điệp game/giây/kết nối, ≤ 1 chat/giây (Q36); không giới hạn tạo người chơi theo IP trong MVP chạy LAN (Q39) | Test tích hợp |
| NFR7 | privacy | Token không lộ | Chỉ lưu SHA-256 của token; token không xuất hiện trong log | Kiểm DB và log |
| NFR8 | compatibility | Trình duyệt desktop | Chrome, Firefox, Edge bản mới nhất; độ phân giải ≥ 1280×720 (Q36) | Chạy thử thủ công trên 3 trình duyệt |
| NFR9 | accessibility | Tương phản và bàn phím | tương phản chữ ≥ 4.5:1; đầu phao, dây và vòng đo độ căng của mình ≥ 3:1 so với nền (WCAG 1.4.11); luồng AC-FR27.1 không cần chuột | Kiểm bằng công cụ tương phản; thử thủ công |
| NFR10 | operability | Khởi động một lệnh | `docker compose up` từ repo sạch tới chơi được ≤ 5 phút (lần đầu, có mạng) (Q36) | Thử trên máy sạch |

## External dependencies [F]

| Dependency | Used for | Failure behavior | Owner / SLA |
|------------|----------|------------------|-------------|
| PostgreSQL (container) | lưu người chơi, đồ, giỏ, bản ghi câu | DB không sẵn sàng → server từ chối tạo người chơi / giao dịch, client báo lỗi; không ghi một nửa (fail closed) | operator, local |
| Socket.IO | kênh realtime | rớt kết nối → BR10, tự kết nối lại | thư viện mã nguồn mở |
| Phaser 4 (≥ 4.0, Filter API) | render game 2D | — (gói cùng client) | thư viện mã nguồn mở |
| Asset CC0 (Kenney, OpenGameArt) | hình, âm thanh | thiếu file → hình vẽ bằng code thay thế | giấy phép CC0, ghi nguồn trong repo |
| Docker / Docker Compose | chạy hệ thống | không có Docker → hướng dẫn chạy tay trong README | operator |

## Edge cases & failure modes [L S F]

| ID | Case | Expected behavior | Covers |
|----|------|-------------------|--------|
| EC1 | Hai người tạo cùng một tên đồng thời | Một người thành công, người kia "Tên đã có người dùng" (ràng buộc unique DB) | AC-FR1.3 |
| EC2 | Hai người tranh chỗ cuối của một phòng | Một người vào, người kia "Phòng đã đầy" | AC-FR6.2 |
| EC3 | Bấm mua/bán hai lần nhanh | Chỉ một giao dịch | AC-FR16.3, AC-FR19.2 |
| EC4 | Client gửi thông điệp giả (cá, xu, lực > 100 %) | Bỏ qua hoặc kẹp; không thay đổi dữ liệu | AC-FR8.2, AC-FR11.1, AC-FR11.2 |
| EC5 | Spam thao tác / chat | Phần vượt giới hạn bị bỏ, kết nối giữ nguyên | AC-FR11.3, AC-FR11.4, AC-FR14.2 |
| EC6 | Mất kết nối giữa trận kéo hoặc khi đang chờ / cá cắn | Huỷ, về Idle, giỏ không đổi; cá đang lưu thì vẫn lưu | AC-FR22.3, AC-FR12.6 |
| EC15 | Cá lên bờ khi DB lỗi | Giữ và thử lưu 30 giây, sau đó báo lỗi | AC-FR12.4, AC-FR12.5 |
| EC7 | Mở tab thứ hai | Tab mới thắng, tab cũ bị ngắt và không thao tác được | AC-FR25.1, AC-FR25.2 |
| EC8 | Giỏ đầy giữa trận kéo (19 → 20) | Con cá đang kéo vẫn vào giỏ; khoá lần quăng sau | AC-FR12.3 |
| EC9 | Server khởi động lại | Phòng mất (người chơi về sảnh khi kết nối lại); xu/đồ/giỏ đã xác nhận còn nguyên | NFR4 |
| EC10 | DB không sẵn sàng | Tạo người chơi và giao dịch bị từ chối với lỗi; quay lại bằng token báo lỗi và giữ token; cá đã lên bờ được giữ và thử lưu lại 30 giây (BR18); không ghi một nửa | AC-FR1.4, AC-FR3.4, AC-FR16.4, AC-FR12.4, AC-FR12.5 |
| EC11 | File cấu hình hỏng | Server không khởi động, báo khoá sai | AC-FR24.2 |
| EC12 | Người dùng xoá dữ liệu trình duyệt | Mất token → vào như người mới; tên cũ vẫn bị chiếm (đã chấp nhận ở Q9) | AC-FR3.3 |
| EC13 | Cá nặng hơn mọi dây (cá lăng 15 kg > 12 kg) | Chỉ câu được nếu người chơi nhả dây đúng lúc để độ căng không vượt ngưỡng | AC-FR10.2 |
| EC14 | Space khi đang gõ chat | Không quăng câu | AC-FR27.3 |

## Constraints & assumptions [S F]

- **Constraints:** client dự đoán chuyển động (phao, dây, cá) để vẽ mượt giữa các bản cập nhật server, nhưng kết quả luôn theo server (Q21). TypeScript cho cả client và server; Phaser 4 (Q52, thay Phaser 3 của Q8); Node.js + Socket.IO; PostgreSQL (Q8). Chỉ desktop (Q3). Chạy local bằng Docker Compose (Q23). Asset CC0 (Q19). Không deadline, làm từng lát mỏng chơi thử được (Q28).
- **Assumptions:** mất trình duyệt là mất tài khoản — người dùng chấp nhận (Q9). Các hệ số tinh chỉnh (khoảng cách quăng theo cần, tốc độ cuốn, tỉ lệ cá hiếm theo mồi, thời gian chờ cá cắn, lực kéo của cá) đặt giá trị ban đầu trong DESIGN và tinh chỉnh khi chơi thử (Q24 — "tinh chỉnh khi chơi thử").

## Sensitive surface [L S F]

auth

Người chơi được nhận diện bằng một token bí mật do server cấp, lưu trong localStorage; ai có token là "người chơi đó". Server chỉ lưu hash. Ngoài ra có hai bề mặt cần bảo vệ: (1) kênh WebSocket nhận input từ client không tin cậy — chống gian lận kết quả câu và xu (Q21); (2) nội dung do người chơi viết (tên, chat) — lọc từ tục, giới hạn độ dài và tần suất. Không có PII (không email, không mật khẩu), không thanh toán. DESIGN phải có bảng STRIDE.

## Open questions [L S F]

| Question | Blocks | Owner |
|----------|--------|-------|
| Giá trị ban đầu của các hệ số tinh chỉnh (xem Constraints & assumptions) | no | DESIGN đề xuất, chủ dự án tinh chỉnh khi chơi thử (Q24) |

## Verification approach [L S F]

- **Automated seam:** (1) mô phỏng câu cá thuần (gồm hiệu ứng mồi FR31 và cần FR32) (state machine, độ căng, chọn cá) test đơn vị với seed ngẫu nhiên cố định; (2) server test tích hợp qua Socket.IO client thật: tạo người chơi, vào phòng, câu, mua, bán, mất kết nối, thông điệp giả; (3) test giao dịch DB (mua/bán đồng thời) trên PostgreSQL thật trong container.
- **Manual:** buổi chơi thử 8 client 15 phút (NFR1, NFR2, NFR4), cảm giác câu "giống thật", kiểm tương phản và luồng bàn phím, thử trên Chrome/Firefox/Edge, thử máy thứ hai trong LAN.
- **Unacceptable waiver:** test thông điệp giả mạo (AC-FR8.2, AC-FR11.1) và test không mất xu khi mua/bán đồng thời (AC-FR16.3, AC-FR19.2) không được bỏ.

## Release considerations [F]

- **Rollout:** không có người dùng ngoài; mỗi lát mỏng được merge khi chơi thử được; chạy local cho bạn bè trong LAN.
- **Rollback:** `git checkout <tag trước>` rồi `docker compose up --build`; migration DB có lệnh down.
- **Docs / support / training:** README: cách chạy, cách chỉnh `config/game.json`, cách chơi (phím Space, R, 1/2/3, C, B, N, Esc, Enter), danh sách nguồn asset CC0.

## Amendments [opt]

| Date | Change | Approved by |
|------|--------|-------------|
| 2026-12-05 | NFR6: bỏ "≤ 5 lần tạo người chơi/phút/IP" (design review R25, Q39) | Project owner (chat) |
| 2026-12-05 | Review vòng 2 (R30–R42): FR33 rời phòng, FR34 thu dây (tách từ FR9), FR31 thứ bậc mồi, BR16 chọn mồi chỉ khi Idle, Saving sống qua disconnect, BR1/BR12 khớp nguyên từ, BR9 ghế Held, lifetime_reached_at, ACs mới (Q43–Q46) | Project owner (chat) |
| 2026-12-05 | Review vòng 4 (R123–R141, Q75–Q80): BR20 lớp phủ không chiếm phím; FR46 nút toàn màn hình; FR47 không phản ứng với cá của mình / người đã rời, số loài theo cấu hình, trạng thái trống; FR49 dáng theo người chơi, Player.look, tắt động tác ở 0 %; ShopRequest; BR18 thông báo muộn không phản ứng; sơ đồ trạng thái thêm 60 s và AFK; Scope và Out of scope; AC-FR46.3–46.5, AC-FR47.4–47.5, AC-FR48.1, AC-FR49.1/49.3/49.4, AC-FR16.6 | Project owner (chat) |
| 2026-12-05 | Giao diện một màn hình và thao tác bàn phím (Q70–Q74): FR46 một màn hình + HUD trên; FR27 câu chỉ bằng bàn phím, chuột cho menu và thẻ; FR47 thẻ người chơi; FR48 sinh vật trong hồ; FR49 dáng người và ghế riêng; FR7/FR9/FR41 cập nhật; SCR3/SCR4/SCR5/SCR7/SCR8, SCR9 mới; AC chuột → Space; AC-FR27.7–27.8, AC-FR46.1–46.2, AC-FR47.1–47.3, AC-FR48.1–48.3, AC-FR49.1–49.2 | Project owner (chat) |
| 2026-12-05 | Review xác nhận vòng 3 (R106–R122, R41, Q65–Q69): FR10 cá thoát sau 60 s; BR11 giữ nút là input, AFK khi đang câu → Idle; FR44 dấu "!" trong SCR8, ngưỡng cảnh báo trong config; FR45 số mặc định; FR24 liệt kê thêm; BR15 mã yêu cầu; BR18 chờ lần thử cuối; SCR7/SCR8 bàn phím; SCR8 lỗi; AC-FR10.4, AC-FR12.7–12.8, AC-FR16.6, AC-FR23.5–23.6, AC-FR27.6, AC-FR35.4, AC-FR44.7–44.8 | Project owner (chat) |
| 2026-12-05 | Review trải nghiệm (R66–R105, Q59–Q64): FR45 vùng xa gần; FR36 số liệu người mới; FR38/FR43 số liệu xác nhận; FR44 tín hiệu tĩnh + im tiếng cá cắn người khác; FR39 cấp cao hơn; BR5 ngoại lệ người mới; BR19 kiểm được; Scope/Interfaces/quyền/màn hình; NFR9 3:1 | Project owner (chat) |
| 2026-12-05 | Research trải nghiệm (`artifacts/research/fishing-web-experience-research.md`, Q52–Q58): Phaser 4; FR36 lần câu đầu chắc chắn; FR37 sổ tay cá; FR38 phản ứng; FR39 mục tiêu kế tiếp; FR40 mồi rút ngắn chờ; FR41–FR43 trợ năng; FR44 tín hiệu đa kênh; BR19; SCR7, SCR8 | Project owner (chat) |
| 2026-12-05 | Review xác nhận (R53–R65, R43): FR35 làn cố định, BR1 tên chặn khi chứa từ tục, BR11 định nghĩa input, FR13 ≤ 200 ms, vượt tần suất bỏ phần thừa, BR18 khoá quăng mọi phòng khi đang lưu, ACs mới (Q47–Q51) | Project owner (chat) |

## Approval [opt]

- **Approved by:** Project owner (chat, `/wf:greenfield`)
- **Date:** 2026-12-05
- **Notes:** Duyệt. Điều kiện: phần thiết kế menu / giao diện frontend phải áp dụng skill `frontend-design` (user: "Phần thiết kế menu, ... liên quan tới frontend thì áp dụng skill frontend-design vào nhé").
- **Amendments approved:** 2026-12-05, Project owner (chat): các bản sửa tới vòng review 4 (FR27, FR36–FR49, BR18–BR20, SCR9), cùng DESIGN và ADR 0001–0003.
