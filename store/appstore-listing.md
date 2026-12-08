# App Store Connect – Mùa Lúa Chín (bản iOS đầu tiên 1.10.0)

Giới hạn: Tên 30, Phụ đề 30, Văn bản quảng cáo 170, Từ khóa 100 (cách nhau dấu phẩy, không cần dấu cách), Mô tả 4000.
Không dùng emoji (App Store báo "invalid characters"). Không nhắc Android / Google Play (2.3.10).
Tên và phụ đề nằm ở App Information (theo từng ngôn ngữ); Mô tả, Từ khóa, Văn bản quảng cáo nằm ở trang phiên bản 1.10.0.
Bản đầu tiên không có ô "Có gì mới".
Thêm ngôn ngữ English (U.S.) ở thanh bên → "Thêm ngôn ngữ"; nếu không tải ảnh riêng, App Store dùng ảnh của tiếng Việt.

## Thông tin ứng dụng

| Ô | Giá trị |
|---|---|
| Bundle ID | com.trungsmail.nongtrai |
| SKU | nongtrai |
| Ngôn ngữ chính | Vietnamese |
| Danh mục | Games → Simulation; phụ: Games → Casual |
| Support URL | https://nttqn.github.io/nong-trai-app/support.html |
| Marketing URL (tùy chọn) | https://nttqn.github.io/nong-trai-app/ |
| Privacy Policy URL | https://nttqn.github.io/nong-trai-app/privacy.html |
| Copyright | 2026 Ngo Thanh Trung |
| Giá | Miễn phí |
| Export compliance | Chỉ HTTPS chuẩn → không có mã hóa phải khai (ITSAppUsesNonExemptEncryption = NO đã có trong Info.plist) |

**Age Rating** (bảng câu hỏi): mọi mục nội dung = None. Phần tính năng:
- **Messaging and Chat = Yes** (Kênh Thế Giới), **User-Generated Content = Yes** (tin chat, tên nông trại, sạp chợ phiên).
- **Advertising = Yes** (AdMob). Thiếu một trong ba mục này là bị từ chối tự động 2.3.6.
- In-App Purchases = Yes. Unrestricted Web Access = No. Gambling / Contests = No.
- Kết quả dự kiến: 12+ (do có chat).

Ảnh (tạo bằng `node tool/store_shots.js iphone-6.3in` và `ipad-13in`, có `store=ios` để cửa hàng ghi "App Store"):
- iPhone 6,3" 1206×2622: store/iphone-6.3in/ (8 ảnh)
- iPad 13" 2064×2752: store/ipad-13in/ (8 ảnh)
- Icon app lấy từ build (ios/Runner/Assets.xcassets, 1024×1024).

Mua trong ứng dụng: xem store/iap-ios.md. Riêng tư và ghi chú người duyệt: store/appstore-privacy.md, store/appstore-review-notes.txt.

---

# Tiếng Việt (vi) – ngôn ngữ chính

## Tên (≤ 30, 27)
Mùa Lúa Chín: Nông Trại Quê

## Phụ đề (≤ 30, 26)
Làm nông làng quê Việt Nam

## Văn bản quảng cáo (≤ 170, 144)
Cấy lúa, nuôi trâu, phơi thóc, gói bánh chưng và ăn Tết theo lịch âm. Đua top câu cá mỗi tuần, ghé nông trại hàng xóm và xây làng nông thôn mới!

## Từ khóa (≤ 100, 93)
nông trại,làm nông,trồng trọt,chăn nuôi,làng quê,lịch âm,câu cá,thư giãn,offline,farm,tết,lúa

## Mô tả (≤ 4000, 3861)
Về quê thôi! Cấy lúa, nuôi trâu, phơi thóc, gói bánh chưng và cùng cả xóm xây làng nông thôn mới trong Mùa Lúa Chín, nông trại thư thả mang đậm hồn làng quê Bắc Bộ.

