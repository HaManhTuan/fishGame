# Research: Góc nhìn, cảm giác chơi và giữ chân người chơi — fishing-web

- **Slug:** `fishing-web-experience`
- **Date:** `2026-12-05`
- **Mode:** cited (đã xoá các mục chỉ dùng cho discover / evidence; câu hỏi cho người dùng ghi trong `artifacts/research/fishing-web.md` Q&A log)
- **Question:** `Làm sao để cảnh phòng câu 8 người (2D, trình duyệt, giống thật) trực quan, có chiều sâu, "đã tay" ở từng pha câu và giữ chân người chơi ngay từ phút đầu, mà vẫn dễ tiếp cận và chạy được trên GPU tích hợp?`

Thực hiện bởi 3 agent research song song (cảm giác chơi; camera & hiển thị; onboarding & giữ chân), tổng hợp ở đây. **F** = nguồn nói trực tiếp; **I** = suy luận của chúng ta cho game này. Một số trang không tải được (XAG 117, PMC Jain 2015, PC Gamer, Kotaku, cột Sakurai): các điểm từ những trang đó chỉ lấy qua đoạn trích tìm kiếm và được đánh dấu.

## Sources

| Source | Date seen | Taken | Fact or inference |
|--------|-----------|-------|-------------------|
| Jonasson & Purho, "Juice It or Lose It", GDC Europe 2012 — https://gdcvault.com/play/1016487/Juice-It-or-Lose | 2026-12-05 | lớp tween, hạt, rung, âm thanh | fact |
| Folmer Kelly, "Don't Juice It or Lose It", GDCE 2014 — https://gdcvault.com/play/1020861/Don-t-Juice-It-or | 2026-12-05 | phản biện: hiệu ứng phải hợp ngữ cảnh | fact |
| Game Developer, Vlambeer / Nijman, 2014-01-02 — https://gamedeveloper.com/design/vlambeer-co-founder-shares-advice-on-building-better-action-games | 2026-12-05 | rung ngược hướng tác động | fact |
| Eiserloh, GDC 2016 "Juicing your cameras" — https://gdcvault.com/play/1023146 ; Bevy 0.17.3 example — https://docs.rs/bevy/0.17.3/src/2d_screen_shake/2d_screen_shake.rs.html | 2026-12-05 | rung theo "trauma" + Perlin; số liệu mẫu | fact (code) / inference (talk) |
| Lovato, Game Developer, 2015-04-01 — https://gamedeveloper.com/design/squeezing-more-juice-out-of-your-game-design- | 2026-12-05 | easing, hit-stop, mọi tương tác có âm | fact |
| Game Developer, 12 principles of animation — https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games | 2026-12-05 | anticipation / báo trước | fact (ý kiến tác giả) |
| Aversa, taxonomy of fishing mini-games, 2018 — https://davideaversa.it/blog/game-design-taxonomy-fishing-mini-games/ (bản Game Developer 2018-04-05) | 2026-12-05 | 3 pha: thư thái / bất ngờ / phấn khích; phổ arcade ↔ chân thật | fact |
| Practice Flip devlog, 2025-04-22 — https://practiceflip.substack.com/p/exploring-fish-catching-mechanics | 2026-12-05 | chi tiết chuyển động phao, dây | fact (ý kiến) |
| Kaiju Fishing devlog, 2021-02 — https://mutantstudios.itch.io/kaiju-fishing/devlog/220700/youuuuure-out | 2026-12-05 | độ căng rõ ràng, phạt dễ hiểu | fact |
| Barone interview, 2025-05-09 — https://thegww.com/interview-with-eric-barone-sees-the-creator-admit-his-fishing-mini-game-starts-too-hard/ | 2026-12-05 | câu cá "bắt đầu quá khó" | fact (thuật lại) |
| Heikkilä et al., systematic review game audio — https://jyx.jyu.fi/bitstreams/d94aa2c8-af44-4ba3-a530-181f6dd744b0/download | 2026-12-05 | âm thanh là kênh phản hồi/cảnh báo | fact |
| Shelton & Kumar 2010 — https://coachsci.sdsu.edu/csa/vol191/shelton.htm ; Jain 2015 — https://pmc.ncbi.nlm.nih.gov/articles/PMC4456887 | 2026-12-05 | phản xạ âm ~284 ms < hình ~331 ms | fact (Jain qua trích) |
| Game Accessibility Guidelines full list — https://gameaccessibilityguidelines.com/full-list/ ; camera — https://gameaccessibilityguidelines.com/?p=3296 | 2026-12-05 | không chỉ âm; không bắt buộc canh giờ chính xác; tránh giữ nút; tắt rung/camera tự chạy | fact |
| Xbox Accessibility Guideline 117 — https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117 | 2026-12-05 | thanh trượt rung 0–100 %, tắt camera tự động | fact (qua trích tìm kiếm) |
| MDN prefers-reduced-motion — https://developer.mozilla.org/en-US/docs/Web/CSS/@media/prefers-reduced-motion | 2026-12-05 | zoom/pan lớn là tác nhân tiền đình | fact |
| Rhythm Quest devlog 10, 2021-08 — https://ddrkirby.com/rhythm-quest/devlog/10.html | 2026-12-05 | hiệu chỉnh độ trễ âm/hình | fact |
| LibreTexts atmospheric perspective — https://human.libretexts.org/Courses/Coalinga_College/Drawing_Perspectives/05:_Atmospheric_Perspective/5.03:_Visual_Characteristics_of_Atmospheric_Perspective ; Eclectic Light 2015-04-23 | 2026-12-05 | xa = giảm tương phản, bão hoà, ám xanh; không làm mờ | fact |
| freegamesprites, depth tricks — https://freegamesprites.com/de/news/pixel-art-scene-depth-composition-tricks | 2026-12-05 | cần ≥ 3 tín hiệu chiều sâu | fact (thứ cấp) |
| Photography horizon placement — https://www.dummies.com/photography/digital-photography/shooting/place-the-horizon-line-in-your-landscape-photo/ | 2026-12-05 | chân trời cao → tiền cảnh quan trọng | fact |
| Klimek 2024-02-26 — https://marcinklimek.github.io/posts/2024-02-26-water-surface-shader-for-2d-pixel-art-games ; gamedevserj 2D water shader | 2026-12-05 | nước 2D = phản chiếu + lệch bằng noise | fact |
| Phaser FX concepts — https://docs.phaser.io/phaser/concepts/fx ; Displacement 3.60 | 2026-12-05 | FX chỉ WebGL; blur/bloom đắt | fact |
| Phaser 3 vs 4, 2026-05-13 — https://phaser.io/news/2026/05/phaser-3-vs-phaser-4 ; Filter system 2026-05-08 ; migration guide 4.2.1 | 2026-12-05 | Phaser 4.0.0 ngày 2026-04-10; dự án mới không nên bắt đầu bằng Phaser 3 | fact |
| Phaser Rope / Graphics 3.88.2 docs | 2026-12-05 | Rope cho dây có texture; bake Graphics tĩnh | fact |
| Angstadt 2016, reducing visual confusion — https://icewyrmgames.github.io/research/reducing-visual-confusion-in-your-game | 2026-12-05 | tương phản tạo chú ý; kiểm ảnh xám | fact |
| Riot, Clarity in League, 2021-03-12 — https://www.leagueoflegends.com/en-au/news/dev/clarity-in-league/ | 2026-12-05 | thứ bậc thị giác, giảm nhiễu | fact |
| Game Developer, color as identity (Push Me Pull You), 2016-08-12 | 2026-12-05 | mỗi người một màu gọi tên được, gắn vị trí màn hình | fact |
| MDN WebGL best practices — https://developer.mozilla.org/en-US/docs/Web/API/WebGL_API/WebGL_best_practices ; Godot GPU optimization | 2026-12-05 | fragment đắt; back buffer nhỏ; preset chất lượng; atlas | fact |
| Andersen et al., CHI 2012 — https://grail.cs.washington.edu/projects/game-abtesting/chi2012/ | 2026-12-05 | tutorial không giúp game đơn giản (n > 45 000) | fact (peer-reviewed) |
| Roblox onboarding docs ; Unity FTUE tips | 2026-12-05 | vào phần vui nhanh | fact (hướng dẫn hãng) |
| Microsoft Research CHI PLAY 2014, first hour | 2026-12-05 | giờ đầu là "thử việc" | fact |
| deltaDNA 2014 / GameAnalytics 2024 benchmarks | 2026-12-05 | bỏ game sau phiên đầu tệ; D1 22.9 % (mobile) | fact (chỉ để định hướng) |
| Hopson 2012 — https://gamedeveloper.com/design/10-years-of-behavioral-game-design-with-bungie-s-research-boss | 2026-12-05 | phần thưởng chỉ chính đáng khi làm game vui hơn | fact |
| Zagal, Björk & Lewis, FDG 2013 — https://research.chalmers.se/en/publication/177148 ; Deterding et al., DiGRA 2020 | 2026-12-05 | dark patterns; phản biện khái niệm | fact |
| Game Informer 2019-05-18 rarity colors ; N3TWORK card reveal UX | 2026-12-05 | màu theo độ hiếm; màu + chuyển động | fact |
| Quantic Foundry Gamer Motivation Model 2019 | 2026-12-05 | Completion ổn định theo tuổi; Social = Competition + Community | fact |
| Ducheneaut, Yee et al., CHI 2006 "Alone Together" | 2026-12-05 | khán giả, hiện diện xã hội, cảnh tượng | fact (qua tóm tắt thứ cấp) |
| Reviews realistic vs arcade fishing (TrustedReviews, PC Gamer, MonsterVine, PC Invasion, Game Revolution) | 2026-12-05 | sim quá chậm vs arcade thiếu căng | inference (từ review; có mâu thuẫn) |

