# Cù lao bên sông: thiết kế

Lập 01/12/2026, từ đánh giá 5★ của Đức Sảo ("mở cả khu bên kia sông nữa"). Trạng thái: **bản A đã phát hành (1.16.0); bản B đã viết code 04/12/2026 (chưa nâng số phiên bản, ảnh đợt 25 chưa có)**; C chưa làm. Bản B khác thiết kế: bè cá 1×2 thả dọc con rạch (trong cù lao không có dải nước 2 ô), món cấp 42/48/54 = bánh tét lá cẩm, lẩu mắm (Bếp miệt vườn), giỏ quà miệt vườn (Lò kẹo); saveVersion 3. Khác với bản thiết kế: đất ở vùng y ≥ 100 của cùng hệ ô (`farY`) thay cho trường `land`; chặn ghi đè save làm bằng `ver` trong rules nên không bắt buộc nâng `app.min`.

## 1. Mục tiêu

- Cho người chơi **cấp 25 trở lên** một vùng đất mới, có việc khác với bờ nhà chứ không chỉ thêm ô trống.
- Thêm chỗ tiêu xu dài hạn (khoảng 5 triệu xu tiền đất).
- Không đụng tới tọa độ, lô đất và công trình của bờ nhà.

**Vì sao cấp 25:** đếm trên bảng xếp hạng ngày 01/12/2026 (746 trại đã đăng nhập và đặt tên, 533 trại cập nhật trong 24 giờ): cấp 25 trở lên có 218 trong 533 trại đang chơi (41%); cấp 30 còn 157 (29%), cấp 35 còn 108 (20%). Cấp giữa của người đang chơi là 21. Bảng chỉ gồm người đã đăng nhập nên lệch về người chơi chăm.

Có 49 trại đang chơi ở cấp 45 trở lên (cao nhất 161), đã hết nội dung mới. Bản B cần có món cho nhóm này.

## 2. Cách chơi

### Mở khóa
1. Từ đầu, chạm bờ bên kia thì hiện cảnh cù lao trong sương, kèm điều kiện: "Cấp 25, dựng Bến đò".
2. **Cấp 25:** dựng **Bến đò** bên bờ sông nhà. Giá 60.000 xu, 8 đậu phụ, 5 chè khô, 10 trứng vịt muối. Đây là công trình riêng, không tính vào 16 công trình nông thôn mới, để danh hiệu làng không đổi.
3. Chạm Bến đò (hoặc nút ⛵ Sang sông) thì đò chở sang, màn chuyển khoảng 1 giây. Chú Tám là người chở đò, đã có trong Bà con.
4. Sang lần đầu: tặng lô 6×6 đầu tiên và 2 cây chôm chôm, có 4 nhiệm vụ dẫn đường.

### Đất
- 24×24 ô, 16 lô 6×6. Một con rạch chia đôi cù lao, có cầu khỉ. Dải nước quanh bờ để đặt bè cá.
- Lô đầu miễn phí, 15 lô còn lại mua bằng xu, mở dần từ cấp 25 đến 39 (mỗi cấp một lô):

| Lô | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Nghìn xu | 90 | 105 | 123 | 144 | 168 | 197 | 231 | 270 | 316 | 369 | 432 | 505 | 591 | 692 | 810 |

Tổng 5,04 triệu. Bờ nhà ở cấp 25 bán lô khoảng 200 nghìn, nên lô đầu ở cù lao rẻ hơn và đáng sang.

### Đất phù sa
- Cây ăn quả trồng ở cù lao ra quả nhanh hơn 10%.
- Được đặt: luống, ao, cây, xưởng, chuồng, nhà kho, trang trí. Giới hạn số lượng vẫn tính chung hai bờ.
- Không được đặt: ruộng lúa (trại toàn lúa lên cấp quá nhanh), nhà, nhà con cháu, công trình nông thôn mới, sân phơi, hầm chứa, vựa lúa, chó.
- Kho, xu, đơn hàng, cấp, OCOP dùng chung.
- Thu hết và Gieo lại chỉ làm ở bờ đang đứng. Bờ kia có hàng chín thì nút ⛵ hiện số đỏ.