RUỘNG LÚA, VƯỜN RAU, AO CÁ
- Cấy lúa, lúa nếp, lúa tám thơm, nếp cẩm; trồng rau muống, ngô, khoai, lạc, mía, dưa hấu, hoa cúc, chè, nghệ, cói…
- Vườn cây trái: chuối, xoài, dừa, bưởi, vải thiều, nhãn lồng, hồng, cam, mít, cau.
- Nuôi gà, vịt, lợn, trâu, bò, dê, đàn ong và tằm; đào ao thả cá rô, cá trắm, cá chép, tôm càng, lươn.
- Vuốt ngón tay qua cả dãy ruộng để gặt hay gieo một lượt; nút Thu hết và Gieo lại cho cả nông trại.
- Mọi thứ vẫn lớn khi bạn tắt game, chín rồi thì có thông báo nhắc.

LỊCH ÂM THẬT, MÙA VỤ THẬT
- Game chạy theo âm lịch Việt Nam: 24 tiết khí, mỗi tiết một câu ca dao nhà nông.
- Vụ chiêm xuân, vụ hè thu, vụ mùa, vụ đông: cây hợp mùa lớn nhanh hơn.
- Thời tiết thay đổi: mưa rào giúp cây lớn nhanh, nắng hạn thì cần trạm bơm, giếng làng.
- Đêm trăng làng quê: trời tối theo giờ thật, trăng tròn khuyết đúng lịch âm, đom đóm lập lòe.

PHƠI THÓC, CẤT THÓC
- Gặt lúa xong đem thóc ra sân gạch phơi, khô giòn thì được thêm thóc mẩy hạt.
- Trời kéo mây đen thì nhanh tay che bạt, kẻo mưa ướt hết thóc!

LỄ HỘI QUANH NĂM
- Tết Nguyên đán, Rằm tháng Giêng, Hội làng mùa xuân, Tết Đoan ngọ, Rằm tháng Bảy, Trung thu, Tết cơm mới: tự đến đúng ngày âm lịch.
- Mỗi dịp có đơn hàng riêng và đồ trang trí không bán ở đâu: cây nêu, đèn ông sao, cây đu, cối giã gạo…
- Sự kiện tuần: mỗi tuần một chủ đề, 5 mốc quà, bảng xếp hạng tuần, top 30 nhận thưởng.

CÂU CÁ NGOÀI SÔNG
- Chạm vào dòng sông, canh phao rồi giật cần.
- Đua top câu cá: cá càng khó càng nhiều điểm, bảng xếp hạng mới mỗi tuần.

LÀNG NGHỀ VÀ CHỢ QUÊ
- Xay thóc ra gạo, gói bánh chưng, làm bánh đa, kẹo lạc, nước mắm, đậu phụ, sao chè, sấy hồng, ươm tơ dệt lụa, dệt chiếu cói…
- Giao đơn hàng cho bà con trong xóm, đơn đặc biệt mỗi ngày.
- Chợ phiên: bày hàng lên sạp để người chơi khác mua.

XÂY LÀNG NÔNG THÔN MỚI
- Từ mái tranh vách đất lên nhà ngói, nhà ống, biệt thự nhà vườn rồi nhà thờ họ ba gian; dựng nhà cho con cháu ra ở riêng, nâng nhà kho lên kho bê tông, kho tổng để chứa thêm nông sản.
- Góp công góp của xây giếng làng, cổng làng, đường bê tông, trạm bơm, trường mầm non, trạm y tế, chợ quê, đình làng. Mỗi công trình cho một lợi ích lâu dài.
- Mua thêm đất, mở rộng tới 36 mảnh; hàng rào tre, ngõ gạch, giàn hoa giấy, ao sen, mai vàng để trang trí.

HÀNG XÓM LÁNG GIỀNG
- Ghé thăm nông trại của người chơi khác trên bản đồ vùng, thu hoạch hộ để nhận quà.
- Hái trộm cũng được, nhưng coi chừng bù nhìn và chó giữ nhà!
- Kênh Thế Giới để trò chuyện với bà con khắp nơi, có báo cáo và chặn tin xấu.
- Bảng xếp hạng nhà nông, thành tựu và danh hiệu.

KÝ ỨC LÀNG QUÊ
- Mỗi chặng đường mở một bức tranh ký ức: mùa gặt đầu tiên, nồi bánh chưng đêm ba mươi, phiên chợ quê, lá thư con gửi từ thành phố…