## Cited findings

### A. Góc nhìn, chiều sâu, nước

| Finding | Source | Fact or inference |
|---------|--------|-------------------|
| Phối cảnh khí quyển: vật ở xa giảm tương phản, giảm bão hoà, ám về màu trời; không phải làm mờ. | LibreTexts; Eclectic Light 2015 | fact |
| Cần ít nhất 3 tín hiệu chiều sâu cùng lúc (tỉ lệ, độ cao trên màn, mù xa, che khuất). | freegamesprites | fact (thứ cấp) |
| Parallax chỉ thấy khi camera di chuyển; camera cố định phải dựa vào tỉ lệ, vị trí dọc, mù xa và lớp trôi chậm (mây, sương). | Berlinger (Game Developer) + suy luận | fact / inference |
| Chân trời cao (~1/4–1/3 trên) dồn trọng tâm vào tiền cảnh — ở đây là mặt hồ nơi mọi thứ xảy ra. | Dummies; Luminous Landscape | fact → inference cho game |
| Nước 2D thuyết phục = phản chiếu cảnh phía trên qua mép nước + lệch toạ độ bằng noise chạy theo thời gian, trong một shader. | Klimek 2024; gamedevserj | fact |
| Phaser 4.0.0 phát hành 2026-04-10, thay pipeline bằng render node và gộp FX/mask thành Filter cho mọi object/camera; Phaser khuyên dự án mới không bắt đầu với Phaser 3. | phaser.io news 2026-05-13, 2026-05-08; migration guide 4.2.1 | fact |
| FX/Filter chỉ chạy WebGL; blur/bloom nhiều bước tăng chi phí rất nhanh; mỗi post-FX camera thêm một lượt toàn màn hình. | Phaser FX concepts; MDN | fact |
| Fragment shader là chi phí chính; render nhỏ rồi phóng to và preset chất lượng là cách phổ biến; kiểm fill-rate bằng cách thu nhỏ cửa sổ. | MDN WebGL best practices; Godot docs | fact |