### Chỉ có ở cù lao

Giá một đơn vị; xu/giờ so với món cùng tầm đang có (cây 73–95, ao 128–147, ruộng vườn 54–69).

| Loại | Món | Cấp | Giá mua | Thời gian | Thu | Giá bán | Xu/giờ |
|---|---|---|---|---|---|---|---|
| Luống | Sen (hạt sen) | 27 | 24 | 96 phút | 2 | 48 | 60 |
| Cây | Chôm chôm | 25 | 2.300 | 3 giờ 12 | 3 | 92 | 86 |
| Cây | Thanh long | 28 | 2.700 | 3 giờ 36 | 3 | 105 | 88 |
| Cây | Măng cụt | 31 | 3.200 | 4 giờ 15 | 3 | 125 | 88 |
| Cây | Sầu riêng | 36 | 4.500 | 5 giờ 30 | 3 | 170 | 93 |
| Bè cá | Cá điêu hồng | 28 | 110 | 2 giờ 30 | 6 | 55 | 132 |
| Bè cá | Cá tra | 33 | 160 | 3 giờ 30 | 6 | 80 | 137 |

**Bè cá:** công trình 2×2 chỉ đặt trên nước, giá 25.000 / 45.000 / 80.000 / 130.000, tối đa 4 bè.

### Chế biến

Hai xưởng mới: **Lò kẹo cù lao** (cấp 25, 30.000 xu) và **Bếp miệt vườn** (cấp 28, 45.000 xu).

| Món | Xưởng | Cấp | Nguyên liệu | Giá nguyên liệu → bán |
|---|---|---|---|---|
| Kẹo dừa | Lò kẹo | 25 | 3 dừa, 1 đường | 260 → 375 |
| Chôm chôm ngâm | Lò kẹo | 26 | 3 chôm chôm | 276 → 385 |
| Mứt sen | Lò kẹo | 27 | 3 hạt sen, 1 đường | 284 → 400 |
| Nước thanh long | Lò kẹo | 28 | 2 thanh long | 210 → 300 |
| Chè sen long nhãn | Lò kẹo | 30 | 2 hạt sen, 1 long nhãn | 486 → 660 |
| Lẩu cá điêu hồng | Bếp | 29 | 2 điêu hồng, 1 ớt, 1 nước mắm | 254 → 360 |
| Gỏi măng cụt | Bếp | 32 | 2 măng cụt, 2 tôm | 390 → 540 |
| Khô cá tra | Bếp | 33 | 3 cá tra | 240 → 345 |
| Kem sầu riêng | Bếp | 36 | 2 sầu riêng, 2 sữa, 1 đường | 590 → 820 |
| Bánh pía | Bếp | 37 | 1 sầu riêng, 2 đậu xanh, 1 trứng muối | 330 → 470 |

Lời 36–44%, cùng mức với các món hiện có. Dừa, long nhãn và trứng muối có thêm đầu ra.

### Chợ nổi (bản C)
- Họp 6–9 giờ và 17–20 giờ, mỗi phiên 3 xuồng.
- **Đổi hàng lấy hàng, không dùng xu**, để khác Thương lái và Chợ phiên. Ví dụ: 8 chuối lấy 2 sầu riêng; 5 cá tra lấy 1 Vé Xong ngay (tối đa 1 vé một ngày).
- Đi đủ 10 phiên trong tháng thì nhận một món trang trí sông nước.

## 3. Chia bản

