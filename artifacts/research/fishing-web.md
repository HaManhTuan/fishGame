# Research: Fishing web — câu cá online giống thật

- **Slug:** `fishing-web`
- **Date:** `2026-12-05`
- **Mode:** discover
- **Question:** `Web câu cá giống ngoài đời thực cho người trẻ cần những gì cho bản MVP?`

Mode kept: discover (Q&A log). Cited / Evidence sections removed.

## Profile

`full` — đây là một sản phẩm mới (nhiều màn hình, realtime nhiều người, tài khoản, cửa hàng đồ ảo), cần DESIGN có STRIDE.

## Sources

| Source | Date seen | Taken | Fact or inference |
|--------|-----------|-------|-------------------|
| chat `/wf:greenfield` | 2026-12-05 | Ý tưởng: người trẻ thích câu cá → web câu cá giống thật để user vào câu | fact |
| AskUserQuestion round 1 | 2026-12-05 | Q1–Q4 | fact |

## Spec snapshot

- Web game câu cá 2D (Phaser 3, desktop), cảm giác thật ở cơ chế quăng → phao → giật → kéo căng dây.
- Realtime: tối đa 8 người/phòng, nhiều phòng cùng một bản đồ hồ; "Câu ngay" + danh sách phòng; thấy nhau câu, chat, thông báo cá hiếm.
- Chơi khách bằng tên duy nhất 3–16 ký tự; server lưu xu/đồ theo token localStorage.
- Server-authoritative (Node.js + Socket.IO + PostgreSQL): server quyết cá, độ căng, đứt dây, xu.
- Kinh tế xu: 100 xu đầu, giỏ 20 con, cửa hàng cần/dây/mồi 3 cấp, giá bán = giá loài × kg; tất cả số trong file cấu hình.
- 1 hồ, 8 loài cá VN; bảng xếp hạng top 20 (cá nặng nhất theo loài, tổng xu).
- Mất kết nối giữ chỗ 30s; AFK 5 phút ra sảnh.
- Thành công: 8 người/phòng ≥55 FPS, trễ <150 ms, 15 phút không mất dữ liệu.
- Chạy local bằng Docker Compose; không mobile, không tiền thật, không cloud.

## Confirmed

- Đồ họa 2D đẹp, cảm giác thật nằm ở cơ chế vật lý (Q1).
- Nhiều người cùng một hồ, realtime (Q2).
- Chỉ chơi trên máy tính (Q3).
- Làm cho vui / để học, nhưng phải ra bản chơi được, mượt, có bán đồ câu ảo (Q4).
- Đồ ảo mua bằng xu trong game, không tiền thật (Q5).
- Chơi khách, chỉ nhập tên — không email/mật khẩu (Q6).
- Tối đa 8 người / hồ (Q7).
- Stack: TypeScript, Phaser 3 client, Node.js + Socket.IO server, PostgreSQL (Q8).
- Khách: server lưu xu/đồ, nhận diện bằng token localStorage; mất trình duyệt là mất tài khoản (Q9).
- Tên duy nhất 3–16 ký tự, lọc từ tục (Q10).
- Vòng câu: quăng (lực) → chờ phao → giật đúng lúc → kéo với thanh độ căng, đứt dây nếu vượt ngưỡng (Q11).
- 1 hồ, ~8 loài cá nước ngọt VN, có độ hiếm/cân nặng/giá (Q12).
- Cửa hàng: cần, dây, mồi (tiêu hao), mỗi loại 3 cấp (Q13).
- Thấy nhau câu, chat chữ trong phòng, thông báo cá hiếm cho cả hồ (Q14).
- Bảng xếp hạng top 20: cá nặng nhất theo loài + tổng xu (Q15).
- Thành công: 8 người/hồ, ≥55 FPS, trễ <150 ms, 15 phút không mất dữ liệu (Q16).
- Vào phòng: "Câu ngay" (phòng còn chỗ đông nhất) + danh sách phòng (Q17).
- Cá câu được vào giỏ có sức chứa, bán ở cửa hàng (Q18).
- Asset CC0 (Kenney/OpenGameArt) + vector bằng code (Q19).
- Mất kết nối: giữ chỗ 30s; trận kéo dở huỷ, mồi mất; dữ liệu đã lưu không mất (Q20).
- Server-authoritative: server quyết cá, độ căng, xu; client chỉ gửi input (Q21).
- Chat ≤200 ký tự, 1 tin/s, lọc tục, không lưu lịch sử (Q22).
- Chạy local bằng Docker Compose, LAN; cloud để sau (Q23).
- Kinh tế: 100 xu đầu, giỏ 20, bảng giá Q24, nằm trong file cấu hình (Q24).
- 8 loài cá theo bảng Q25; hiếm & huyền thoại thông báo cả hồ (Q25).
- Ngoài phạm vi: mobile, tiền thật, tài khoản email/Google/khôi phục, thời tiết, nhiệm vụ, bạn bè, giao dịch, admin, cloud (Q26).
- AFK 5 phút → ra sảnh, cảnh báo phút 4 (Q27).
- Không deadline; tracer-bullet slices (Q28).
- Giỏ đầy → khoá quăng, nhắc bán (Q29).
- Cửa hàng mở ở sảnh và trong hồ khi dây đã thu (Q30).
- Tab mới thắng, tab cũ bị ngắt (Q31).
- Accessibility cơ bản: tương phản 4.5:1, bàn phím cho menu, Space khi câu, tắt tiếng (Q32).