### B. 8 người, làm nổi bật mình

| Finding | Source | Fact or inference |
|---------|--------|-------------------|
| "Nếu mọi thứ đều gây chú ý thì không gì gây chú ý": nền tương phản thấp, phần chơi tương phản cao; kiểm bằng ảnh xám. | Angstadt 2016; Riot 2021 | fact |
| Mỗi người một màu có tên gọi được, xuyên suốt UI và vị trí, giúp người chơi gắn mình với một phần màn hình. | Push Me Pull You deep dive 2016 | fact |
| Làn cố định của ta cho cùng loại "neo không gian" mà Push Me Pull You có từ cạnh màn hình. | suy luận | inference |
| Chỉ giảm độ mờ (opacity 75 %) không đủ tạo thứ bậc; nên giảm bão hoà + tương phản cho người khác, giữ đậm và viền cho mình. | Angstadt; Riot | inference từ fact |

### C. Camera và chuyển động

| Finding | Source | Fact or inference |
|---------|--------|-------------------|
| Rung và camera tự di chuyển phải tắt được; ví dụ thanh trượt 0–100 %. | XAG 117 (trích); GAG camera | fact |
| Zoom/pan vật lớn có thể gây khó chịu tiền đình; `prefers-reduced-motion: reduce` là tín hiệu giảm chuyển động không cần thiết. | MDN | fact |
| Màn chung 8 người: zoom vào cá của mình cắt mất 7 làn khác và tạo chuyển động người khác không gây ra → camera cố định, nhấn mạnh trong làn của mình. | suy luận từ GAG/MDN | inference |
| Rung kiểu "trauma": độ rung = trauma², Perlin noise; mẫu Bevy: tối đa 20 px, 10°, giảm 0.5/s. | Eiserloh 2016; Bevy 0.17.3 | fact (code) |