LÀNG QUÊ NHỘN NHỊP
- Bà con gánh hàng, đạp xe chở hoa, chú bé cưỡi trâu thổi sáo, người chăn vịt lùa cả đàn đi lại trên đường làng.
- Nông dân ra đồng cấy lúa, cuốc đất; gà mẹ dẫn đàn con kiếm ăn trước sân; vịt bơi trên hồ sen, thuyền nan xuôi ngược trên sông.
- Nhạc nền với sáo trúc, đàn bầu, đàn tranh; tiếng gà gáy, trâu kêu, vịt quạc.

Chơi được không cần mạng. Đăng nhập Apple hoặc Google (không bắt buộc) để lưu nông trại lên mây, đổi máy không mất, và giao lưu với hàng xóm.

CỬA HÀNG (KHÔNG BẮT BUỘC)
- Gói khởi đầu: xu, thêm 50 chỗ chứa, 10 Vé Xong ngay, chậu sen và giàn đèn lồng.
- Hầm chứa đá ong: công trình riêng, thêm 250 chỗ chứa, nâng cấp bằng xu lên tới 3000.
- Thẻ Nhà Nông 30 ngày: mỗi ngày 5 lượt Xong ngay miễn phí, đơn hàng thêm 20% xu, quà đăng nhập nhân đôi.
- Bỏ quảng cáo: tắt quảng cáo xen giữa.

Game miễn phí, chơi trọn vẹn không cần nạp. Có quảng cáo; nhiều quảng cáo do bạn tự chọn xem để nhận thưởng: làm xong ngay, nhân đôi quà lên cấp.

Hỗ trợ: trungsmail@gmail.com

---

# English (U.S.)

## Name (≤ 30, 26)
Mùa Lúa Chín: Village Farm

## Subtitle (≤ 30, 27)
Rice, buffalo and festivals

## Promotional Text (≤ 170, 160)
Plant rice, raise buffalo, dry the harvest and celebrate Tết on the lunar calendar. Race for the weekly fishing top, visit neighbours and build up your village!

## Keywords (≤ 100, 97)
farm,farming,village,vietnam,rice,harvest,lunar,fishing,relaxing,offline,crops,animals,tet,family

## Description (≤ 4000, 3990)
Head back to the countryside! Plant rice, raise water buffalo, dry the harvest in the sun, wrap Tết rice cakes and build up your village in Mùa Lúa Chín ("Ripe Rice Season"), a relaxing farm game full of the charm of rural northern Vietnam.

PADDIES, GARDENS AND FISH PONDS
- Grow rice, sticky rice, fragrant rice and black sticky rice; water spinach, corn, sweet potato, peanuts, sugarcane, watermelon, tea, turmeric, sedge…
- Orchards of banana, mango, coconut, pomelo, lychee, longan, persimmon, orange, jackfruit and areca.
- Raise chickens, ducks, pigs, buffalo, cows, goats, bees and silkworms; dig ponds for tilapia, carp, river prawns and eels.
- Swipe across a row of fields to harvest or sow them all at once, or use Harvest all and Replant for the whole farm.
- Everything keeps growing while the game is closed, with a reminder when it is ripe.

A REAL LUNAR CALENDAR
- The game follows the Vietnamese lunar calendar: 24 solar terms, each with a farmer's proverb.
- Spring, summer, main and winter crop seasons: in-season crops grow faster.
- Changing weather: rain speeds up crops, a dry spell needs the pump station or the village well.
- Moonlit nights: the village darkens with your clock and the moon follows the real lunar calendar.

DRY THE RICE BEFORE IT RAINS
- Spread the harvested rice on the brick yard to dry for a bonus.
- Dark clouds coming? Cover it before the rain!

FESTIVALS ALL YEAR
- Lunar New Year, the first full moon, the spring village festival, Đoan Ngọ, the seventh-month full moon, Mid-Autumn and the New Rice festival arrive on their real lunar dates.
- Each brings festival orders and decorations you can't buy anywhere: a Tết pole, a star lantern, a bamboo swing, a rice mortar…
- Weekly events: a new theme every week, 5 reward milestones and a weekly leaderboard with prizes for the top 30.

RIVER FISHING
- Tap the river, watch the float and strike.
- Fishing race: harder fish score more, with a new leaderboard every week.

CRAFTS AND THE VILLAGE MARKET
- Mill rice, wrap bánh chưng, bake rice crackers, make peanut candy, fish sauce, tofu, roasted tea and dried persimmons, reel silk and weave sedge mats.
- Fill villagers' orders and daily specials; sell spare goods to other players at the market.