## Assumptions

- _(chưa có — không tự giả định)_

## Ambiguities

| Item | Status | Resolution |
|------|--------|------------|
| Đồ ảo mua bằng tiền thật hay tiền trong game | closed | Xu trong game (Q5) |
| Tài khoản / đăng nhập | closed | Khách, nhập tên (Q6) |
| Số người tối đa một hồ | closed | 8 (Q7) |
| Stack | closed | Phaser + Node/Socket.IO + PostgreSQL (Q8) |
| Khách lưu tiến độ ở đâu | closed | Server + token localStorage (Q9) |

## Q&A log

### Q1. Web câu cá: muốn đồ họa "giống thật" ở mức nào cho bản MVP đầu tiên? (2D đẹp vật lý thật / 3D góc nhìn người câu / 2.5D)

**A:** 2D đẹp, vật lý thật (Recommended).

### Q2. Người chơi có câu cùng nhau không, hay mỗi người câu riêng? (riêng + leaderboard / nhiều người cùng hồ realtime / offline)

**A:** Nhiều người cùng một hồ realtime.

### Q3. Người chơi chủ yếu vào bằng thiết bị nào?

**A:** Hoàn toàn trên máy tính (user typed: "hoàn toàn trên máy tính").

### Q4. Mục tiêu của dự án này là gì? (MVP thử thị trường / thương mại / cá nhân-học tập)

**A:** Làm cho vui, để học nhưng phải ra bản chơi được, chơi mượt mà và có bán đồ câu ảo (user typed).

### Q5. "Bán đồ câu ảo": người chơi mua đồ bằng gì? (xu trong game / tiền thật / cả hai)

**A:** Xu trong game (Recommended).

### Q6. Người chơi vào game bằng cách nào? (email+mật khẩu / Google / chơi khách chỉ nhập tên)

**A:** Chơi khách, chỉ nhập tên.

### Q7. Một hồ câu realtime chứa tối đa bao nhiêu người? (8 / 20 / 4)

**A:** 8 người / hồ (Recommended).

### Q8. Stack? (TS full Phaser + Node/Socket.IO / PixiJS + Colyseus / tuỳ)

**A:** TypeScript full: Phaser + Node/Socket.IO (Recommended).

### Q9. Chơi khách: xu và đồ câu được giữ thế nào? (server + token trình duyệt / server + mã khôi phục / không lưu)

**A:** Server lưu, nhận diện bằng token trên trình duyệt (Recommended). Xoá trình duyệt / đổi máy là mất tài khoản — user chấp nhận.

### Q10. Tên người chơi có phải duy nhất không? (duy nhất 3–16 ký tự / cho trùng + #1234)

**A:** Duy nhất, 3–16 ký tự (Recommended), có lọc từ tục cơ bản.

### Q11. Cơ chế câu một con cá trong MVP? (quăng→chờ phao→giật→kéo căng dây / + độ sâu & mồi theo loài / chỉ bấm đúng lúc)