| Bản | Nội dung | Ảnh mới |
|---|---|---|
| **A** | Bến đò, bản đồ cù lao, mua đất, đất phù sa, sen, chôm chôm, thanh long, Lò kẹo (5 món), 4 nhiệm vụ | khoảng 23 |
| **B** | Bè cá, măng cụt, sầu riêng, Bếp miệt vườn (5 món), 3 món cấp 42, 48, 54 cho nhóm cấp cao, thành tựu, nhiệm vụ | khoảng 17 |
| **C** | Chợ nổi, đồ trang trí sông nước, thăm cù lao của hàng xóm | khoảng 9 |

Bản A một mình đã chơi được. Làm B và C sau khi thấy người chơi dùng A.

## 4. Kỹ thuật

### Dữ liệu
- `Obj` thêm `land` (0 bờ nhà, 1 cù lao). Danh sách `objs` trong bộ nhớ vẫn là một, nên các phần chạy theo loại (nhắc giờ, sức chứa, món làm được) giữ nguyên.
- **Save:** công trình cù lao ghi riêng ở khóa `far` = {lô, công trình}; `objs` và `lots` giữ nguyên dạng cũ. App cũ không biết `far` thì vẫn đọc được bờ nhà, không có công trình chồng lên nhau.
- Sửa các hàm theo tọa độ: `occ`, `objAt`, `_canPlaceRaw`, `terrain`, `owned`, `lotAdjacent`, `buyLot`, Thu hết, Gieo lại, bù nhìn đuổi chim (`farm_painter.dart:443`), `Fx`. Mỗi hàm nhận thêm `land`.
- Kích thước bản đồ đang là hằng `mapSize`; đổi thành thông tin theo từng bờ.

### Vẽ
- Dùng lại `FarmPainter`, chỉ vẽ công trình của bờ đang đứng; mỗi bờ có `GroundCache` riêng.
- `ground.dart`, `life.dart`, `night.dart` đang vẽ cứng sông ở y 0–1 và đường ở x 11: tách phần nền của cù lao ra file riêng.
- Khoảng 50 ảnh mới, thêm khoảng 5 MB. Ảnh cù lao chỉ giải mã khi sang sông lần đầu, để không tăng thời gian mở game.

### An toàn save (bắt buộc, làm trước)
- App cũ ghi đè save sẽ **làm mất khóa `far`**. Cần số phiên bản dữ liệu trên save đám mây: app cũ hơn không được ghi đè. Các bản đã phát hành chưa có kiểm tra này, nên phải nâng `config/app.min` (và `minIos`) ngay khi bản A lên.
- iOS phải phát hành bản A cùng lúc, hoặc người chơi dùng chung tài khoản hai máy có thể mất cù lao.
- `far` hỏng thì cất riêng, không bỏ, và không chặn việc mở bờ nhà.

### Máy chủ
- Bản A và B không cần đổi rules. Save đám mây giới hạn 900.000 ký tự; cần đo một trại đầy cả hai bờ.
- Bản sao làng (`villages`) **chưa gồm cù lao**: giới hạn 1.400 công trình và hàng xóm chưa thăm được. Vì vậy cù lao không bị hái trộm trong bản A và B.

### Kiểm thử
- Save cũ mở ra không đổi bờ nhà; lưu rồi mở lại giữ đủ cả hai bờ.
- Đặt, dời, phá, mua lô ở mỗi bờ không ảnh hưởng bờ kia (cùng tọa độ).
- `far` hỏng hoặc có món lạ vẫn mở được game.
- Mọi món mới có đầu ra, lời 30–65%, cấp món không thấp hơn cấp xưởng.
- Giao diện ở 360×720 với cỡ chữ ×1,15.

## 5. Cần chốt

| Câu hỏi | Đề xuất |
|---|---|
| Cấp mở | 25 (theo số liệu 01/12/2026) |
| Tên | Cù lao bên sông |
| Giá Bến đò | 60.000 xu và hàng như trên |
| Đặt ruộng, chuồng ở cù lao | Luống, ao, cây, chuồng: được. Ruộng lúa: không (chốt 01/12/2026) |
| Hái trộm ở cù lao | Không, đến bản C mới xét |
| Bán gói nạp cho cù lao | Không |