BUILD A NEW VILLAGE
- Upgrade from a thatched hut to a garden villa and an ancestral house, build homes for your grown-up children and grow your barns into a big depot.
- Build the village well, gate, concrete road, pump station, kindergarten, clinic, market and communal house, each with a lasting bonus.
- Buy more land, up to 36 plots, and decorate with bamboo fences, brick paths, bougainvillea, lotus ponds and apricot blossoms.

NEIGHBOURS
- Visit other players' farms on the region map and help them harvest for a reward.
- Or sneak a few vegetables, but watch out for the scarecrow and the guard dog!
- World chat with farmers everywhere, with report and block.
- Leaderboards, achievements and titles.

VILLAGE MEMORIES
- Every milestone opens a painted memory: the first harvest, the rice cakes on New Year's Eve, the village market, a letter from a child in the city…

A LIVELY VILLAGE
- Villagers carry baskets on shoulder poles, cycle with flowers, a boy rides a buffalo playing his flute and a duck herder drives his flock down the road.
- Hens lead their chicks, ducks swim on the lotus lake and boats sail the river.

Plays offline. Optional Sign in with Apple or Google saves your farm to the cloud and lets you meet neighbours.

SHOP (OPTIONAL)
- Starter Pack: coins, +50 storage, 10 Instant Finish tickets, a lotus pot and a lantern arbor.
- Laterite Cellar: its own building with +250 storage, upgradable with coins up to 3000.
- 30-day Farmer Card: 5 free Instant Finishes a day, +20% coins on orders, doubled login gifts.
- Remove Ads: turns off interstitial ads.

Free to play, fully playable without paying. Contains ads; many are optional and give rewards.

The game is in Vietnamese.

Support: trungsmail@gmail.com

---

# Có gì mới – iOS 1.15.0

## Tiếng Việt
• 11 món chế biến mới: bánh khoai, bánh chuối, nộm rau muống, trứng vịt muối, nước ép dưa hấu, ruốc cá chép, chè bưởi, tôm chua, trà hoa cúc, vải sấy, long nhãn
• Món trong xưởng xếp theo cấp mở khóa, dễ tìm hơn
• Bản đồ có 3 mục: Đang chơi, Cùng cấp, Top; chạm tên trên bảng xếp hạng để ghé thăm
• Kênh Thế Giới: chờ 20 giây giữa hai tin thay vì 2 phút
Cảm ơn bà con đã góp ý!

## English (U.S.)
• 11 new dishes: sweet potato cakes, banana cakes, water spinach salad, salted duck eggs, watermelon juice, carp floss, pomelo sweet soup, pickled shrimp, chrysanthemum tea, dried lychees and dried longans
• Workshop recipes are sorted by unlock level
• The map has three tabs: Active, Same level and Top; tap a name on the leaderboard to visit
• World Chat: 20 seconds between messages instead of 2 minutes
Thank you for your feedback!

---

# Có gì mới – iOS 1.16.0

## Tiếng Việt
• Cù lao bên sông (cấp 25): dựng Bến đò, chú Tám chở sang vùng đất phù sa mới
• Cây ăn quả ở cù lao ra quả nhanh hơn 10%
• Trồng sen, chôm chôm, thanh long
• Lò kẹo cù lao: kẹo dừa, chôm chôm ngâm, mứt sen, nước thanh long, chè sen long nhãn
• Dọn kho một chạm, khóa món muốn giữ
• Nhà kho thêm 3 cấp, Hầm chứa và Vựa lúa thêm 1 cấp
• Thưởng kinh nghiệm từ công trình được tính đúng, không còn làm tròn sai
Cảm ơn bạn Đức Sảo đã góp ý!

## English (U.S.)
• The river island (level 25): build the ferry landing and cross to new fertile land
• Fruit trees bear 10% sooner on the island
• Grow lotus, rambutan and dragon fruit
• Island candy workshop: coconut candy, rambutan in syrup, lotus seed jam, dragon fruit juice, lotus and longan sweet soup
• One-tap storage clean-up, lock what you want to keep
• Three more warehouse levels, one more for the Cellar and the Granary
• Experience bonuses from village projects now add up exactly
Thank you for your feedback!