**A:** Quăng → chờ phao → giật → kéo căng dây (Recommended): giữ chuột lấy lực quăng; phao nhúng thì click giật đúng lúc; cá vùng vẫy, giữ chuột để cuốn, không để thanh độ căng vượt ngưỡng kẻo đứt dây.

### Q12. MVP có bao nhiêu hồ và loài cá? (1 hồ ~8 loài / 3 hồ ~15 loài)

**A:** 1 hồ, ~8 loài cá (Recommended): hồ nước ngọt kiểu Việt Nam, mỗi loài có độ hiếm, cân nặng, giá bán; nhiều phòng dùng chung bản đồ hồ.

### Q13. Cửa hàng đồ câu ảo bán những gì? (cần+dây+mồi / chỉ cần / + đồ trang trí)

**A:** Cần + dây + mồi (Recommended). Cần: tăng lực quăng xa & tốc độ cuốn. Dây: tăng ngưỡng đứt. Mồi: tiêu hao, tăng tỉ lệ cá hiếm. Mỗi loại 3 cấp.

### Q14. Trong hồ realtime, người chơi thấy và tương tác thế nào? (thấy nhau + chat + thông báo cá to / không chat / tranh cá chung)

**A:** Thấy nhau câu + chat + thông báo cá to (Recommended): thấy nhân vật, dây, phao người khác; chat chữ trong phòng; câu được cá hiếm thì cả hồ nhận thông báo.

### Q15. Có bảng xếp hạng không? (cá nặng nhất theo loài + tổng xu / theo tuần / không)

**A:** Có: cá nặng nhất theo loài + tổng xu (Recommended), top 20 toàn server, cập nhật khi câu được cá.

### Q16. Thế nào là MVP thành công?

**A:** 8 người cùng hồ ≥ 55 FPS, trễ < 150 ms (Recommended): 8 người cùng câu 15 phút không giật, không mất xu/đồ, vòng câu→bán→mua chạy trọn.

### Q17. Người chơi vào hồ nào khi có nhiều phòng? (tự ghép + danh sách phòng / chỉ tự ghép / phòng riêng mã mời)