### D. Cảm giác từng pha câu

| Finding | Source | Fact or inference |
|---------|--------|-------------------|
| Ba pha cảm xúc: chờ = thư thái, cắn = bất ngờ, kéo = phấn khích; mỗi lần cắn là "một sự kiện canh giờ". | Aversa 2018 | fact |
| Juice = tween, hạt, rung, âm thanh xếp lớp; nhưng hiệu ứng lạc ngữ cảnh ("bụi nơi không có bụi") phá nhập vai → với game giống thật, hiệu ứng phải có lý do vật lý. | Jonasson & Purho 2012; Kelly 2014 (mâu thuẫn có chủ đích) | fact |
| Báo trước (anticipation) dài hơn cho sự kiện người chơi phải phản ứng. | 12 principles | fact |
| Easing khi xuất hiện; hit-stop là "giữ dáng" lúc va chạm; mọi tương tác cần một âm rõ. | Lovato 2015 | fact |
| Hit-stop 2–3 khung cho nhẹ, 4–8 khung (60–120 ms) cho nặng; > ~20 khung trông như lỗi. | hướng dẫn cộng đồng | inference (thực hành) |
| Độ căng phải "rõ ràng, dễ quản lý, nhưng phạt nếu cố ủi"; khác biệt tốc độ cuốn vs nhả phải rõ; hiển thị "máu dây" làm phạt dễ hiểu. | Kaiju Fishing 2021 | fact |
| Chi tiết chuyển động nhỏ (dây phao, nhún nhẹ khi đứng yên, trôi khi cuốn) đóng góp nhiều vào cảm giác. | Practice Flip 2025 | fact (ý kiến) |
| Cong cần, màu dây, rung tay cầm là quy ước thể loại, không tìm được nguồn thiết kế có thẩm quyền. | — | inference |

### E. Âm thanh và khả năng tiếp cận

| Finding | Source | Fact or inference |
|---------|--------|-------------------|
| Phản xạ với âm nhanh hơn hình (~284 ms vs ~331 ms; Jain 2015 n=120, p<0.001). | Shelton & Kumar 2010; Jain 2015 | fact |
| Âm thanh là kênh cảnh báo chính; bằng chứng về tác động cảm xúc còn sơ bộ. | Heikkilä et al. | fact |
| Không truyền thông tin cốt lõi chỉ bằng âm; không bắt buộc canh giờ chính xác; tránh bắt giữ nút; tránh bấm liên tục. | GAG | fact |
| Đo và cho hiệu chỉnh độ trễ âm/hình riêng với độ trễ input. | Rhythm Quest devlog 2021 | fact |
| Cửa sổ giật 900 ms rộng gấp ~3 lần thời gian phản xạ đơn — đủ rộng cho đa số; vẫn nên có tuỳ chọn nới / tự giật. | suy từ Shelton/Jain + GAG | inference |

### F. Ấn tượng ban đầu và giữ chân