# Có gì mới – iOS 1.17.0

## Tiếng Việt
• Ảnh đại diện: chọn 1 trong 24 ảnh, hiện cạnh tên nông trại trên bảng xếp hạng, chat và bản đồ
• Bảng Giàu có: xếp hạng theo giá trị hàng trong kho và sạp
• Xoay công trình: lật hướng nhà, xưởng, chuồng, đồ trang trí cho hợp ý
• Xoay công trình sang hướng ngược lại cho vừa ý
• Kho chia tab: Lúa và rau màu, Vật nuôi, Thủy sản, Trái cây, Chế biến
• 6 món mới: tương Bần, đậu phụ nhồi thịt, sữa chua dê, chè ngô, chè chuối, bánh flan
• Kho đầy sẽ gợi ý mở rộng kho trước khi dọn kho
• Chợ phiên: hàng bán được trả tiền ngay khi đang chơi, sửa lỗi Dọn về
• Thêm Fanpage trong Menu
Cảm ơn bà con đã góp ý!

## English (U.S.)
• Avatars: pick one of 24 pictures, shown next to your farm name on boards, chat and the map
• Richest Farms board: ranked by the worth of goods in your barn and stall
• Turn buildings: flip houses, workshops, pens and decorations to face the other way
• Turn buildings to face the other way
• Barn tabs: Crops, Livestock, Fish, Fruit, Processed goods
• 6 new dishes: Bần soy sauce, stuffed tofu, goat yogurt, corn sweet soup, banana sweet soup, flan
• A full barn now offers an upgrade before clearing out
• Market: sales pay out right away while you play; fixed bringing goods back home
• Fanpage link in the Menu
Thanks to everyone who sent feedback!

# Có gì mới – iOS 1.18.2

## Tiếng Việt
• Chợ quê cấp 3 thêm 1 sạp Chợ phiên, Nhà văn hóa cấp 3 thêm 1 ô đơn hàng (ai đã nâng cấp 3 nhận ngay)
• Lúc chọn giống để gieo thấy luôn số nông sản đang có trong kho
• Bạn bè: nút trên mỗi người để Bỏ kết bạn hoặc Chọn vai gia đình
• Bảng xếp hạng và bản đồ làng mở nhanh hơn, đỡ tốn mạng
Cảm ơn bà con đã góp ý!

## English (U.S.)
• Country Market at level 3 adds 1 village market stall, Cultural House at level 3 adds 1 order slot (already level 3? You get it right away)
• Choosing seeds now shows how many of that crop you have in the barn
• Friends: a menu button on each friend to Unfriend or pick a family role
• Leaderboards and the village map open faster and use less data
Thank you for your feedback!

# Có gì mới – iOS 1.18.1

## Tiếng Việt
• Sửa lỗi Kênh Thế Giới: tin mới bị kẹt phía trên và không hiện số báo tin nhắn mới. Giờ tin luôn xếp đúng thứ tự
• Nông trại lớn, nhiều ruộng mượt hơn hẳn, nhất là lúc vuốt gặt hàng loạt
Cảm ơn bà con đã báo lỗi!

## English (U.S.)
• World Chat fix: new messages got stuck above an old one and the new-message count stopped showing. Messages now always appear in order
• Big farms with many fields run much smoother, especially when swipe-harvesting
Thank you for reporting!

# Có gì mới – iOS 1.18.0 (gộp nội dung 1.19)