**A:** Tự ghép + danh sách phòng (Recommended): nút "Câu ngay" vào phòng còn chỗ đông nhất; hoặc chọn phòng trong danh sách (Hồ #1 — 5/8).

### Q18. Câu được cá xong thì sao? (vào giỏ, bán ở cửa hàng / tự đổi xu / thả hoặc giữ)

**A:** Vào giỏ cá, bán ở cửa hàng (Recommended): giỏ có sức chứa tối đa; bán từng con hoặc bán hết.

### Q19. Hình ảnh / âm thanh lấy từ đâu? (CC0 + vẽ đơn giản / user tự vẽ / toàn bộ bằng code)

**A:** Asset miễn phí CC0 + vẽ đơn giản (Recommended): Kenney / OpenGameArt CC0 và vector vẽ bằng code.

### Q20. Đang kéo cá mà mất mạng / đóng tab thì sao? (giữ chỗ 30s / cá thoát ngay)

**A:** Giữ chỗ 30 giây, quá thì mất con cá (Recommended): vào lại trong 30s thì về đúng chỗ ngồi; trận kéo dở bị huỷ (cá thoát), mồi đã dùng mất; xu/đồ đã lưu không bao giờ mất.

### Q21. Chống gian lận: ai quyết định cá cắn, loài, cân nặng, dây đứt? (server quyết / client tự tính)

**A:** Server quyết định, client chỉ gửi thao tác (Recommended): client gửi lực quăng, lúc giật, giữ/nhả cuốn; server tính cá và độ căng, cộng xu; client vẽ mượt bằng dự đoán.

### Q22. Luật chat trong phòng? (≤200 ký tự, 1 tin/giây, lọc từ tục, không lưu lịch sử / lưu 50 tin)

**A:** ≤ 200 ký tự, 1 tin/giây, lọc từ tục (thay bằng ***), không lưu lịch sử (Recommended).

### Q23. Chạy game ở đâu? (local + Docker Compose / cloud miễn phí / VPS)

**A:** Chạy local + Docker Compose (Recommended): `docker compose up` (Postgres + server + client); bạn bè cùng LAN vào được; cloud để sau.

### Q24. Kinh tế: xu khởi đầu 100; giỏ 20 con; Cần 1/2/3 = miễn phí/600/2500; Dây 1/2/3 = miễn phí/400/1800 (đứt ở 3/6/12 kg); mồi cơ bản miễn phí vô hạn, mồi thường 20 xu/10 lần, mồi xịn 80 xu/10 lần; giá bán = giá loài × kg.

**A:** Chấp nhận, tinh chỉnh khi chơi thử (Recommended): số nằm trong file cấu hình.

### Q25. 8 loài cá đề xuất: Rô phi (thường, 0.2–1.5kg, 10/kg) · Diếc (thường, 0.1–0.8kg, 12) · Mè (thường, 0.5–3kg, 8) · Chép (khá, 0.5–5kg, 20) · Trê (khá, 0.3–2.5kg, 25) · Lóc (hiếm, 0.5–4kg, 40) · Trắm cỏ (hiếm, 2–10kg, 30) · Lăng (huyền thoại, 3–15kg, 80). Hiếm & huyền thoại → thông báo cả hồ.

**A:** Chấp nhận (Recommended). Số nằm trong file cấu hình.

### Q26. Những thứ nào KHÔNG làm trong MVP? (multi-select)

**A:** Tất cả: Mobile / cảm ứng; Tiền thật / thanh toán; Tài khoản email/Google, khôi phục tài khoản; Thời tiết/ngày đêm, nhiệm vụ, bạn bè, giao dịch giữa người chơi, admin panel, cloud deploy.

### Q27. Người chơi AFK chiếm chỗ trong hồ? (5 phút → ra sảnh / không đá)

**A:** Không thao tác 5 phút → mời ra sảnh (Recommended): cảnh báo ở phút 4, phút 5 tự ra sảnh.

### Q28. Có hạn thời gian không?

**A:** Không gấp, làm từng lát mỏng (Recommended): mỗi ticket chơi thử được ngay.

### Q29. Giỏ cá đã đầy 20 con thì sao? (không cho quăng, nhắc đi bán / cho câu rồi thả hoặc đổi)

**A:** Không cho quăng, nhắc đi bán (Recommended): nút quăng khoá, hiện "Giỏ đầy — vào cửa hàng bán cá"; không bao giờ mất cá đã kéo lên.

### Q30. Cửa hàng (mua/bán/trang bị) mở ở đâu? (sảnh + trong hồ khi không câu / chỉ sảnh)

**A:** Ở sảnh và ngay trong hồ khi không đang câu (Recommended): nút trên HUD, chỉ bấm được khi dây đã thu về; vẫn giữ chỗ ngồi.

### Q31. Cùng người chơi mở tab thứ hai? (tab mới thắng / chặn tab mới)

**A:** Tab mới thắng, tab cũ bị ngắt (Recommended): tab cũ hiện "Bạn đã mở game ở nơi khác".

### Q32. Accessibility cho MVP? (cơ bản / không)

**A:** Cơ bản (Recommended): chữ/HUD tương phản ≥ 4.5:1, màn tên/sảnh/cửa hàng thao tác Tab/Enter được, phím Space thay chuột khi câu, nút tắt/mở âm thanh.

### Q33. (review R1) Thông báo cá hiếm/huyền thoại gửi cho ai? (chỉ cùng phòng ≤8 / mọi phòng)

**A:** Chỉ người cùng phòng (≤8) (Recommended). Thuật ngữ: "bản đồ hồ" = map chung duy nhất; "phòng" = một phiên ≤8 người trên map đó.

### Q34. (review R2) Bảng xếp hạng "Tổng xu" tính theo gì? (tổng xu từng kiếm / xu đang có)

**A:** Tổng xu từng kiếm được (Recommended): cộng dồn mọi xu bán cá; mua đồ không làm tụt hạng; cập nhật mỗi lần bán cá.

### Q35. (review R3) Thông báo cá hiếm, bảng xếp hạng, đá AFK có bắt buộc trong MVP? (Must / Should)

**A:** Bắt buộc cả ba (Must).

### Q36. (review R6, R7) Xác nhận luật và ngưỡng đề xuất: tên chỉ chữ (có dấu), số, _; so trùng không phân biệt hoa thường · giá bán làm tròn xuống · "Câu ngay" hoà → phòng cũ hơn; phòng trống bị xoá · bảng theo loài mỗi người một dòng, hoà → ai đạt trước · đứt dây không mất dây (chỉ mất mồi) · người mới đang câu ≤30s · 32 kết nối <70% CPU · 20 thao tác/s, 5 lần tạo tên/phút/IP · Chrome/Firefox/Edge, màn ≥1280×720 · docker compose lần đầu ≤5 phút · máy tham chiếu laptop 4 nhân, 8GB RAM, GPU tích hợp.

**A:** Chấp nhận tất cả (Recommended).

### Q37. (review R11) Cá đã kéo lên nhưng DB lỗi chưa lưu được? (thử lưu lại 30s / báo lỗi ngay)

**A:** Server thử lưu lại trong 30s, giữ cá chờ (Recommended): người chơi thấy "Đang lưu cá…", chưa quăng được; lưu được thì cá vào giỏ; quá 30s vẫn lỗi thì báo "Lỗi máy chủ, cá chưa được lưu" và cá mất — không bao giờ lưu nửa vời.

### Q38. (review R8) Mở tab thứ hai khi tab cũ đang ngồi trong phòng: tab mới vào đâu? (tiếp quản chỗ ngồi / về sảnh)

**A:** Tab mới tiếp quản đúng chỗ ngồi (Recommended): như kết nối lại; trận kéo dở ở tab cũ bị huỷ, mồi đã dùng mất.

### Q39. (design review R25) Docker thường gộp IP các máy LAN thành một; giới hạn tạo người chơi 5/phút/IP có thể chặn người thứ 6. Với MVP LAN? (bỏ giới hạn IP / nâng 30/phút / giữ 5/phút)

**A:** Bỏ giới hạn IP (Recommended): chỉ giữ giới hạn theo socket (20 tin/s, chat 1/s); ghi rõ chỉ cho bản LAN.

### Q40. (design review R24) Lọc từ tục: bỏ dấu rồi so khớp sẽ che nhầm "lon bia", "du lịch", "các bạn". Chọn? (khớp nguyên từ giữ dấu / bỏ dấu khớp nguyên từ / bỏ dấu khớp chuỗi con)

**A:** Khớp nguyên từ, giữ dấu (Recommended): chữ thường + NFC, khớp nguyên từ; dạng không dấu muốn chặn liệt kê riêng trong profanity.json.

### Q41. (design review R27) Server có chặn tạo người chơi thứ hai khi request mang token hợp lệ? (409 / chỉ là thông tin)

**A:** Server trả 409 nếu có token (Recommended); ghi rõ không ngăn được nếu xoá token.

### Q42. (user, design review) Cần câu nhìn theo hướng nào; 8 người trong phòng có đè lên nhau làm hoạt ảnh xấu không? (nhìn từ sau lưng chia làn / nhìn ngang bờ hai bên / nhìn từ trên xuống)

**A:** Nhìn từ sau lưng, chia làn (Recommended): camera sau bờ góc 3/4, 8 người quay lưng chĩa cần về phía trước; quăng xa thì phao lên cao và nhỏ dần; mỗi ghế một làn 160 px, phao và dây luôn trong làn nên không bao giờ đè nhau.

### Q43. (spec review vòng 2) Bấm "Rời phòng" khi đang chờ phao hoặc đang kéo cá? (rời ngay, mất mồi / chỉ rời khi rảnh)

**A:** Rời ngay, mất mồi (Recommended): trận bị huỷ, mồi đã dùng mất, ghế giải phóng ngay, sảnh cập nhật; cá đang "Đang lưu cá…" vẫn được lưu tiếp.

### Q44. (spec review vòng 2) Đổi mồi khi phao đang dưới nước? (chỉ khi rảnh / lúc nào cũng được)

**A:** Chỉ đổi khi rảnh (Recommended): mồi được chốt lúc quăng; cá cắn tính theo mồi đó.

### Q45. (spec review vòng 2) Tỉ lệ cá hiếm + huyền thoại phải tăng nghiêm ngặt cơ bản < thường < xịn? (có / chỉ cần hơn cơ bản)

**A:** Có: cơ bản < thường < xịn (Recommended); test thống kê từng cặp.

### Q46. (spec review vòng 2) Xác nhận: đang chờ phao, phím R / nút "Thu dây" thu dây về; chờ quá thời gian tối đa không có cá cắn thì server tự thu; cả hai đều mất mồi?

**A:** Đúng vậy (Recommended): tách thành FR riêng.

### Q47. (review xác nhận) Tên không có dấu cách; lọc từ tục trong TÊN thế nào? (chặn nếu chứa / khớp nguyên từ với `_` là ranh giới)

**A:** Tên: chặn nếu chứa từ tục (Recommended), kể cả dính liền hoặc nối bằng `_`; chat vẫn khớp nguyên từ.

### Q48. (review xác nhận) Thao tác nào giữ người chơi khỏi bị đá AFK? (mọi thao tác chuột/phím / chỉ câu, chat, cửa hàng)

**A:** Mọi thao tác chuột/phím (Recommended), kể cả di chuột; client gửi "còn hoạt động" tối đa 1 lần / 10 giây.

### Q49. (review xác nhận) Vượt 20 thông điệp/giây? (bỏ phần thừa giữ kết nối / ngắt khi vượt liên tục)

**A:** Bỏ phần thừa, giữ kết nối (Recommended); trả RATE_LIMITED; chat vượt hiện "Gửi chậm lại".

### Q50. (review xác nhận) Người khác thấy cú quăng của bạn trong bao lâu trên LAN? (p95 < 200 ms / < 150 ms / < 500 ms)

**A:** p95 < 200 ms (Recommended).

### Q51. (design review xác nhận, R43) Đang "Đang lưu cá…" mà bấm Rời phòng? (cho rời, khoá quăng mọi phòng / khoá nút rời)

**A:** Cho rời, khoá quăng mọi phòng (Recommended): giữ FR33; vào phòng nào cũng chưa quăng được tới khi lưu xong hoặc hết 30 giây; thông báo cá hiếm gửi về phòng nơi cá được kéo lên.

### Q52. (research trải nghiệm) Phaser 4 (ra 2026-04-10, Phaser khuyên dự án mới không dùng Phaser 3) hay Phaser 3.90?

**A:** Phaser 4 (Recommended). Thay Phaser 3 trong Q8.

### Q53. (research trải nghiệm) Lần câu đầu tiên của người mới? (dễ và chắc chắn / như mọi lần)

**A:** Dễ và chắc chắn được cá (Recommended): chờ ngắn cố định ~3 s, cá thường nhẹ, cửa sổ giật rộng, không đứt dây.

### Q54. (research trải nghiệm) Tính năng giữ chân nào vào MVP? (sổ tay cá / phản ứng nhanh / gợi ý mục tiêu kế tiếp / chờ ngắn hơn với mồi tốt)

**A:** Cả bốn: sổ tay cá, phản ứng nhanh với cá người khác, gợi ý mục tiêu kế tiếp, chờ ngắn hơn với mồi tốt.

### Q55. (research trải nghiệm) Trợ năng nào vào MVP? (thanh trượt chuyển động / cấu hình đồ hoạ Thấp / bấm bật để cuốn / nới cửa sổ giật)

**A:** Thanh trượt chuyển động, bấm bật để cuốn, nới cửa sổ giật. (Không chọn cấu hình đồ hoạ Thấp.)

### Q56. (research trải nghiệm) Phong cách hình ảnh? (vẽ tay phẳng + shader nước / pixel art / tranh bán thực)

**A:** Vẽ tay phẳng + shader nước (Recommended).

### Q57. (research trải nghiệm) Cảnh hồ "sống" theo thời gian? (nắng cố định + sinh vật nhỏ / chu kỳ ngày đêm / tĩnh)

**A:** Nắng ban ngày cố định + sinh vật nhỏ (Recommended): chuồn chuồn, cá quẫy gợn xa, mây trôi, bèo dập dềnh, âm nền.

### Q58. (research trải nghiệm) Khi cá cắn câu của mình, nhấn mạnh thế nào? (camera đứng yên, làm sáng làn mình / zoom nhẹ 1.05×)

**A:** Camera đứng yên, làm sáng làn mình (Recommended): làn mình sáng, các làn khác tối nhẹ; phao chìm + "tõm" + vòng gợn; giật trúng dừng hình 60 ms + rung nhẹ.

### Q59. (review trải nghiệm X1) Quăng xa nên được thưởng gì? (vùng xa có cá to và hiếm hơn / cá cắn nhanh hơn / không gì)

**A:** Vùng xa có cá to và hiếm hơn (Recommended): 3 vùng gần/giữa/xa; xa kéo lâu hơn, dễ đứt hơn; hệ số trong config.

### Q60. (review trải nghiệm) Xác nhận số liệu lần câu đầu và nới cửa sổ giật?

**A:** Dùng bộ số đề xuất (Recommended): cửa sổ thường 0.9 s, nới 1.5 s; lần đầu: cắn sau 3 s, cá thường ≤ 1 kg, cửa sổ 1.5 s, quăng ≤ 40 %, cuốn ×2, không đứt, không trừ mồi, vùng vẫy đúng một lần; lưu thất bại vẫn là người mới; mục tiêu cá đầu ≤ 25 s từ khi vào phòng.

### Q61. (review trải nghiệm) Phản ứng cá hiếm: 3 loại, 10 giây, hiện 2 giây?

**A:** 3 loại ("Vỗ tay", "Wow", "Ghen tị"), 10 giây, hiện 2 giây (Recommended); chỉ người thật.

### Q62. (review trải nghiệm X5) Âm thanh / gợn khi cá cắn câu người khác?

**A:** Không phát tiếng cá cắn của người khác (Recommended); gợn của họ chỉ một vòng mờ; tắt tiếng + chuyển động 0 % thì mọi tín hiệu của mình vẫn có dạng hình tĩnh.

### Q63. (review trải nghiệm) Xác nhận BR19 (thiết kế có đạo đức) là luật bắt buộc?

**A:** Xác nhận (Recommended); viết thành câu kiểm được.

### Q64. (design review R68) Đôi khi cá không cắn?

**A:** Không — tự thu dây chỉ là lưới an toàn (Recommended); test bằng cấu hình riêng.

### Q65. (requirements review) Kéo mà không cuốn dây thì sao? Giữ nút có tính là còn hoạt động?

**A:** Cá thoát sau 60 s kéo (coi như chạy mất, mất mồi); giữ chuột/Space tính là hoạt động; bị đá AFK khi đang Chờ/Cắn/Kéo thì về Idle như rời phòng (Recommended).

### Q66. (requirements review) Giữ tuỳ chọn dấu "!" khi cá cắn?

**A:** Giữ, mặc định tắt, nằm trong Cài đặt, lưu trong trình duyệt (Recommended).

### Q67. (requirements review) Ranh giới vùng 10/20 m, tầm cần 20/26/32 m; cá xa kéo lâu hơn và dễ đứt hơn?

**A:** Đồng ý các số (làm giá trị mặc định trong config); cần cấp 1 hết lực chạm mép vùng xa; cá xa nặng hơn nên tự nhiên kéo lâu và căng dây hơn, không thêm hệ số đứt dây riêng (Recommended).

### Q68. (design review) Cá đang lưu khi phòng bị xoá; lần thử cuối sát mốc 30 s?

**A:** Worker lưu cá ở mức người chơi, sống tiếp khi phòng bị xoá; hết 30 s thì chờ lần thử đang chạy xong rồi mới báo, nên thông báo luôn đúng ("Đang lưu cá…" có thể tới ~32 s) (Recommended).

### Q69. (review) Xác nhận: cảnh báo căng ở 85 %, gợi ý dây trước khi cùng giá, chuyển động mặc định 0 % khi OS giảm chuyển động, mã yêu cầu chống mua lặp?

**A:** Đồng ý cả bốn (Recommended).

### Q70. (người dùng) Bố cục màn câu

**A:** (người dùng) "tôi không muốn phải scroll xuống đâu - tất cả phải ở một màn hình (full màn hình - thêm các nút bấm HUD trên để hiển thị thôi)". Mọi thứ ở một màn hình đầy khung, không cuộn trang; cửa hàng, xếp hạng, sổ tay, cài đặt mở bằng nút HUD phía trên dưới dạng lớp phủ.

### Q71. (người dùng) Thao tác câu bằng bàn phím

**A:** (người dùng) "dùng space để căn lực ... mọi thao tác như quăng dây, .. dùng hết bàn phím, còn chuột chỉ để dùng menu hoặc nhấn vào nhân vật để xem thông tin". Chọn bố trí: giữ Space lấy đà, nhả quăng; Space giật; giữ Space cuốn; R thu dây; 1/2/3 chọn mồi; Enter chat; C cửa hàng, B xếp hạng, N sổ tay, Esc cài đặt hoặc đóng (Recommended).

### Q72. Bấm vào nhân vật thì thẻ thông tin hiện gì?

**A:** Tên + cá to nhất (loài, kg); đồ đang dùng (cấp cần, cấp dây); thành tích (tổng số cá, số loài đã mở / 8, tổng xu từng kiếm); nút phản ứng nếu người đó vừa câu được cá hiếm trong 10 giây.

### Q73. Sinh vật trang trí trong hồ

**A:** Tất cả bốn nhóm: dưới nước (đàn cá con, cá đớp mồi, rùa nổi lên thở, nòng nọc), trên mặt nước (vịt, cà niễng, hoa súng, lá sen), trên không và trên bờ (chuồn chuồn đậu đầu cần, bói cá lao xuống, cò trắng bờ xa, bướm), ếch và côn trùng (ếch trên lá sen nhảy xuống khi phao rơi gần, tiếng ve, tiếng ếch). Chỉ trang trí, không ảnh hưởng việc câu.

### Q74. (người dùng) Hướng vẽ lại nhân vật và ghế

**A:** (người dùng) "hình ảnh nhân vật, ghế ngồi làm lại để nó đặc sắc hơn". Chọn: dân câu hồ dịch vụ Việt — mỗi người một dáng (nón lá, mũ tai bèo, mũ lưỡi trai ngược, mũ bảo hiểm nửa đầu, khăn trùm, khăn vắt vai; áo ba lỗ, áo khoác chống nắng, sơ mi kẻ, áo thun), ghế nhựa đỏ/xanh, ghế xếp vải, ghế đẩu gỗ, đồ riêng cạnh ghế (bình trà đá, xô mồi, vợt, đài, phích), động tác rảnh tay (gãi đầu, uống nước, ngoái nhìn) (Recommended).

### Q75. (review vòng 4) Mở xếp hạng / sổ tay / cài đặt khi đang câu?

**A:** Mở được; lớp phủ chỉ để xem, không chiếm phím: Space và R vẫn điều khiển việc câu; Space chỉ bấm nút trong lớp phủ khi đã Tab tới nút đó; cửa hàng vẫn chỉ mở khi Idle (Recommended).

### Q76. (review vòng 4) Dáng người gắn với ai?

**A:** Theo người chơi: gán một dáng khi tạo tên, mang qua mọi phòng; trùng dáng trong phòng thì người vào sau đổi màu áo và màu ghế; chưa cho tự chọn trong MVP (Recommended).

### Q77. (review vòng 4) "Full màn hình" nghĩa là gì?

**A:** Cảnh luôn lấp đầy cửa sổ theo 16:9 (viền nếu khác tỉ lệ) và có nút "Toàn màn hình" (phím F) để ẩn cả thanh trình duyệt (Recommended).

### Q78. (review vòng 4) Chống mua lặp có cần đúng cả khi server khởi động lại?

**A:** Có: lưu mã yêu cầu trong bảng DB cùng giao dịch mua; xoá dòng cũ hơn 1 ngày (Recommended).

### Q79. (review vòng 4) Cá hiếm lưu muộn khi người câu đã rời phòng?

**A:** Phòng cũ vẫn thấy thông báo nhưng không có nút phản ứng; phòng đã bị xoá thì bỏ thông báo (Recommended).

### Q80. (review vòng 4) Động tác rảnh tay ở chuyển động 0 %?

**A:** Tắt ở 0 %; từ 1 % trở lên thì tần suất tỉ lệ theo thanh chuyển động (Recommended).

## Decisions

| Decision | Alternatives rejected | Why |
|----------|----------------------|-----|
| 2D | 3D, 2.5D | Q1 |
| Realtime nhiều người cùng hồ | Chơi riêng, offline | Q2 |
| Desktop only | Mobile | Q3 |
| Xu trong game | Tiền thật | Q5 — không cần thanh toán |
| Chơi khách | Email, Google | Q6 |
| 8 người/hồ | 4, 20 | Q7 |
| Phaser + Node/Socket.IO + PostgreSQL | PixiJS + Colyseus | Q8 |
| Server-authoritative | Client tin cậy | Q21 — giữ leaderboard có ý nghĩa |
| Docker Compose local | Cloud, VPS | Q23 |