| Finding | Source | Fact or inference |
|---------|--------|-------------------|
| Tutorial tăng thời gian chơi tới 29 % ở game phức tạp, không có tác dụng đáng kể ở game đơn giản. | Andersen et al. CHI 2012 | fact |
| "Vào phần vui nhanh", tương tác đầu tiên nên là cơ chế hấp dẫn nhất. | Roblox docs; Unity FTUE | fact (hướng dẫn hãng) |
| 60–80 % người chơi bỏ hẳn sau phiên đầu đáng thất vọng (mobile F2P 2014, không công bố phương pháp). | deltaDNA 2014 | fact, số chưa kiểm chứng — chỉ định hướng |
| Người làm Stardew thừa nhận câu cá "bắt đầu quá khó", nên dễ trước khó sau. | Barone 2025 | fact (thuật lại) |
| Chờ ngắn và đồ tốt rút ngắn chờ được dùng để chống nhàm. | Stardew wiki; itch.io anecdote | fact (cộng đồng) |
| Màu theo độ hiếm (phổ biến từ Diablo 1996); xây dựng kỳ vọng trước khi lộ; ghép màu với chuyển động vì người khác nhau thấy màu khác nhau. | Game Informer 2019; PC Gamer; N3TWORK | fact |
| Completion (sưu tầm đủ) là động lực ổn định nhất theo tuổi, luôn trong top 3. | Quantic Foundry 2019 | fact |
| Chơi "một mình giữa đám đông": khán giả, hiện diện và cảnh tượng là sức hút. | Ducheneaut et al. 2006 | fact (qua tóm tắt) |
| Phần thưởng biến thiên chỉ chính đáng khi làm game vui hơn; tránh dark patterns (cày, FOMO, chờ độn). | Hopson 2012; Zagal 2013 (Deterding 2020 phản biện độ thô của khái niệm) | fact |
| Không có dữ liệu công bố về độ dài phiên game web/LAN, hiệu quả sổ sưu tầm lên giữ chân, hay nhịp câu cá trong nghiên cứu bình duyệt. | — | open unknown |

### Mâu thuẫn giữa nguồn

- Juice nhiều (Jonasson & Purho) vs juice có ngữ cảnh (Kelly): chọn **juice có lý do vật lý** vì game hướng "giống thật".
- Sim chân thật "chậm như cày" vs "thư giãn"; arcade "thiếu căng": chọn **giữa phổ** — chờ ngắn, cắn bất ngờ, kéo có phạt rõ (Aversa).
- Số liệu bỏ game là mobile F2P cũ: chỉ dùng làm hướng, không làm ngưỡng.

- **Recommendation:**
  1. **Camera cố định**, góc sau lưng 3/4, chân trời cao (y ≈ 170–200 / 720). Nhấn mạnh trong làn của mình thay vì zoom. Mọi rung/chuyển động có thanh trượt và theo `prefers-reduced-motion`.
  2. **≥ 3 tín hiệu chiều sâu** + 3–4 lớp trôi chậm; phối cảnh khí quyển cho phao và dải nước xa; **một** shader nước (phản chiếu + noise), gợn nước bằng pool sprite vòng tròn.
  3. **Thứ bậc 8 người:** mình = bão hoà đầy đủ + viền sáng; người khác = giảm bão hoà và tương phản; mỗi người một màu gọi tên được trên đầu phao, bảng tên, vạch làn.
  4. **Mỗi pha câu một cảm xúc**, mọi tín hiệu quan trọng ≥ 2 kênh (hình + âm), không chỉ màu: quăng có lấy đà + đường bay ease + bắn nước; chờ có nhún phao và rỉa mồi giả; cắn = âm "tõm" + phao chìm + vòng gợn (+ "!" tuỳ chọn); giật trúng = hit-stop 50–80 ms + rung nhỏ; kéo = một giá trị độ căng điều khiển cong cần, màu dây, tiếng kẽo kẹt; > 85 % thêm rung và nhịp nhanh; cá lên bờ = cá vọt khỏi nước, thẻ kết quả đếm cân nặng, màu/âm theo độ hiếm.
  5. **Không tutorial**: một gợi ý "Giữ để quăng" biến mất sau lần đầu; **lần câu đầu tiên dễ và chắc chắn** (chờ ngắn cố định, cá thường không thoát).
  6. **Giữ chân có đạo đức:** sổ tay cá (bóng đen tới khi câu được, kỷ lục cá nhân), mục tiêu kế tiếp sau lần bán đầu, phản ứng nhanh với cá của người khác; tỉ lệ cố định, không chờ độn, không phạt khi rời.
  7. **Tiếp cận:** nới cửa sổ giật / tự giật, chế độ bấm-bật thay giữ để cuốn, thanh trượt rung.
  8. **Stack:** cân nhắc **Phaser 4** thay Phaser 3 trước khi viết code (cần người dùng quyết; ảnh hưởng Q8).
- **Open unknowns:** độ dài phiên phù hợp cho buổi chơi LAN; hiệu quả thực của sổ tay cá lên việc quay lại; ngưỡng hit-stop/rung "đúng" cho tông giống thật (chỉ có thực hành cộng đồng) — cần đo trong buổi chơi thử.