## Tiếng Việt
• Bè cá trên con rạch cù lao: nuôi cá điêu hồng, cá tra
• Măng cụt, sầu riêng chỉ có ở cù lao
• Bếp miệt vườn: lẩu cá, gỏi măng cụt, khô cá, kem sầu riêng, bánh pía
• Món cho nhà nông lão làng (cấp 42–54): bánh tét lá cẩm, lẩu mắm, giỏ quà miệt vườn
• Bạn bè: kết bạn khi ghé thăm nông trại, mỗi ngày tặng nhau quà
• Đổi công: nhờ bạn bè góp hàng đơn còn thiếu, góp cho bạn được thưởng xu
• Chat: trả lời đúng tin từng người, có trích dẫn để biết đang nói với ai
• Hội làng cuối tuần (thứ Bảy, Chủ nhật): ô ăn quan, oẳn tù tì, nhảy dây; chơi giỏi có danh hiệu và khung ảnh đại diện đồng, bạc, vàng
• Đám cưới làng: mỗi cuối tuần một nhà trong làng làm đám cưới, mang lễ mừng đến dự tiệc
• Gia đình: chọn vai ông, bà, ba, mẹ, anh, chị… cho bạn bè; người nhà tặng quà nhiều hơn, góp đổi công được thêm xu
• Gà, vịt, trâu, bò có lúc cho thêm thịt. Gác bếp mới (cấp 18): lạp xưởng, khô gà lá chanh, khô bò, thịt trâu gác bếp, vịt nấu chao
6 công trình nông thôn mới cho nhà nông lão làng (cấp 45–60):
• Cầu bê tông qua rạch: mọi thứ ở cù lao nhanh hơn
• Kho lạnh HTX: kho chứa thêm
• Điểm thu gom rác: rau màu, cây ăn quả có lúc thu gấp đôi
• Khu du lịch sinh thái: thêm ô đơn, đơn có món chế biến thưởng thêm
• Trạm khí tượng: sân phơi khô nhanh hơn, mưa ướt ít thóc
• Thư viện xã: Chuyến hàng lên phố trả thêm xu
• Ảnh đại diện mới: Chú Cuội, Thạch Sanh, Cô Tấm, Thánh Gióng, cậu bé chăn trâu, Mai An Tiêm
• Việc nhà: một chỗ xem hết việc cần làm ở cả hai bờ, việc sắp xong và số công trình đã xây so với giới hạn; bấm vào là tới tận nơi
• Cửa hàng ghi rõ công trình đã xây đủ (nhà kho tối đa 3, sân phơi thóc 1)
• Xem quảng cáo để đổi đơn đặc biệt chưa ưng ý (3 lần mỗi ngày)
• Chọn giống và món trong xưởng có ghi giá bán ở chợ
• Phá bỏ được xưởng như chuồng, ao (không hoàn xu)
• Mục Tài khoản ghi rõ: đăng nhập bằng tài khoản Google (Gmail) hoặc Apple để giữ nông trại khi đổi máy; nạp gói xong chưa đăng nhập sẽ được nhắc
Cảm ơn bà con đã góp ý!

## English (U.S.)
• Fish rafts on the island canal: tilapia, pangasius
• Mangosteen and durian trees, only on the island
• Garden Kitchen: fish hotpot, mangosteen salad, dried fish, durian ice cream, bánh pía
• Dishes for levels 42–54: purple bánh tét, fish-sauce hotpot, gift basket
• Friends: add farms you visit, swap gifts daily
• Helping hands: ask friends for goods your orders lack; helping pays coins
• Chat: reply to a message, quoted so all see who you answer
• Weekend village fair (Saturday and Sunday): ô ăn quan, rock-paper-scissors and jump rope; play well for titles and bronze, silver and gold avatar frames
• Village weddings: each weekend a family in the village holds a wedding; bring gifts to the feast
• Family: give friends roles like grandpa, grandma, dad, mom…; family gifts are bigger and helping family pays more
• Chickens, ducks, buffalo and cows sometimes give meat. New Smoke Loft (level 18): smoked sausage, lime-leaf dried chicken, beef jerky, smoked buffalo, duck in fermented tofu
6 new village projects for veteran farmers (levels 45–60):
• Concrete bridge on the island: everything there is faster
• Co-op cold storage: more barn space
• Waste sorting point: beds and fruit trees sometimes give double
• Eco-tourism homestay: one more order slot, dish orders pay more
• Weather station: the drying yard dries faster, rain wets less grain
• Commune library: the city truck pays more
• New folk-tale avatars: Chú Cuội, Thạch Sanh, Cô Tấm, Thánh Gióng, the buffalo boy, Mai An Tiêm
• To-do list: every chore on both banks, what finishes next, and buildings against their limits; tap a line to go there
• The shop now says when a building is maxed out (3 warehouses, 1 drying yard)
• Watch an ad to swap a special order you do not like (3 a day)
• Seed, fish and workshop cards show the market price
• Workshops can now be removed, like pens and ponds (no refund)
• Clearer Account section: sign in with Google or Apple to keep your farm on a new phone; a reminder after a purchase if you have not signed in
Thanks to everyone who sent feedback!
