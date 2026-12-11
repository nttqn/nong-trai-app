# Lời nhắc tạo ảnh cho Làng Quê

## Cách làm

1. **Công cụ**: nên dùng **ChatGPT**, vì nó xuất được ảnh PNG nền trong suốt và giữ phong cách theo ảnh mẫu tốt. Gemini hay Midjourney cũng được; nếu ảnh ra nền trắng thì công cụ của mình tự xóa nền.
2. **Tạo ảnh mẫu trước**: tạo `nha_0` (nhà tranh) đầu tiên, sửa đến khi ưng phong cách thì thôi. Ảnh này sẽ là **ảnh mẫu**.
3. **Mỗi ảnh tiếp theo**: dán **ảnh mẫu** vào, rồi gõ:
   `Same art style, same camera angle and lighting as the attached image. ` + **PHONG CÁCH** + **lời nhắc riêng** của ảnh đó.
   Có thể xin 3–4 ảnh trong cùng một cuộc trò chuyện, nhưng cách 10–15 ảnh nên dán lại ảnh mẫu để phong cách không bị trôi.
4. **Lưu ảnh**: đặt tên file **đúng như cột "Tên file"**, đuôi png, jpg hay webp đều được. Bỏ vào thư mục `art_src/` của project.
5. Báo mình. Mình chạy `dart run tool/sprites.dart` để xóa nền, cắt viền thừa và thu nhỏ, rồi chỉnh kích cỡ, vị trí trong game.

Không cần làm đủ một lần: thứ nào chưa có ảnh, game vẫn tạm vẽ bằng code.

### Yêu cầu chung để ảnh khớp vào bản đồ

- Góc nhìn **isometric 2:1**: mặt đất là hình thoi, rộng gấp đôi cao.
- Mặt chính (cửa ra vào) quay về **phía dưới bên trái**.
- Chỉ **một vật** trên **nền trắng trơn hoặc trong suốt**. Không chữ, không khung viền, không bóng đổ lan ra nền.
- Thấy **trọn vẹn** vật, không bị cắt mép.
- **Cây, đồ trang trí, vật cản**: đứng thẳng trên đất, **không có bục/ô đất vuông bên dưới**, vì rải nhiều trên bản đồ trông sẽ như các khối gạch. Nhà, chuồng, xưởng thì có sân nền như đợt 1 là đẹp.
- Đợt 1 đã xong (trừ `bui`). Nếu muốn, làm lại `da`, `goc_cay`, `tre`, `rom_dong` theo lời nhắc mới (không có ô đất) cho đồng bộ.

### PHONG CÁCH (dán vào mọi lời nhắc)

```
Cute colorful casual mobile farm game asset, isometric 2:1 view (camera 30° from above, looking from the lower-left and lower-right equally), soft cel shading with gentle gradients, clean dark-brown outlines, warm sunny light from the top-left, rural northern Vietnam countryside theme, single object centered, isolated on a plain white background (transparent if possible), no text, no border, no cast shadow on the background, whole object visible.
```

---

## Đợt 1 — thấy ngay khi bắt đầu chơi (17 ảnh)

| Tên file | Lời nhắc riêng |
|---|---|
| `nha_0` | A small Vietnamese thatched-roof cottage with yellow mud-plaster walls, wooden door and a tiny porch, standing on a small square dirt yard (3x3 tile base). Door on the lower-left face. |
| `ruong` | One square flooded rice paddy plot seen as an isometric diamond: low earthen dike around the edge, shallow muddy-green water inside reflecting the sky. Empty, no plants. Flat, ground-level tile. |
| `luong` | One square vegetable bed plot as an isometric diamond: dark tilled brown soil with three raised furrows, empty, no plants. Flat, ground-level tile. |
| `lua_1` | Young rice seedlings, small bright green tufts planted in a neat 3x3 grid, plants only, no water, no ground. |
| `lua_2` | Growing rice plants, taller lush green clumps in a 3x3 grid, plants only, no ground. |
| `lua_3` | Ripe rice ready to harvest, golden-yellow stalks with heavy drooping grain heads in a 3x3 grid, plants only, no ground. |
| `rau_1` | Tiny water-spinach (rau muống) sprouts in 3 rows, plants only, no ground. |
| `rau_2` | Half-grown water spinach, leafy green clumps in 3 rows, plants only, no ground. |
| `rau_3` | Lush full-grown water spinach ready to pick, bushy green with hollow stems, 3 rows, plants only, no ground. |
| `ga` | One cute brown Vietnamese free-range chicken (gà ta) with red comb, standing, facing lower-left, full body. |
| `chuong_ga` | A chicken pen on a 2x2 tile base: packed sandy ground, low bamboo fence around it with a small gate at the front, a small thatched coop at the back corner, a wooden feed trough. No animals. |
| `bui` | A small wild bush with some weeds and tiny flowers (an obstacle to clear), standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `da` | A grey boulder with moss, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `goc_cay` | An old cut tree stump with roots and a few mushrooms, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `tre` | A dense clump of tall green Vietnamese bamboo, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `rom_dong` | A Vietnamese rice-straw stack (đống rơm), round haystack around a wooden pole, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `may_xay` | A small village rice-milling workshop on a 2x2 tile base: corrugated tin roof, plastered walls, a metal hopper on top, rice sacks by the door. Door on the lower-left face. |

## Đợt 2 — vật nuôi, ao, cây trồng, xưởng

> **Cây trồng (luống):** mỗi ảnh một giai đoạn, đính kèm ảnh `rau_1`/`rau_2`/`rau_3` cùng số làm mẫu bố cục để cây xếp đúng hình thoi và cùng cỡ.


| Tên file | Lời nhắc riêng |
|---|---|
| `vit` | One white Vietnamese duck with orange bill, standing, facing lower-left, full body. |
| `lon` | One plump pink pig, standing, facing lower-left, full body. |
| `trau` | One Vietnamese water buffalo (trâu), dark grey, big curved horns, standing, facing lower-left, full body. |
| `bo` | One brown-and-white dairy cow, standing, facing lower-left, full body. |
| `chuong_vit` | A duck pen on a 2x2 tile base: grassy ground with a small round pond inside, low bamboo fence with front gate, small thatched shelter at the back. No animals. |
| `chuong_lon` | A pig sty on a 2x2 tile base: muddy ground, brick low wall and wooden fence, small tiled-roof shed at the back, stone trough. No animals. |
| `chuong_trau` | A buffalo pen on a 2x2 tile base: dirt ground with a mud wallow, sturdy wooden fence with gate, tiled-roof shed at the back, hay. No animals. |
| `chuong_bo` | A cow barn yard on a 2x2 tile base: dirt ground, wooden fence with gate, tiled-roof shed at the back, hay trough. No animals. |
| `ao` | A Vietnamese fish pond on a 2x2 tile base: oval pond with earthen banks, blue-green water, lotus leaves and a pink lotus flower, a small wooden plank jetty at the front. No fish visible. |
| `lo_banh` | A rustic Vietnamese kitchen workshop on a 2x2 tile base: mud walls, red tile roof, brick chimney, a big black pot boiling bánh chưng on a wood fire outside. Door on the lower-left face. |
| `xuong_mia` | A small sugarcane press workshop on a 2x2 tile base: tin roof shed, a wooden sugarcane press with a wheel, bundles of purple sugarcane. |
| `xuong_ca` | A fish-sauce (nước mắm) workshop on a 2x2 tile base: thatched shed and several big wooden fermentation barrels and clay jars. |
| `cay_chuoi` | A banana tree with big leaves, no fruit, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cay_chuoi_qua` | The same banana tree with a hanging bunch of ripe yellow bananas. |
| `cay_xoai` | A mango tree, round green canopy, no fruit, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cay_xoai_qua` | The same mango tree full of ripe yellow-orange mangoes. |
| `cay_dua` | A tall coconut palm, no fruit, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cay_dua_qua` | The same coconut palm with a cluster of green coconuts. |
| `cay_buoi` | A pomelo tree, dense dark-green canopy, no fruit, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cay_buoi_qua` | The same pomelo tree with large round green-yellow pomelos. |
| `cay_vai` | A lychee tree, bushy canopy, no fruit, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cay_vai_qua` | The same lychee tree covered in clusters of red lychees. |
| `nep_1` | Young sticky-rice seedlings, small tufts with slightly darker blue-green leaves, planted in a neat 3x3 grid, plants only, no water, no ground. |
| `nep_2` | Growing sticky-rice plants, taller lush clumps with deep blue-green leaves, in a 3x3 grid, plants only, no ground. |
| `nep_3` | Ripe sticky rice ready to harvest, deep amber-orange stalks with heavy drooping grain heads (darker and more orange than ordinary golden rice), in a 3x3 grid, plants only, no ground. |
| `ngo_1` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_1`), all 9 plants identical and at the same growth stage: tiny corn sprouts with two or three small leaves. Plants only, no ground. |
| `ngo_2` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_2`), all 9 plants identical and at the same growth stage: knee-high leafy green corn stalks, no cobs yet. Plants only, no ground. |
| `ngo_3` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_3`), all 9 plants identical and at the same growth stage: tall corn stalks with long leaves, golden tassels on top and one ripe yellow corn cob on each stalk. Plants only, no ground. |
| `khoai_1` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_1`), all 9 plants identical and at the same growth stage: small sweet-potato sprouts with a few heart-shaped leaves. Plants only, no ground. |
| `khoai_2` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_2`), all 9 plants identical and at the same growth stage: spreading sweet-potato vines with many heart-shaped green leaves. Plants only, no ground. |
| `khoai_3` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_3`), all 9 plants identical and at the same growth stage: thick leafy sweet-potato vines with purple sweet potatoes peeking out of the soil at their base. Plants only, no ground. |
| `lac_1` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_1`), all 9 plants identical and at the same growth stage: small peanut sprouts with tiny oval leaves. Plants only, no ground. |
| `lac_2` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_2`), all 9 plants identical and at the same growth stage: bushy small peanut plants with little yellow flowers. Plants only, no ground. |
| `lac_3` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_3`), all 9 plants identical and at the same growth stage: mature peanut bushes with a few peanut pods visible at the roots. Plants only, no ground. |
| `dau_1` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_1`), all 9 plants identical and at the same growth stage: small mung bean sprouts. Plants only, no ground. |
| `dau_2` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_2`), all 9 plants identical and at the same growth stage: leafy green mung bean bushes. Plants only, no ground. |
| `dau_3` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_3`), all 9 plants identical and at the same growth stage: mung bean bushes hung with long dark-green bean pods. Plants only, no ground. |
| `mia_1` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_1`), all 9 plants identical and at the same growth stage: short purple sugarcane shoots with a few leaves. Plants only, no ground. |
| `mia_2` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_2`), all 9 plants identical and at the same growth stage: medium purple sugarcane canes with long green leaves. Plants only, no ground. |
| `mia_3` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_3`), all 9 plants identical and at the same growth stage: tall jointed purple sugarcane stalks with long arching green leaves. Plants only, no ground. |
| `ot_1` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_1`), all 9 plants identical and at the same growth stage: small chili sprouts. Plants only, no ground. |
| `ot_2` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_2`), all 9 plants identical and at the same growth stage: small chili bushes with tiny white flowers. Plants only, no ground. |
| `ot_3` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_3`), all 9 plants identical and at the same growth stage: chili bushes full of shiny red chili peppers. Plants only, no ground. |
| `dua_1` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_1`), all 9 plants identical and at the same growth stage: small watermelon sprouts. Plants only, no ground. |
| `dua_2` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_2`), all 9 plants identical and at the same growth stage: spreading watermelon vines with yellow flowers. Plants only, no ground. |
| `dua_3` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_3`), all 9 plants identical and at the same growth stage: watermelon vines each with one big round striped green watermelon. Plants only, no ground. |
| `cuc_1` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_1`), all 9 plants identical and at the same growth stage: small chrysanthemum sprouts. Plants only, no ground. |
| `cuc_2` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_2`), all 9 plants identical and at the same growth stage: green chrysanthemum bushes with closed buds. Plants only, no ground. |
| `cuc_3` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_3`), all 9 plants identical and at the same growth stage: chrysanthemum bushes covered in bright yellow flowers. Plants only, no ground. |

## Đợt 3 — nâng cấp nhà, công trình, trang trí

| Tên file | Lời nhắc riêng |
|---|---|
| `nha_1` | A traditional northern Vietnamese three-room brick house with red clay tile roof, wooden doors, a small brick-paved yard with a water jar, 3x3 tile base. Door on the lower-left face. |
| `nha_2` | A modern one-storey Vietnamese flat-roof concrete house painted pastel yellow, rooftop railing, glass windows, a small paved yard with potted plants, 3x3 tile base. |
| `nha_3` | A narrow two-storey Vietnamese tube house (nhà ống), pastel blue, balcony with flowers, red tile roof accent, small front yard with gate, 3x3 tile base. |
| `nha_4` | A beautiful Vietnamese garden villa, two storeys, red tile roof with curved eaves, white walls, wide porch, a garden with an ornamental pond and bonsai, 3x3 tile base. |
| `nha_kho_0` | A small rustic wooden farm storehouse (nhà kho) on a 2x2 tile base: plank walls, thatched roof, big double wooden door on the lower-left face, a few rice sacks and baskets by the door. |
| `nha_kho_1` | The same storehouse upgraded: red brick walls, red clay tile roof, wooden double door on the lower-left face, rice sacks and baskets by the door, 2x2 tile base. |
| `nha_kho_2` | A large Vietnamese brick granary/warehouse on a 2x2 tile base: taller brick walls, dark tile roof with a small vent, wide double door on the lower-left face, stacked rice sacks and a wooden cart outside. |
| `gieng` | A traditional village well with a round brick rim and a small tiled roof, a wooden bucket, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cong_lang` | A free-standing traditional northern Vietnamese village gate (cổng làng): two brick pillars and a curved red-tiled roof arch with upturned eaves, seen in isometric view with the arch opening facing the lower-left, so the road would pass through it from the lower-left to the upper-right. The gate is about three tiles wide and one tile deep. Standing directly on the ground: no base tile, no platform, no road, no grass or soil underneath, nothing around it. |
| `tram_bom` | A small irrigation pumping station: white concrete pump house with a tin roof, big pipes running into a canal, 2x2 tile base. |
| `tram_dien` | A small rural electrical transformer station: concrete posts, a grey transformer box and power lines, fenced, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `truong` | A Vietnamese village kindergarten: one-storey building painted yellow with colorful windows, red tile roof, a small playground with a slide and swing, Vietnamese flag on a pole, 3x2 tile base, the long side faces the lower-left. |
| `tram_y_te` | A commune health station: clean white one-storey building with a red cross sign (no text), blue roof, small garden, 2x2 tile base. |
| `cho_que` | A rural Vietnamese market: several open stalls with tiled roofs on wooden posts, baskets of vegetables, fruit and fish, 3x3 tile base. |
| `nha_van_hoa` | A village cultural house: one-storey hall with a red tile roof, columns at the front porch, a small square in front with a flagpole, 3x2 tile base, the long side faces the lower-left. |
| `dinh_lang` | A grand traditional Vietnamese communal house (đình làng): large wooden hall with a huge dark-tiled roof with upturned curled corners and dragon ornaments, red wooden columns, stone yard, 3x3 tile base. |
| `chum` | A large brown glazed clay water jar (chum) with a wooden lid and a coconut-shell ladle, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `bu_nhin` | A field scarecrow made of straw wearing a conical hat (nón lá) and an old shirt, on a wooden cross, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `hoa_dao` | A small Tết peach blossom tree (cây đào) covered in pink flowers, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cay_da` | A huge ancient banyan tree (cây đa) with a wide canopy and hanging aerial roots, standing directly on the ground: no base tile, no platform. |

## Đợt 4 — nội dung cấp 20–30

> Cây trồng: đính kèm `rau_N` (luống) hoặc `lua_N` (ruộng) cùng số làm mẫu bố cục, như đợt 2.

| Tên file | Lời nhắc riêng |
|---|---|
| `dautuong_1` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_1`), all 9 plants identical and at the same growth stage: small soybean sprouts. Plants only, no ground. |
| `dautuong_2` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_2`), all 9 plants identical and at the same growth stage: bushy green soybean plants with trifoliate leaves. Plants only, no ground. |
| `dautuong_3` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_3`), all 9 plants identical and at the same growth stage: mature soybean plants, leaves turning yellow, hung with fuzzy tan pods. Plants only, no ground. |
| `che_1` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_1`), all 9 plants identical and at the same growth stage: small young tea seedlings. Plants only, no ground. |
| `che_2` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_2`), all 9 plants identical and at the same growth stage: round clipped dark-green tea bushes. Plants only, no ground. |
| `che_3` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_3`), all 9 plants identical and at the same growth stage: round dark-green tea bushes covered in bright light-green new tea buds ready to pick. Plants only, no ground. |
| `tam_1` | Same layout, size and 3x3 arrangement as the attached image (`lua_1`), all 9 plants identical and at the same growth stage: young fragrant-rice (lúa tám) seedlings, thinner and slightly taller than ordinary rice, bright green. Plants only, no water, no ground. |
| `tam_2` | Same layout, size and 3x3 arrangement as the attached image (`lua_2`), all 9 plants identical and at the same growth stage: growing fragrant-rice plants, slender tall green clumps, taller than ordinary rice. Plants only, no ground. |
| `tam_3` | Same layout, size and 3x3 arrangement as the attached image (`lua_3`), all 9 plants identical and at the same growth stage: ripe fragrant rice, slender tall stalks with long drooping heads of thin elongated grains in a pale shimmering gold, lighter than ordinary rice. Plants only, no ground. |
| `cay_nhan` | A longan tree, wide dark-green canopy, no fruit, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cay_nhan_qua` | The same longan tree hung with clusters of small round tan-brown longan fruits. |
| `cay_hong` | A persimmon tree with an open canopy of glossy leaves, no fruit, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cay_hong_qua` | The same persimmon tree full of bright orange persimmons. |
| `de` | One white Vietnamese goat with small horns and a little beard, standing, facing lower-left, full body. |
| `chuong_de` | A goat pen on a 2x2 tile base: grassy ground, wooden fence with gate, a small raised wooden goat house with a tiled roof at the back, a hay rack. No animals. |
| `vuon_ong` | A bee garden on a 2x2 tile base: three wooden beehive boxes among yellow chrysanthemum flowers, low bamboo fence. No visible bees. |
| `xuong_dau` | A small Vietnamese tofu workshop on a 2x2 tile base: whitewashed walls, red tile roof, big grey clay pots of soy milk and wooden tofu presses by the door on the lower-left face. |
| `xuong_che` | A tea roasting and drying shed on a 2x2 tile base: mud walls, thatched roof, a big iron tea-roasting pan on a stove, round bamboo trays of drying tea and orange persimmons on trestles. |

## Đợt 5 — chó giữ nhà (không bắt buộc)

> `cho` là cái chuồng (**không vẽ chó** trong đó). Con chó là hai ảnh riêng: `cho_thuc` (đã cho ăn, đứng canh) và `cho_ngu` (đói, nằm ngủ). Tạo `cho_thuc` trước, rồi **đính kèm `cho_thuc`** khi tạo `cho_ngu` để cùng một con chó. Thiếu ảnh nào thì game tạm vẽ bằng code.

| Tên file | Lời nhắc riêng |
|---|---|
| `cho` | A small Vietnamese wooden dog kennel with a thatched roof and an arched dark doorway facing lower-right, a little clay food bowl in front, standing directly on the ground: no base tile, no platform. No dog. |
| `cho_thuc` | One cute Vietnamese village dog (chó ta): short tan-yellow coat, pointed upright ears, curled tail raised, alert happy face, standing on all four legs, facing lower-left, full body. |
| `cho_ngu` | The exact same dog as the attached image (same colors, size, style), now curled up lying on the ground asleep, eyes closed, tail wrapped around its body, facing lower-left, full body. |

## Đợt 6 — tư thế con vật (không bắt buộc, làm dần)

> Game đã tự làm con vật đi lại, cúi ăn, nhảy, nằm nghỉ bằng cách nghiêng/nén ảnh gốc. Ảnh tư thế dưới đây làm cho đẹp hơn: con nào có ảnh thì game tự dùng, con nào chưa có vẫn chạy bình thường.
>
> **Cách làm:** đính kèm ảnh gốc của chính con vật đó (ví dụ `ga.png`) rồi dán lời nhắc. Câu đầu lời nhắc bắt buộc giữ nguyên để con vật giống hệt ảnh gốc: cùng màu, cùng cỡ, cùng hướng nhìn xuống trái.

| Tên file | Lời nhắc riêng |
|---|---|
| `ga_an` | The exact same chicken as the attached image (same colors, size, style, facing lower-left), now bending its head down to peck at the ground, full body. |
| `ga_nam` | The exact same chicken as the attached image (same colors, size, style, facing lower-left), now sitting down on the ground resting with eyes closed, feathers fluffed, full body. |
| `vit_an` | The exact same duck as the attached image (same colors, size, style, facing lower-left), now bending its head down to dabble at the ground, full body. |
| `vit_nam` | The exact same duck as the attached image (same colors, size, style, facing lower-left), now sitting on the ground resting with eyes closed, head tucked a little, full body. |
| `lon_an` | The exact same pig as the attached image (same colors, size, style, facing lower-left), now with its snout down to the ground eating, full body. |
| `lon_nam` | The exact same pig as the attached image (same colors, size, style, facing lower-left), now lying down on its belly asleep with eyes closed, full body. |
| `trau_an` | The exact same water buffalo as the attached image (same colors, size, style, facing lower-left), now lowering its head to graze grass, full body. |
| `trau_nam` | The exact same water buffalo as the attached image (same colors, size, style, facing lower-left), now lying down on the ground resting with legs folded under, eyes half closed, full body. |
| `bo_an` | The exact same cow as the attached image (same colors, size, style, facing lower-left), now lowering its head to graze grass, full body. |
| `bo_nam` | The exact same cow as the attached image (same colors, size, style, facing lower-left), now lying down on the ground resting with legs folded under, eyes half closed, full body. |
| `de_an` | The exact same goat as the attached image (same colors, size, style, facing lower-left), now lowering its head to nibble grass, full body. |
| `de_nam` | The exact same goat as the attached image (same colors, size, style, facing lower-left), now lying down on the ground resting with legs folded under, full body. |

## Đợt 7 — biểu tượng nông sản (thay emoji chưa giống)

> Biểu tượng hiện trong Kho, đơn hàng, bong bóng "đã chín" trên bản đồ... Món nào có ảnh thì game tự dùng ảnh, chưa có thì vẫn dùng emoji.
>
> **Khác các đợt trước:** biểu tượng **không** dùng câu PHONG CÁCH ở trên (không cần góc isometric). Tạo `item_gao` hoặc `item_trung` trước làm **ảnh mẫu biểu tượng**, ưng rồi thì mỗi ảnh sau dán ảnh mẫu đó vào và gõ:
> `Same icon style, size and lighting as the attached image. ` + **PHONG CÁCH BIỂU TƯỢNG** + lời nhắc riêng.

### PHONG CÁCH BIỂU TƯỢNG

```
Cute colorful casual mobile farm game item icon, slight 3/4 front view from a little above, soft cel shading with gentle gradients, clean dark-brown outlines, warm light from the top-left, chunky readable shape that still reads at 32 pixels, single item centered and filling most of the square image, isolated on a plain white background (transparent if possible), no text, no border, no background circle, no cast shadow.
```

| Tên file | Lời nhắc riêng |
|---|---|
| `item_rom` | A tied bundle of golden dry rice straw, bound in the middle with a straw cord. |
| `item_nep` | A small woven bamboo basket of sticky-rice paddy: plump golden-white unhusked grains, with a few rice stalks lying across it. |
| `item_thoctam` | A small woven bamboo basket of fragrant jasmine paddy: slender long pale-gold unhusked grains, a sprig of fragrant rice stalk on top. |
| `item_rau` | A bunch of Vietnamese water spinach (rau muống): long hollow green stems with arrow-shaped leaves, tied with a strip of banana leaf. |
| `item_dau` | A small burlap sack open at the top, full of tiny round green mung beans, a few spilled in front. |
| `item_mia` | Two cut purple sugarcane stalks with visible joints, crossed, a few green leaves at the top. |
| `item_che` | A small handful of fresh green tea shoots: the bud plus two young leaves, bright light green. |
| `item_trungvit` | Two duck eggs, larger than chicken eggs, pale blue-green shell. |
| `item_suadaunanh` | A clear glass bottle of creamy pale-beige soy milk with a few soybeans beside it. |
| `item_suade` | A small metal milk can of fresh goat milk with a white goat-milk splash at the top. |
| `item_phan` | A woven bamboo basket filled with dark brown farmyard manure, a little straw sticking out. |
| `item_caro` | One tilapia fish (cá rô phi): grey-green body with faint dark vertical stripes, spiny dorsal fin. |
| `item_catram` | One grass carp (cá trắm): long torpedo-shaped body, olive-grey back, silver-yellow belly, big scales. |
| `item_cachep` | One common carp (cá chép): golden-bronze body, big scales, small barbels by the mouth. |
| `item_buoi` | A Vietnamese green pomelo: large round green-yellow fruit, slightly pear-shaped, with one leaf on the stem. |
| `item_vai` | A small cluster of lychees on a twig: bumpy bright red-pink skins, one peeled showing white flesh. |
| `item_nhan` | A cluster of longans on a twig: small round smooth tan-brown fruits, one peeled showing translucent white flesh. |
| `item_hong` | Two ripe orange persimmons with green four-petal calyx on top. |
| `item_cam` | A small burlap sack of light brown rice bran (cám) open at the top, fine powdery texture. |
| `item_banhda` | A round crispy Vietnamese rice cracker (bánh đa) sprinkled with black sesame seeds, slightly tilted. |
| `item_xoi` | A portion of sticky rice with peanuts (xôi lạc) on a piece of banana leaf. |
| `item_banhchung` | A square Vietnamese bánh chưng: wrapped in green dong leaves, tied with thin bamboo strings in a cross pattern. |
| `item_banhngo` | A few golden pan-fried corn cakes stacked on a little plate. |
| `item_duong` | A small clay bowl of light brown cane sugar crystals, a couple of sugar lumps beside it. |
| `item_keolac` | A few rectangular peanut brittle candy bars (kẹo lạc): golden caramel with whole peanuts. |
| `item_nuocmam` | A traditional glass bottle of amber Vietnamese fish sauce (nước mắm) with a small red cap. |
| `item_tuongot` | A small glass jar of bright red Vietnamese chili sauce with two red chilies beside it. |
| `item_chaca` | A few pieces of golden fried fish cake (chả cá) with fresh dill on top, on a small plate. |
| `item_dauphu` | Three white soft tofu blocks (đậu phụ) on a small round bamboo tray. |
| `item_chemat` | A clay teacup of golden tea with a little honey dipper resting on the saucer. |
| `item_hongsay` | A few flattened dried persimmons (hồng sấy), deep orange-brown, with a light sugar bloom. |
| `item_gaotam` | A small bowl of raw jasmine rice: long slender translucent white grains. |
| `item_com` | Green young rice flakes (cốm làng Vòng) wrapped in a lotus leaf, opened to show the bright green flakes. |
| `item_banhdauxanh` | A few small yellow square mung bean cakes (bánh đậu xanh) in a little paper box. |
| `item_banhcom` | A square green bánh cốm cake wrapped half-open in paper, showing the green outside and yellow mung-bean filling. |

## Đợt 8 — mặt đất, hồ sen, cầu, cây làng xa (không bắt buộc, làm dần)

Thiếu ảnh nào thì game vẫn vẽ phần đó bằng code. Hàng tre quanh bản đồ đã tự dùng ảnh `tre` có sẵn.

> **Ô đất (`dat_*`)**: mỗi ảnh là **một ô hình thoi**, bề mặt phẳng, phủ kín cả hình thoi. Ô sẽ được lát cạnh nhau hàng nghìn lần, nên **không viền, không bóng, không vật nổi**, màu đều từ mép này sang mép kia. Nên làm `dat_co_1` trước, gửi mình thử lát trên bản đồ; ưng rồi mới làm các ô khác.

| Tên file | Lời nhắc riêng |
|---|---|
| `dat_co_1` | One flat isometric 2:1 diamond ground tile completely filled with short lush green grass texture, even color right up to all four edges so it tiles seamlessly with copies of itself, a few tiny grass blades only. No outline, no border, no shadow, no objects, no soil edge or side faces: just the flat top surface, transparent outside the diamond. |
| `dat_co_2` | Same as `dat_co_1` (attach it as reference), same green and brightness, with a few tiny clover leaves scattered on the grass. Must tile seamlessly next to `dat_co_1`. |
| `dat_co_3` | Same as `dat_co_1` (attach it as reference), same green and brightness, with a very small patch of slightly lighter grass. Must tile seamlessly next to `dat_co_1`. |
| `dat_bai_boi` | Same flat diamond tile format as `dat_co_1` (attach it): pale yellow-green river-silt meadow, short sparse grass on light sandy soil, faint ripples. Seamless edges. |
| `dat_che` | Same flat diamond tile format as `dat_co_1` (attach it): a tea hillside seen from above, two neat rows of rounded dark-green tea bushes running across the diamond, soil between rows. Seamless edges. |
| `co_hoa` | A tiny clump of wild grass with two or three small white and yellow wildflowers, standing directly on the ground: no base tile, no platform. Very small, simple. |
| `ho_sen` | A large oval lotus pond seen in isometric 2:1 view from above (the oval is about 1.3 times wider than tall on screen), calm blue-green water, a narrow natural muddy-grass bank all around, many round lotus leaves and pink lotus flowers floating in clusters, a few reeds at the edges, maybe one small wooden plank jetty on the lower-left side. Flat ground-level object, transparent outside the pond bank. |
| `sen_1` | A small floating cluster of 3 round green lotus leaves with one pink lotus flower standing up from the water, seen from isometric view, no water around it (transparent). |
| `sen_2` | A small floating cluster of 2-3 round green lotus leaves only, no flower, seen from isometric view, no water around it (transparent). |
| `lau` | A clump of tall reeds and cattails growing at a pond's edge, standing directly on the ground: no base tile, no water around it. |
| `cau_go` | A rustic wooden plank bridge over a river, seen in isometric view, running from the upper-right down to the lower-left (3 tiles long, 1 tile wide), wooden railings on both sides, sturdy posts going down into the water. Bridge only: no river, no banks, transparent around it. |
| `cau_be_tong` | Same shape and direction as `cau_go` (attach it as reference) but a modern grey concrete village bridge with low concrete railings painted white and blue. Bridge only, transparent around it. |
| `cay_xa_1` | A big old Vietnamese banyan tree (cây đa) with a wide dense canopy and aerial roots, standing directly on the ground: no base tile, no platform. |
| `cay_xa_2` | A tall Vietnamese kapok tree (cây gạo) with bright red flowers on mostly bare branches, standing directly on the ground: no base tile, no platform. |
| `cay_xa_3` | A small group of 3 slender areca palm trees (cây cau) of different heights, standing directly on the ground: no base tile, no platform. |

## Đợt 9 — sân phơi thóc và quà lễ hội

Thiếu ảnh nào thì game vẫn vẽ tạm bằng code, nhưng bản vẽ code khá thô. Nên làm **`san_phoi` trước**, rồi đến 3 trạng thái của nó, vì người chơi thấy sân phơi hằng ngày. Đồ lễ hội làm dần, kịp trước **Tết cơm mới (16/11)** và **Tết Nguyên đán (30/1)** là đẹp.

> **Sân phơi**: cả 4 ảnh `san_phoi*` phải **cùng khung hình, cùng góc, cùng kích cỡ sân**, chỉ khác thứ nằm trên sân. Làm `san_phoi` trước rồi đính kèm nó làm mẫu cho 3 ảnh kia.

| Tên file | Lời nhắc riêng |
|---|---|
| `san_phoi` | An empty square drying yard (sân phơi thóc) paved with old red clay bricks in a neat grid, with a very low brick rim, a wooden grain rake (cào) lying on one corner, 2x2 tile flat base, nothing tall on it. Flat ground-level object. |
| `san_phoi_thoc` | Same yard as `san_phoi` (attach it as reference, same framing and size): golden rice grain (thóc) spread evenly over most of the yard in neat raked rows, the rake lying at the edge. |
| `san_phoi_bat` | Same yard as `san_phoi` (attach it): the spread rice grain fully covered by a blue plastic tarp, the tarp corners held down by a few old bricks. |
| `san_phoi_kho` | Same yard as `san_phoi` (attach it): dry golden rice grain with three full jute rice sacks tied at the top standing at the front edge of the yard. |
| `cay_neu` | A Vietnamese Tết cây nêu: a very tall thin bamboo pole with its green leafy top, red paper charms, a small round bamboo hoop and little bells hanging from the top, standing directly on the ground: no base tile, no platform. Tall and narrow. |
| `den_long` | A small wooden frame with three round red silk lanterns with golden tassels hanging from its top bar, standing directly on the ground: no base tile, no platform. |
| `cay_du` | A traditional village festival bamboo swing (cây đu): two tall A-shaped bamboo frames joined by a top bar, a long rope swing with a wooden seat, red ribbons tied at the top, standing directly on the ground, about two tiles wide and one tile deep: no base tile, no platform. |
| `gio_qua` | A round woven bamboo basket (thúng) full of tropical fruit: lychees, mangoes, plums, rambutans, standing directly on the ground: no base tile, no platform. |
| `chau_sen` | A big blue-and-white glazed ceramic pot with lotus leaves and two pink lotus flowers growing out of it, standing directly on the ground: no base tile, no platform. |
| `den_ong_sao` | A Vietnamese Mid-Autumn star lantern (đèn ông sao): a big red five-pointed star lantern made of cellophane on a bamboo frame with yellow tassels, mounted on a bamboo pole stuck in the ground: no base tile, no platform. |
| `coi_gia` | A traditional stone rice mortar (cối giã gạo) with a long wooden pestle leaning in it, a little white rice in the mortar, a small woven tray (nia) beside it, standing directly on the ground: no base tile, no platform. |

## Đợt 10 — tranh "Ký ức làng quê" (album 📖)

Mỗi ký ức là **một bức tranh cảnh đầy đủ**: có nền, có trời, **khung ngang tỉ lệ 4:3**. Khác các đợt trước, ở đây **không cần nền trong suốt** và công cụ của mình sẽ giữ nguyên nền. Tên file có tiền tố `ky_uc_`. Hai lá thư `thu_con` và `thu_chau` không cần tranh.

Chưa có tranh thì album hiện ô màu nâu ấm với biểu tượng, vẫn đọc được bình thường.

### PHONG CÁCH TRANH KÝ ỨC (dán vào mọi lời nhắc của đợt này)

```
A warm nostalgic illustration in the same cute colorful cel-shaded style as the attached farm game art, but as a full scene with background and sky, landscape 4:3 framing, soft golden afternoon light, gentle painterly textures, rural northern Vietnam village in the 1990s, simple friendly characters with no detailed faces, cozy and heartfelt mood, no text, no letters, no watermark, no border.
```

| Tên file | Lời nhắc riêng |
|---|---|
| `ky_uc_mua_dau` | A farmer in a conical hat holding up the first bundle of golden rice at harvest, sparrows over the paddy bank, rice field stretching to a bamboo hedge. |
| `ky_uc_don_dau` | An old grandmother chewing betel at a village gate smiling and handing coins to a young farmer who gives her a basket of fresh vegetables. |
| `ky_uc_ga_gay` | Dawn in the village: a red rooster crowing on top of a straw stack, morning cooking smoke rising from tiled roofs, pink sky. |
| `ky_uc_com_gao_moi` | A family meal on a bamboo mat: a steaming pot of white new rice, bowls, chopsticks, a mother scooping rice for a child, warm kitchen light. |
| `ky_uc_nha_ngoi` | Neighbours helping lay red clay roof tiles on a small village house, a father sitting on the porch smoking a bamboo water pipe, admiring the new roof. |
| `ky_uc_ao_ca` | Children sitting on a wooden plank jetty over a small pond behind a house, fishing with bamboo rods, bamboo shadows on the green water, summer noon. |
| `ky_uc_gieng_lang` | Women at a round brick village well in the early morning, drawing water with buckets and carrying it on shoulder poles, chatting. |
| `ky_uc_con_trau` | A little boy sitting on a water buffalo's back playing a bamboo flute in a green field at sunset, kites in the sky. |
| `ky_uc_phoi_thoc` | A family raking golden rice grain on a red brick drying yard in bright sun, dark rain clouds appearing at the edge of the sky, someone running with a blue tarp. |
| `ky_uc_cho_vang` | A yellow village dog wagging its tail running to greet someone arriving on an old bicycle at the end of a dirt lane. |
| `ky_uc_cong_lang` | An old moss-covered village gate with a curved tiled roof at dusk, elderly people sitting under a big tree beside it waiting, a dirt road leading in. |
| `ky_uc_hang_xom` | Neighbours harvesting rice together in a field for a sick family, sickles and rice bundles, everyone helping, warm community feeling. |
| `ky_uc_cho_phien` | A busy early-morning rural market: baskets of vegetables, bunches of bananas, trays of rice cakes, women in conical hats, a child holding a sweet. |
| `ky_uc_banh_chung` | Night before Tết: a family gathered around a big pot of bánh chưng boiling over a wood fire in the yard, children sleeping against their parents, glowing embers. |
| `ky_uc_tet_sum_vay` | The first morning of Tết: a family in new clothes in front of the ancestral altar with peach blossoms and a five-fruit tray, children holding red lucky envelopes. |
| `ky_uc_trung_thu` | Mid-Autumn night: children parading through a village lane with red star lanterns and a little drum, a full moon, a table with pomelo and mooncakes. |
| `ky_uc_com_moi` | A mother offering a bowl of new-harvest rice and green young rice flakes (cốm) on the family altar, autumn light through the window. |
| `ky_uc_truong_lang` | A small yellow village kindergarten with children reciting in class, grandmothers watching proudly through the gate. |
| `ky_uc_con_chau_ve` | A young couple with a small child arriving at the old parents' house with bags, grandparents welcoming them at the gate, a new house being built beside. |
| `ky_uc_hoi_dinh` | A spring festival at the village communal house (đình): young people on a tall bamboo swing, tug of war, elders on mats watching, red flags and drums. |
| `ky_uc_biet_thu` | A beautiful village garden house at sunset, with an old rice drying yard and an areca palm by the gate still kept the same as before. |
| `ky_uc_lao_nong` | Close view of an old farmer's weathered hands holding ripe rice ears, behind him the golden field and a calm sky, peaceful and proud. |
| `ky_uc_nong_thon_moi` | A modern Vietnamese countryside village at dusk: concrete lanes with street lights, a new school and clinic, but still bamboo hedges, rice fields and children flying kites. |

## Đợt 11 — các biểu tượng còn lại (cho đồng bộ với đợt 7)

Làm y như đợt 7: dán một biểu tượng đã có (ví dụ `item_gaotam`) làm ảnh mẫu, rồi gõ `Same icon style, size and lighting as the attached image. ` + **PHONG CÁCH BIỂU TƯỢNG** + lời nhắc riêng. Nhớ làm cả **`item_cam`** của đợt 7 (còn thiếu).

| Tên file | Lời nhắc riêng |
|---|---|
| `item_thoc` | A small woven bamboo basket full of golden unhusked rice grains (paddy), a few rice stalks lying across it. |
| `item_gao` | A small ceramic bowl heaped with clean white uncooked rice grains, a few grains spilled in front. |
| `item_ngo` | Two ears of yellow corn, one with the green husk pulled back showing plump kernels. |
| `item_khoai` | Two purple-skinned Vietnamese sweet potatoes, one cut showing yellow flesh. |
| `item_lac` | A small pile of peanuts in their tan wrinkled shells, one cracked open showing red-skinned nuts. |
| `item_ot` | A small bunch of bright red Vietnamese chili peppers with green stems. |
| `item_dua` | A round dark-green striped watermelon with a triangular slice cut out showing red flesh and black seeds. |
| `item_cuc` | A bunch of bright yellow chrysanthemum flowers (hoa cúc) with a few green leaves, tied with a red string. |
| `item_dautuong` | A small burlap sack open at the top, full of round pale-yellow soybeans, a few spilled in front. |
| `item_trung` | Three brown chicken eggs in a little nest of straw. |
| `item_thit` | A piece of fresh pork belly with pink meat and white fat layers, on a banana leaf. |
| `item_sua` | A glass bottle of fresh white cow milk with a blue cap, a little milk splash at the top. |
| `item_matong` | A small clay pot of golden honey with a wooden honey dipper dripping honey. |
| `item_tom` | Two big freshwater prawns (tôm càng) with long blue-grey claws, slightly curled. |
| `item_chuoi` | A hand of ripe yellow bananas with a few brown speckles. |
| `item_xoai` | A ripe golden-yellow Vietnamese mango with a green leaf on the stem. |
| `item_dua_xiem` | A green young coconut with the top cut open and a bamboo straw sticking out. |
| `item_nuocmia` | A tall glass of pale green sugarcane juice with ice and a slice of kumquat on the rim. |
| `item_sinhto` | A tall glass of thick orange mango smoothie with a straw and a mango slice on the rim. |
| `item_phomai` | A small round wheel of white goat cheese with one wedge cut out. |
| `item_chekho` | A small paper packet of dark-green dried rolled tea leaves, a few leaves spilled in front. |

## Đợt 11 (bản 1.1): tranh ký ức "Đêm trăng rằm"

Cùng kiểu với đợt 10: một bức tranh cảnh đầy đủ, khung ngang 4:3, giữ nguyên nền. Lưu vào `art_src/ky_uc_trang_ram.png`. Khi chưa có tranh, game hiện nền sepia kèm biểu tượng 🌕.

| Tên file | Mô tả (thêm sau phần style chung của đợt 10) |
|---|---|
| `ky_uc_trang_ram` | A full-moon night in a Vietnamese village yard: a big round moon over bamboo tops, a family on a straw mat in the courtyard, the mother peeling a pomelo, a grandmother fanning with a palm-leaf fan telling stories to children, fireflies over the rice field beyond, warm lamplight from the house door, deep blue starry sky. |

## Đợt 12 (bản 1.3) — nội dung cấp 31–45

> Giống đợt 4: câu PHONG CÁCH ở đầu file + lời nhắc riêng. Cây trồng đính kèm `rau_N` (luống) hoặc `lua_N` (ruộng) cùng số làm mẫu bố cục. Chưa có ảnh nào thì game tạm vẽ bằng code, nên làm dần cũng được. Ưu tiên: `nha_tam`, `khung_cui`, `xuong_mut`, 3 cây, rồi tới cây trồng, cuối cùng là biểu tượng.

| Tên file | Lời nhắc riêng |
|---|---|
| `nghe_1` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_1`), all 9 plants identical and at the same growth stage: small turmeric shoots, two or three young lance-shaped leaves each. Plants only, no ground. |
| `nghe_2` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_2`), all 9 plants identical and at the same growth stage: turmeric plants with tall broad upright glossy green leaves. Plants only, no ground. |
| `nghe_3` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_3`), all 9 plants identical and at the same growth stage: mature turmeric plants, leaves yellowing at the tips, bright orange turmeric roots peeking out of the soil at the base. Plants only, no ground. |
| `dau_tam_1` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_1`), all 9 plants identical and at the same growth stage: small mulberry cuttings with a few heart-shaped leaves. Plants only, no ground. |
| `dau_tam_2` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_2`), all 9 plants identical and at the same growth stage: low mulberry bushes with broad bright-green leaves. Plants only, no ground. |
| `dau_tam_3` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_3`), all 9 plants identical and at the same growth stage: lush mulberry bushes thick with big leaves ready to pick, a few dark purple mulberries. Plants only, no ground. |
| `coi_1` | Same layout, size and 3x3 arrangement as the attached image (`lua_1`), all 9 plants identical and at the same growth stage: young sedge (cói) shoots, thin round green stems standing straight up out of the water. Plants only, no water, no ground. |
| `coi_2` | Same layout, size and 3x3 arrangement as the attached image (`lua_2`), all 9 plants identical and at the same growth stage: tall dense clumps of thin straight round green sedge stems, taller than rice. Plants only, no ground. |
| `coi_3` | Same layout, size and 3x3 arrangement as the attached image (`lua_3`), all 9 plants identical and at the same growth stage: very tall mature sedge, straight stems turning olive-tan with small brown flower tufts at the tips, ready to cut for weaving mats. Plants only, no ground. |
| `nep_cam_1` | Same layout, size and 3x3 arrangement as the attached image (`lua_1`), all 9 plants identical and at the same growth stage: young black sticky rice seedlings, green with a purplish tint at the base. Plants only, no water, no ground. |
| `nep_cam_2` | Same layout, size and 3x3 arrangement as the attached image (`lua_2`), all 9 plants identical and at the same growth stage: growing black sticky rice, green clumps with dark purple stems and leaf edges. Plants only, no ground. |
| `nep_cam_3` | Same layout, size and 3x3 arrangement as the attached image (`lua_3`), all 9 plants identical and at the same growth stage: ripe black sticky rice (nếp cẩm), golden-brown stalks with heavy drooping heads of very dark purple-black grains. Plants only, no ground. |
| `cay_cam` | An orange tree (cam), round dense glossy dark-green canopy, no fruit, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cay_cam_qua` | The same orange tree hung with many round bright orange oranges. |
| `cay_mit` | A big jackfruit tree, thick trunk, wide dark-green canopy, no fruit, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cay_mit_qua` | The same jackfruit tree with several huge spiky yellow-green jackfruits hanging straight from the trunk and the thick branches. |
| `cay_cau` | A tall slender areca palm (cây cau) with a thin grey ringed trunk and a small crown of feathery fronds at the top, no nuts, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cay_cau_qua` | The same areca palm with a big bunch of oval green-and-orange areca nuts hanging under the crown. |
| `nha_tam` | A silkworm-rearing house on a 2x2 tile base: an airy open-sided thatched shed on wooden posts, inside it wooden racks stacked with large round flat bamboo trays (nong) covered in green mulberry leaves and small white silkworms, a basket of mulberry leaves by the entrance. |
| `khung_cui` | A traditional Vietnamese silk-weaving house on a 2x2 tile base: whitewashed walls, red tile roof, a big wooden hand loom on the porch of the lower-left face with red silk cloth on it, a basket of pale yellow cocoons and a spinning wheel beside it, a rolled sedge mat leaning on the wall. |
| `xuong_mut` | A small countryside jam and sweets kitchen on a 2x2 tile base: mud walls, thatched roof, an open clay stove with a big copper pan of orange jam in front on the lower-left face, rows of glass and clay jars on a wooden shelf, bundles of turmeric drying. |

Biểu tượng (cách làm như đợt 7: dán ảnh mẫu, gõ `Same icon style, size and lighting as the attached image. ` + **PHONG CÁCH BIỂU TƯỢNG** + lời nhắc riêng):

| Tên file | Lời nhắc riêng |
|---|---|
| `item_nghe` | A few knobby turmeric roots, one broken open showing bright orange flesh. |
| `item_la_dau` | A small bundle of fresh green heart-shaped mulberry leaves tied with a straw string. |
| `item_coi` | A bundle of long dried olive-tan sedge stems tied in the middle. |
| `item_nepcam` | A small woven basket of dark purple-black unhusked sticky rice grains. |
| `item_ken` | A small pile of oval pale-yellow silk cocoons. |
| `item_luon` | A curled slippery brown-olive rice-field eel. |
| `item_caqua` | A dark grey snakehead fish with a long body and spotted sides. |
| `item_camvinh` | Two round green-orange Vietnamese oranges with a leaf, one cut in half showing juicy orange segments. |
| `item_mit` | A big spiky yellow-green jackfruit with a few yellow jackfruit bulbs in front of it. |
| `item_cau` | A small bunch of oval green-and-orange areca nuts with a betel leaf. |
| `item_tinhbotnghe` | A small glass jar of bright yellow turmeric powder with a wooden spoon. |
| `item_to` | A skein of shiny pale golden raw silk thread. |
| `item_chieu` | A rolled-up woven sedge mat with a red and green pattern. |
| `item_lua_to` | A folded bolt of shiny red silk cloth with a subtle pattern. |
| `item_chaoluon` | A bowl of rice porridge with eel pieces, herbs, chili and fried shallots on top. |
| `item_mutcam` | A small glass jar of glossy candied orange peel strips. |
| `item_nghematong` | A small jar of golden honey mixed with turmeric, a few turmeric roots beside it. |
| `item_mitsay` | A small paper bag of crispy golden dried jackfruit chips, a few spilled in front. |
| `item_xoinepcam` | A small round mound of purple black sticky rice on a banana leaf, sprinkled with coconut shreds. |
| `item_suachuanepcam` | A small glass cup of white yogurt topped with dark purple black sticky rice and a spoon. |
| `item_cakho` | A small black clay pot of caramelized braised fish in a dark brown glossy sauce with black pepper and chili. |
| `item_trap_cuoi` | A red lacquered Vietnamese wedding gift box (tráp ăn hỏi) with a golden double-happiness pattern, areca nuts and betel leaves on top. |

## Đợt 13 (bản 1.5, tuỳ chọn) — người dân đi lại trong làng

Hiện game vẽ người bằng code. Nếu muốn đồng bộ với tranh, tạo các ảnh dưới đây (cách làm như đợt 1: dán ảnh mẫu, gõ câu mở đầu + **PHONG CÁCH** + lời nhắc riêng). Mỗi ảnh là **một người, đứng/đi nghiêng về phía dưới bên trái** (giống hướng các con vật), toàn thân, không có ô đất bên dưới. Mình sẽ thêm nhún nhảy khi đi.

| Tên file | Lời nhắc riêng |
|---|---|
| `nguoi_ganh` | A cute chibi Vietnamese farmer in a conical hat (nón lá) and brown peasant clothes walking toward the lower-left, carrying a bamboo shoulder pole (đòn gánh) with a round woven basket of golden rice hanging from each end. Whole figure, standing directly on the ground, no base tile. |
| `nguoi_xe_dap` | A cute chibi Vietnamese girl in a white áo bà ba and conical hat riding an old green bicycle toward the lower-left, a basket of pink and yellow flowers on the front. Whole figure and bicycle, no base tile. |
| `nguoi_chan_vit` | A cute chibi Vietnamese duck herder in a conical hat and indigo clothes walking toward the lower-left, holding a long thin bamboo pole with a small red cloth tied at the tip. Person only (no ducks), no base tile. |
| `be_thoi_sao` | A cute chibi Vietnamese village boy in a white shirt and dark shorts sitting astride (legs apart, as if riding an animal), facing the lower-left, playing a bamboo flute. Boy only, nothing under him, no base tile. |
| `nguoi_cay_lua` | A cute chibi Vietnamese woman in a conical hat and brown clothes with rolled-up trousers, bent over at the waist transplanting rice seedlings, a bunch of green seedlings in her hand, facing the lower-left. Person only, no water, no base tile. |
| `nguoi_cuoc_dat` | A cute chibi Vietnamese farmer in a conical hat and brown clothes swinging a hoe over his shoulder, facing the lower-left. Person only, no base tile. |
| `tre_tha_dieu` | A cute chibi Vietnamese village kid (about 8 years old, no hat, short black hair, brown shirt, blue shorts, barefoot) running toward the lower-left, one hand raised up behind holding a thin kite string (string only, no kite). Whole figure, no base tile. |
| `tre_chay` | Another cute chibi Vietnamese village kid (about 7 years old, no hat, short black hair, green shirt, blue shorts, barefoot) running toward the lower-left, happily waving one arm up in the air. Whole figure, no base tile. |

(`tre_tha_dieu`, `tre_chay` thêm sau: diều vẫn vẽ bằng code, nối dây từ tay đứa trẻ.)

## Đợt 14 (bản 1.6) — Hầm chứa (công trình trả phí)

Đã có ảnh (2026-11-19).

| Tên file | Lời nhắc riêng |
|---|---|
| `ham_chua` | A Vietnamese countryside storage cellar on a 2x2 tile base: low thick walls of reddish-brown laterite stone blocks half sunk into a grassy earth mound, an arched wooden door with iron studs on the lower-left face, a small curved terracotta tile hood over the door, big clay jars (chum) and rice sacks stacked beside the door, a bit of moss on the stones. Cosy and sturdy, a little special-looking (premium building). |

## Đợt 15 (bản 1.8) — đồ trang trí mới và quà sự kiện tuần

Chưa có ảnh thì game vẽ tạm bằng code. Nên làm trước những thứ người chơi hay đặt nhiều: `hang_rao`, `duong_gach`, `cong_ngo`, `gian_hoa`, `cot_den`.

> `hang_rao` và `duong_gach` sẽ được đặt **nối nhau thành hàng**, nên phải **vừa khít đúng 1 ô**, không thò ra ngoài hình thoi. `duong_gach` là **mặt phẳng sát đất**, không có chiều cao. `hang_rao` chạy dọc theo **cạnh từ trên-trái xuống dưới-phải** của ô (song song cạnh dưới bên phải của hình thoi), nằm ở giữa ô.

| Tên file | Lời nhắc riêng |
|---|---|
| `hang_rao` | A short section of Vietnamese woven bamboo fence (one tile long), running from upper-left to lower-right across the middle of the tile, thin bamboo posts and two horizontal rails with split bamboo woven between, about knee high, standing directly on the ground: no base tile. |
| `duong_gach` | One square tile of old red clay brick paving seen as a flat isometric diamond: bricks in a staggered pattern with pale mortar lines, a little moss between some bricks. Completely flat, ground level, fills the diamond exactly. |
| `chong_tre` | A Vietnamese bamboo daybed (chõng tre) with four short legs, a blue ceramic teapot and two small cups on it, standing directly on the ground: no base tile. |
| `cong_ngo` | A small Vietnamese village house gate (cổng ngõ): two cream plaster pillars with a little curved red terracotta tile roof on top, old wooden double doors between them, facing the lower-left, standing directly on the ground: no base tile. |
| `gian_hoa` | An arched wooden trellis covered with bright magenta bougainvillea (hoa giấy) flowers and green leaves, standing directly on the ground: no base tile. |
| `cot_den` | A slim old village street lamp post: grey metal pole with a curved arm and a small warm-yellow glass lamp hanging from it, standing directly on the ground: no base tile. Tall and narrow. |
| `ao_sen` | A small square lotus pond on a 2x2 tile base: a low grey stone rim, clear blue-green water, round lotus leaves and three pink lotus flowers. Ground-level, nothing tall. |
| `cay_mai` | A Vietnamese yellow apricot blossom tree (cây mai vàng) in a brown glazed ceramic pot, small and bushy, branches covered with bright yellow five-petal flowers, standing directly on the ground: no base tile. |
| `hon_non_bo` | A Vietnamese rockery (hòn non bộ) in a low oval stone basin of water: a tall craggy grey rock mountain with a tiny banyan tree on its peak, a thin trickle of waterfall, a little pagoda figurine, standing directly on the ground: no base tile. |
| `bo_lua` | A big golden sheaf of ripe rice stalks tied in the middle with a red cloth band, standing upright directly on the ground: no base tile. |
| `o_ga` | A round straw nest with a plump brown mother hen sitting on it, two white eggs peeking out at the front, directly on the ground: no base tile. |
| `gian_bau` | A small square bamboo trellis (giàn) on four posts with green gourd vines on top and several pale green bottle gourds hanging down under it, standing directly on the ground: no base tile. |
| `thuyen_nan` | A Vietnamese round woven bamboo basket boat (thuyền thúng / thuyền nan) resting on the grass, dark brown with a tar coating, a wooden paddle leaning on it: no base tile. |
| `binh_gom` | A tall Bát Tràng blue-and-white ceramic vase with painted patterns and a bunch of red and yellow flowers in it, standing directly on the ground: no base tile. |
| `xe_bo` | A Vietnamese ox cart, two tiles long: a wooden cart with two big spoked wheels loaded with jute rice sacks, pulled by a brown ox with curved horns facing the lower-right, standing directly on the ground: no base tile. |

## Đợt 16 (bản 1.9) — người chèo đò và hai em bé

Một đánh giá 4★ chê người dân vẽ bằng code (nhất là người chèo đò). Ba ảnh này thay nốt những người còn vẽ bằng code. Cách làm như đợt 13 (dán ảnh mẫu, câu mở đầu + **PHONG CÁCH** + lời nhắc riêng). `tre_tha_dieu` và `tre_chay` dùng lời nhắc ở đợt 13.

| Tên file | Lời nhắc riêng |
|---|---|
| `thuyen_cheo` | A small Vietnamese wooden river sampan (thuyền ba lá) seen in the same isometric 3/4 view, the boat lying diagonally from upper-left to lower-right, dark brown wood, a few round woven baskets of vegetables and rice in the middle, and a cute chibi Vietnamese boatman in a conical hat (nón lá) and brown clothes standing at the upper-left end, pushing a long bamboo pole down into the water. Boat and boatman only: no water, no base tile. |
| `tre_tha_dieu` | (xem đợt 13) |
| `tre_chay` | (xem đợt 13) |


## Đợt 17 (bản 1.10) — nhà thờ họ và hai kho mới

Đã có ảnh (2026-11-24). Nhà chính có thêm kiểu thứ 6 (chỉ nhà chính, nhà con cháu dừng ở Biệt thự), nhà kho thêm 2 cấp. Cách làm như đợt 3 (cùng phong cách, cùng góc nhìn).

| Tên file | Lời nhắc riêng |
|---|---|
| `nha_5` | A grand traditional Vietnamese three-bay ancestral house (nhà thờ họ ba gian) on a 3x3 tile base: dark ironwood columns, a wide front veranda, a heavy curved dark-red terracotta tile roof with upturned dragon-tail eave corners, carved wooden doors, a stone-paved front yard with two big blue-and-white ceramic planters holding ornamental trees, a small incense altar by the steps. Dignified and old. |
| `nha_kho_3` | A Vietnamese concrete storehouse (kho bê tông) on a 2x2 tile base: pale grey rendered concrete walls, a flat roof with a low parapet, a big green metal roller-shutter door on the lower-left face, a few jute rice sacks and a hand cart by the door. |
| `nha_kho_4` | A large Vietnamese village co-operative depot (kho tổng) on a 2x2 tile base: two-storey cream-yellow plastered walls with a plain wooden sign board above a wide double sliding door on the lower-left face, a corrugated red metal roof with a skylight, stacked rice sacks, wooden crates and baskets of produce outside. Bigger than the other warehouses. |

## Đợt 18 — công trình nông thôn mới đợt 2

Đã có ảnh (2026-11-27). Cách làm như đợt 3 (cùng phong cách, cùng góc nhìn, có đế ô đất như các công trình nông thôn mới cũ). "Đèn đường năng lượng mặt trời" không cần ảnh (đèn vẽ bằng code dọc đường làng).

| Tên file | Lời nhắc riêng |
|---|---|
| `tram_nuoc` | A small Vietnamese village clean-water station (trạm cấp nước sạch) on a 2x2 tile base: a tall pale-blue cylindrical steel water tower on four grey legs at the back, a low white pump house with a blue door and a corrugated tin roof in front, blue pipes running along the ground to a little concrete settling tank with clear water. |
| `khuyen_nong` | A Vietnamese agricultural extension office (trạm khuyến nông) on a 2x2 tile base: a single-storey pale-green plastered building with a red tiled hip roof and a green sign board, in front a small demonstration plot with neat rows of young seedlings and a tiny white label stake, a watering can and a sack of seed by the door. |
| `htx` | A Vietnamese agricultural co-operative (hợp tác xã nông nghiệp) on a 3x2 tile base: a long cream warehouse with a corrugated grey tin roof and a big brown sliding door on the lower-left face, a small red-tiled office at the right end, a red sign board, stacked rice sacks and a hand-drawn cart in front. |
| `san_bong` | A village sports ground (sân thể thao thôn) on a 3x3 tile base: a flat green football pitch with white lines, centre circle and two small white goals at the ends, a red flag with a yellow star on a pole at one corner, a volleyball net post at the side, a white ball on the grass. Flat, no buildings. |
| `buu_dien` | A Vietnamese commune post office (bưu điện văn hóa xã) on a 2x2 tile base: a single-storey warm-yellow building with a red tiled hip roof, a blue glass door and window frames on the lower-left face, a blue "BƯU ĐIỆN" style sign board without readable text, a yellow post box on a short pole by the door, a bench and a potted plant. |

## Đợt 19 — Vựa lúa (công trình trả phí)

Đã có ảnh (2026-11-27). Cùng phong cách, góc nhìn như `ham_chua` (đợt 14). Có ảnh thì `tool/iap_icons.ps1` tự làm luôn icon gói `vua_lua`.

| Tên file | Lời nhắc riêng |
|---|---|
| `vua_lua` | A traditional Vietnamese raised rice granary (vựa lúa) on a 2x2 tile base: a dark wooden floor on short stilts resting on flat stones, inside it a huge round woven-bamboo rice bin (cót) heaped with golden paddy, a thick golden thatched hip roof on four wooden corner posts, a small bamboo ladder at the front, jute rice sacks and a round winnowing basket beside it. Bigger and richer-looking than the cellar (premium building). |

## Đợt 20 — chân dung 12 bà con (mục Bà con)

✅ Đã có đủ 12 ảnh (30/11/2026). Đây là **chân dung**, không phải vật isometric: không dùng đoạn PHONG CÁCH ở trên, thay bằng đoạn này, dán ảnh `nguoi_*` đã có làm ảnh mẫu nét vẽ:

```
Cute colorful casual mobile farm game character portrait, head and shoulders, facing the viewer with a slight three-quarter turn, soft cel shading, clean dark-brown outlines, warm sunny light, rural northern Vietnam, friendly expression, the head fills about two thirds of a square picture, centered, isolated on a plain white background (transparent if possible), no text, no border, no frame.
```

| Tên file | Lời nhắc riêng |
|---|---|
| `nv_ba_tu` | A kind grandmother about 70, grey hair in a bun with a brown velvet headscarf, wrinkled smiling eyes, dark brown áo bà ba, a smudge of flour on her cheek. |
| `nv_ong_sau` | An old fisherman about 75, tanned, short white beard, faded blue shirt, a conical nón lá pushed back, a fishing net over one shoulder. |
| `nv_co_lan` | A cheerful market woman about 35, black hair tied low, floral-print blouse, checkered scarf around the neck. |
| `nv_chu_bay` | A sturdy carpenter about 45, short black hair, moustache, grey work shirt with rolled sleeves, a pencil behind his ear. |
| `nv_anh_hai` | A strong young farmer about 25, sunburnt, short messy hair, faded green shirt, a bright grin, a blade of straw between his teeth. |
| `nv_chi_ba` | A gentle young woman about 24, long black hair in one plait over the shoulder, pale pink áo bà ba, nón lá hanging at her back. |
| `nv_bac_nam` | A dignified old orchard keeper about 68, white hair, long thin white beard, dark brown traditional shirt, holding a ripe pomelo near his chest. |
| `nv_thay_minh` | A village teacher about 50, neat greying hair, round glasses, white shirt with a pen in the pocket, warm patient smile. |
| `nv_co_hoa` | A veterinary worker about 30, hair in a ponytail, light-green work coat, stethoscope around the neck, holding a fluffy yellow chick. |
| `nv_truong_thon` | A village head about 58, side-parted greying hair, dark jacket over a white shirt, holding an old hand loudspeaker, earnest smile. |
| `nv_be_na` | A lively girl about 8, two pigtails with red ribbons, missing one front tooth, yellow T-shirt, big laugh. |
| `nv_chu_tam` | A ferryman about 48, full black beard, tanned, worn indigo shirt, checkered khăn rằn scarf, calm half smile. |

## Đợt 21 (bản 1.15) — biểu tượng 11 món chế biến mới

✅ Đã có đủ 11 ảnh (01/12/2026). Cách làm như đợt 7 (dán một ảnh `item_*` đã có làm mẫu + **PHONG CÁCH BIỂU TƯỢNG** + lời nhắc riêng).

| Tên file | Lời nhắc riêng |
|---|---|
| `item_banhkhoai` | Three golden crispy deep-fried sweet potato cakes (bánh khoai) with visible orange sweet potato sticks in the batter, stacked on a piece of banana leaf. |
| `item_banhchuoi` | Two flat golden-brown Vietnamese fried banana cakes (bánh chuối), fan-shaped, one cut open showing creamy yellow banana, on a banana leaf. |
| `item_nomrau` | A small plate of Vietnamese water spinach salad (nộm rau muống): curly thin-split green stems with crushed peanuts and red chili slices. |
| `item_trungmuoi` | A small brown clay jar of salted duck eggs, with one egg cut in half in front showing a deep orange yolk and white. |
| `item_nuocduahau` | A tall clear glass of bright red watermelon juice with a small wedge of watermelon on the rim and a straw. |
| `item_ruocca` | A round bowl heaped with fluffy golden-brown fish floss (ruốc cá), a sprig of dill on top. |
| `item_chebuoi` | A glass cup of Vietnamese pomelo sweet soup (chè bưởi): translucent pale-green cubes and yellow mung beans in a clear syrup, coconut cream on top. |
| `item_tomchua` | A glass jar of Huế pickled shrimp (tôm chua): orange-red whole shrimps with red chili and galangal slices, cloth-tied lid. |
| `item_tracuc` | A small white porcelain cup of pale golden chrysanthemum tea with two yellow chrysanthemum flowers floating in it. |
| `item_vaisay` | A small woven bamboo tray of dried lychees: wrinkled reddish-brown round shells, one peeled showing dark amber flesh. |
| `item_longnhan` | A small wooden bowl full of dried longan flesh (long nhãn): glossy amber-brown ring-shaped pieces. |


## Đợt 22 — Cù lao bên sông, bản A (20 ảnh)

✅ Đã có đủ 20 ảnh. Thứ tự ưu tiên khi đó: `lo_keo`, `ben_do`, 4 ảnh cây, 3 ảnh sen, rồi biểu tượng, cuối cùng là cảnh.

**Công trình, cây, cảnh:** như đợt 4 (dán một ảnh cùng loại đã có làm mẫu, câu mở đầu + **PHONG CÁCH** + lời nhắc riêng). Cây dán `cay_vai`, xưởng dán `xuong_mut`, sen dán `rau_N` cùng số.

| Tên file | Lời nhắc riêng |
|---|---|
| `lo_keo` | A small Mekong-delta coconut candy workshop on a 2x2 tile base: woven nipa-palm walls and a thick nipa thatched roof, an open brick stove with a big iron pan of pale coconut candy in front on the lower-left face, a pile of green and brown coconuts, wooden trays of wrapped candies on a bench. |
| `ben_do` | A wooden ferry landing on a 2x2 footprint: a plank jetty on thick wooden posts, a short flight of wooden steps down to the water at the front, a little nipa-thatched shelter at the back corner, a mooring post with coiled rope, a plain wooden sign board without text. Standing directly in the water: no base tile, no water, no soil block underneath. |
| `cau_khi` | A Vietnamese monkey bridge (cầu khỉ) seen in the same isometric 3/4 view, running from upper-left to lower-right: a single thick bamboo trunk to walk on, a thin bamboo handrail, crossed bamboo poles holding it up at each end. Bridge only: no water, no base tile. |
| `dua_nuoc` | A clump of nipa palms (dừa nước) growing out of the water: long upright feathery dark-green fronds fanning out from the base, no trunk, one brown round fruit cluster low in the middle. Plants only: no base tile, no water. |
| `cay_chomchom` | A rambutan tree with a round dense dark-green crown and a short brown trunk, no fruit, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cay_chomchom_qua` | Same tree as the attached image (`cay_chomchom`), same size and shape, now full of bright red hairy rambutan clusters. |
| `cay_thanhlong` | A dragon fruit plant: long drooping green three-sided cactus arms spilling over the top of a short square concrete post like a fountain, no fruit, standing directly on the ground: no base tile, no platform. |
| `cay_thanhlong_qua` | Same plant as the attached image (`cay_thanhlong`), same size and shape, now with many bright pink dragon fruits with green scales at the ends of the arms. |
| `hoasen_1` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_1`), all 9 plants identical and at the same growth stage: one or two small round young lotus leaves lying flat. Plants only, no ground. |
| `hoasen_2` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_2`), all 9 plants identical: two round green lotus leaves raised on thin stalks, no flower. Plants only, no ground. |
| `hoasen_3` | Same layout, size and isometric diamond 3x3 arrangement as the attached image (`rau_3`), all 9 plants identical: round lotus leaves with one open pink lotus flower and one green seed pod. Plants only, no ground. |
| `dat_phu_sa` | Same flat diamond tile format as `dat_bai_boi` (attach it): fertile brown-green river silt with short soft grass, slightly darker and richer than the attached tile. Seamless edges. |

**Biểu tượng:** như đợt 7 (dán một ảnh `item_*` làm mẫu + **PHONG CÁCH BIỂU TƯỢNG** + lời nhắc riêng).

| Tên file | Lời nhắc riêng |
|---|---|
| `item_hatsen` | A green lotus seed pod with round seeds showing, a few peeled cream lotus seeds in front. |
| `item_chomchom` | Three bright red hairy rambutans, one opened showing translucent white flesh, a green leaf. |
| `item_thanhlong` | A bright pink dragon fruit with green scales, and a half showing white flesh with tiny black seeds. |
| `item_keodua` | A few wrapped coconut candies in white and green paper, one unwrapped pale-cream piece, a small coconut half behind. |
| `item_chomchomngam` | A glass jar of peeled white rambutans in clear syrup, cloth-tied lid, one red rambutan beside it. |
| `item_mutsen` | A small porcelain dish of sugar-coated white lotus seeds (mứt sen), a pink lotus petal beside it. |
| `item_nuocthanhlong` | A tall clear glass of vivid magenta dragon fruit juice with a slice of dragon fruit on the rim and a straw. |
| `item_chesen` | A blue-and-white bowl of sweet soup with longans stuffed with lotus seeds in a clear syrup (chè sen long nhãn). |

## Đợt 23 (bản 1.16) — ba cấp nhà kho mới (không bắt buộc)

✅ Đã có đủ 3 ảnh. Cách làm như đợt 17: dán `nha_kho_4` làm mẫu, câu mở đầu + **PHONG CÁCH** + lời nhắc riêng.

| Tên file | Lời nhắc riêng |
|---|---|
| `nha_kho_5` | A modern Vietnamese village cold-storage warehouse (kho lạnh) on a 2x2 tile base: white insulated metal panel walls with a pale-blue stripe, a low-pitched pale-blue metal roof, a big insulated sliding door slightly open on the lower-left face with a little cold mist at its foot, two round cooling fan units on the lower-right wall, a concrete apron with stacked plastic crates of vegetables and fruit. |
| `nha_kho_6` | A large inter-commune grain depot (kho liên xã) on a 2x2 tile base: a two-storey cream-yellow warehouse with a dark-red corrugated roof, one tall shiny silver grain silo with a conical top and a ladder standing at the back corner, a wide double door on the lower-left face with a small loading ramp, a hand cart and neat stacks of jute rice sacks outside. Bigger and richer than the attached warehouse. |
| `nha_kho_7` | A grand regional central depot (tổng kho vùng) on a 2x2 tile base: a tall two-storey brick-and-white warehouse with a traditional curved dark-red terracotta tile roof and upturned eave corners, two tall silver grain silos with gold-trimmed conical tops at the back, a covered loading dock with three doors on the lower-left face, a red flag with a yellow star on the roof ridge, heaps of rice sacks, fruit crates and baskets on a paved yard. The most impressive warehouse of the set, but still fitting the same 2x2 base. |

## Đợt 24 — biểu tượng 6 món mới (Xưởng đậu phụ, Bếp chè mứt)

✅ Đã có đủ 6 ảnh (03/12/2026). Cách làm như đợt 7 / đợt 21 (dán một ảnh `item_*` đã có làm mẫu + **PHONG CÁCH BIỂU TƯỢNG** + lời nhắc riêng). Lưu vào `assets/sprites/` đúng tên file.

| Tên file | Lời nhắc riêng |
|---|---|
| `item_tuongban` | A small brown glazed clay jar of Vietnamese fermented soybean sauce (tương Bần), the lid set aside, thick golden-brown sauce with visible soybeans inside, a few dry soybeans and a little sticky rice beside it. |
| `item_dauphunhoithit` | A small plate of Vietnamese tofu stuffed with minced pork (đậu phụ nhồi thịt): four golden fried tofu squares split and filled with pink-brown pork, glossy red tomato sauce over them, a sprig of green spring onion. |
| `item_suachuade` | Two small clear glass jars of thick white goat milk yoghurt (sữa chua dê), one with a little spoon in it, a tiny wooden goat-shaped tag tied with string on one lid. |
| `item_chengo` | A small bowl of Vietnamese sweet corn pudding (chè ngô): bright yellow corn kernels in a thick creamy sauce with a swirl of white coconut milk on top, an ear of corn beside the bowl. |
| `item_chechuoi` | A small bowl of Vietnamese banana in coconut milk (chè chuối): thick pale-yellow banana slices and clear tapioca pearls in white coconut milk, sprinkled with crushed roasted peanuts and sesame. |
| `item_banhflan` | A Vietnamese crème caramel (bánh flan) turned out on a small white plate: smooth pale-yellow custard with dark amber caramel running down its sides, a little crushed ice beside it. |

## Đợt 25 — Cù lao bên sông, bản B (18 ảnh)

✅ Đã có đủ 18 ảnh (05/12/2026), đã đưa vào game.

**Công trình, cây:** như đợt 22 (dán một ảnh cùng loại đã có làm mẫu, câu mở đầu + **PHONG CÁCH** + lời nhắc riêng). Cây dán `cay_chomchom`, bếp dán `lo_keo`, bè dán `ben_do`. Chạy `dart run tool/sprites.dart <tên>` cho từng ảnh.

| Tên file | Lời nhắc riêng |
|---|---|
| `be_ca` | A Mekong-delta floating fish farm raft (bè cá) on a long narrow 1x2 tile footprint, the long side running from upper-right to lower-left: a plank deck around a square net cage of dark green water in the middle, rows of blue plastic barrel floats under the deck edges, a tiny nipa-thatched hut with woven walls at the upper-right end, a hand net and a bucket on the deck. Floating directly on the water: no base tile, no water around it, no soil block underneath. |
| `bep_mv` | A Mekong-delta garden kitchen (bếp miệt vườn) on a 2x2 tile base: plank walls and a nipa-thatched roof, open on the lower-left face, a brick stove with a black clay hotpot steaming on it, a woven basket of spiky green durians and dark purple mangosteens beside it, dried fish hanging on a bamboo pole under the eave, a low wooden table with bowls. |
| `cay_mangcut` | A mangosteen tree: a dense cone-shaped crown of dark glossy green leaves, a short dark trunk, no fruit, standing directly on the ground: no base tile, no platform, no soil block underneath. |
| `cay_mangcut_qua` | Same tree as the attached image (`cay_mangcut`), same size and shape, now with many round dark-purple mangosteens with green caps hanging among the leaves. |
| `cay_saurieng` | A tall durian tree: a high narrow crown of green leaves with coppery-gold undersides, a straight grey-brown trunk, no fruit, standing directly on the ground: no base tile, no platform. A little taller than `cay_chomchom`. |
| `cay_saurieng_qua` | Same tree as the attached image (`cay_saurieng`), same size and shape, now with big spiky green durians hanging from the lower branches on short stalks. |

**Biểu tượng:** như đợt 7 (dán một ảnh `item_*` làm mẫu + **PHONG CÁCH BIỂU TƯỢNG** + lời nhắc riêng).

| Tên file | Lời nhắc riêng |
|---|---|
| `item_mangcut` | Two dark purple mangosteens with green caps, one cut open showing white segments inside. |
| `item_saurieng` | A big spiky green-yellow durian, a section opened showing creamy yellow pods. |
| `item_dieuhong` | A whole red tilapia (cá điêu hồng): pinkish-red body with silver belly, lying on a green banana leaf. |
| `item_catra` | A whole Mekong pangasius catfish (cá tra): long silver-grey body, smooth skin without scales, small whiskers, on a banana leaf. |
| `item_laucadieuhong` | A small Vietnamese hotpot (lẩu) of red tilapia: a clay pot of sour broth with fish pieces, tomato, pineapple and dill, a few green leaves beside it. |
| `item_goimangcut` | A small plate of Vietnamese mangosteen salad (gỏi măng cụt): white mangosteen segments with pink shrimp, crushed peanuts and herbs. |
| `item_khocatra` | Golden-brown dried pangasius fish fillets (khô cá tra) on a woven bamboo tray, one piece torn showing the flesh. |
| `item_kemsaurieng` | A cup of pale-yellow durian ice cream with two scoops, a small piece of durian pod beside it. |
| `item_banhpia` | Two round flaky Sóc Trăng mooncakes (bánh pía), one cut showing the yellow durian and mung bean filling with a salted egg yolk. |
| `item_banhtet` | A Vietnamese bánh tét lá cẩm: a log-shaped sticky rice cake wrapped in banana leaf tied with string, slices in front showing purple sticky rice, a yellow mung bean ring and pork in the middle. |
| `item_laumam` | A clay hotpot of Mekong fermented fish hotpot (lẩu mắm): dark golden broth with catfish pieces, eggplant and shrimp, a bunch of purple water lily stems beside it. |
| `item_gioqua` | A woven bamboo gift basket with a red ribbon, filled with coconut candies, a bánh pía, a small jar of candied lotus seeds and a few tropical fruits. |

## Đợt 26 (bản 1.19) — công trình nông thôn mới đợt 3 (6 ảnh)

✅ Đã có đủ 6 ảnh (06/12/2026), đã đưa vào game. Ảnh cầu lưu tên `cau_culao` (tên `cau_be_tong` đã là cầu bê tông đường làng từ đợt 8). Cách làm như đợt 18 (dán một ảnh công trình nông thôn mới cũ làm mẫu, ví dụ `buu_dien`, câu mở đầu + **PHONG CÁCH** + lời nhắc riêng, có đế ô đất như các công trình cũ). Riêng `cau_be_tong` làm như `cau_khi` (đợt 22): chỉ có cây cầu, không đế, không nước. Chạy `dart run tool/sprites.dart <tên>` cho từng ảnh.

| Tên file | Lời nhắc riêng |
|---|---|
| `cau_be_tong` | A small Vietnamese concrete village bridge (cầu bê tông nông thôn) over a canal, seen in the same isometric 3/4 view as the attached `cau_khi`, running from upper-left to lower-right: a flat pale-grey concrete deck wide enough for a motorbike, low white concrete railings with simple square posts on both sides, two square concrete piers underneath. Bridge only: no water, no base tile, no banks. About the same length as `cau_khi`. |
| `kho_lanh` | A Vietnamese co-operative cold storage (kho lạnh hợp tác xã) on a 2x2 tile base: a clean white insulated-panel building with a pale-grey corrugated metal gable roof, two light-grey roll-up doors on the lower-left face, a blue sign board without readable text, a grey cooling unit with a round fan on the right side wall, a few plastic crates of vegetables and fruit stacked by the door. |
| `thu_gom_rac` | A tidy Vietnamese village waste sorting point (điểm thu gom rác thải) on a 2x2 tile base: a concrete pad, a small open shed with a corrugated tin roof at the back holding a dark-brown compost heap, three lidded wheelie bins in front coloured green, yellow and blue, a green sign board without readable text, a broom and a wheelbarrow, a few potted plants. Clean, not dirty. |
| `du_lich` | A Mekong-delta eco-tourism homestay (khu du lịch sinh thái) on a 3x2 tile base: a bamboo-walled house with a thick thatched roof and a wooden veranda on the left two-thirds, a small lotus pond with pink lotus flowers and a little wooden footbridge on the right third, a red hammock strung between two posts in front, a low table with tea cups, a green sign board without readable text. Welcoming and green. |
| `tram_khi_tuong` | A small Vietnamese commune weather station (trạm khí tượng xã) on a 1x1 tile base with green grass: a white louvred instrument box (Stevenson screen) on four white legs, beside it a tall thin grey metal mast with spinning red wind cups and a wind vane on top, a white rain gauge cylinder on the grass. Small footprint, tall mast. |
| `thu_vien` | A Vietnamese commune library (thư viện xã) on a 2x2 tile base: a single-storey cream-yellow building with white columns along a front veranda, tall green-shuttered windows, a red tiled hip roof, a brown sign board without readable text above the wooden double door, a bookshelf cart and a reading bench with a few books outside, a frangipani tree beside it. |

## Đợt 27 (bản 1.19) — Gác bếp và thịt (10 ảnh)

✅ Đã có đủ 10 ảnh (06/12/2026), đã đưa vào game. Nên làm trước: `gac_bep`, rồi 4 loại thịt (emoji tạm 🍗/🥩 giống nhau), rồi 5 món.

**Xưởng:** như đợt 25 (dán `xuong_mut` làm mẫu, câu mở đầu + **PHONG CÁCH** + lời nhắc riêng, có đế ô đất 2x2). Chạy `dart run tool/sprites.dart gac_bep`.

**Biểu tượng:** như đợt 24 (dán một ảnh `item_*` đã có làm mẫu + **PHONG CÁCH BIỂU TƯỢNG** + lời nhắc riêng). Lưu vào `assets/sprites/` đúng tên file.

| Tên file | Lời nhắc riêng |
|---|---|
| `gac_bep` | A Vietnamese northern-highland smoke kitchen (gác bếp) on a 2x2 tile base: dark smoke-stained wooden plank walls and a thick thatched roof, open on the lower-left face, inside a low hearth of three stones with a small fire, above it a bamboo rack hung with strips of dark red smoked buffalo meat and links of red sausages (lạp xưởng), a thin wisp of grey smoke from under the roof ridge, a stack of firewood and a woven basket beside the wall. |
| `item_thitga` | A raw whole chicken leg and a breast fillet on a small banana leaf, pale pink-beige skin, clean and fresh. |
| `item_thitvit` | A raw duck breast with its creamy skin side up and a duck leg on a small banana leaf, deeper pink-red meat than chicken. |
| `item_thittrau` | A thick slab of raw dark-red water-buffalo meat, lean with almost no fat, on a small wooden board, a sprig of lemongrass beside it. |
| `item_thitbo` | A raw beef steak with fine white marbling, bright red, on a small wooden board, a few black peppercorns beside it. |
| `item_lapxuong` | A small bundle of Vietnamese smoked sausages (lạp xưởng): four shiny dark-red links tied with a strip of bamboo string, white fat flecks visible, hanging from a short bamboo stick. |
| `item_khoga` | A small round bamboo tray of Vietnamese shredded dried chicken (khô gà lá chanh): golden-orange shreds glossy with chili, thin slivers of green kaffir lime leaf and a few red chili slices scattered on top. |
| `item_thittraugacbep` | Several dark brown-red sticks of Vietnamese smoked buffalo meat (thịt trâu gác bếp) bundled on a banana leaf, one torn open showing fibrous meat, a small dish of chẩm chéo dipping salt with red chili beside it. |
| `item_khobo` | A small plate of Vietnamese beef jerky (khô bò): thin red-brown strips glossy with chili and sugar, sprinkled with sesame seeds, a few strands of green papaya beside it. |
| `item_vitnauchao` | A small clay pot of Vietnamese duck stewed in fermented tofu (vịt nấu chao): pieces of duck and taro in a thick creamy orange-tan sauce, a few green herbs on top, a small dish of chao (fermented bean curd) beside the pot. |

## Đợt 28 (bản 1.19) — ảnh đại diện nhân vật cổ tích (6 ảnh, không bắt buộc)

✅ Đã có đủ 6 ảnh (06/12/2026), đã đưa vào game (cắt vuông, giữ nền). Nhân vật cổ tích Việt Nam do mình tự vẽ (không dùng nhân vật truyện tranh có bản quyền như Tí, Sửu, Dần, Mẹo). Chưa có ảnh thì game ẩn các ô này trong bảng chọn ảnh đại diện; có ảnh tới đâu hiện tới đó. Cách làm: dán `nv_be_na` làm mẫu + **PHONG CÁCH** + câu dưới đây. Ảnh vuông, nhân vật bán thân ở giữa, nền một màu ấm (không trong suốt), vì ảnh được cắt tròn. Lưu vào `art_src/` rồi chạy `dart run tool/sprites.dart <tên>`.

Câu chung: *Square avatar portrait, head and shoulders of one character centred, friendly smile, looking at the viewer, a soft plain warm-coloured background filling the square, same painted style as the attached picture, no text.*

| Tên file | Lời nhắc riêng |
|---|---|
| `av_chu_cuoi` | Chú Cuội from the Vietnamese moon legend: a cheerful young village man with a small topknot and brown peasant shirt, sitting under a stylised banyan tree with a big round full moon behind him, deep-blue night background. |
| `av_thach_sanh` | Thạch Sanh, the kind woodcutter hero: a strong young man with long hair tied back, simple brown tunic, an axe over his shoulder and a little bow on his back, forest-green background. |
| `av_co_tam` | Cô Tấm: a gentle young country girl in a brown áo tứ thân with a yellow yếm, black hair in a headscarf (khăn mỏ quạ), holding a small yellow thị fruit, soft pink background. |
| `av_thanh_giong` | Thánh Gióng as a brave boy hero: iron helmet and armour, holding a bamboo stalk, a hint of an iron horse's head beside him, warm orange background. Heroic but cute, not scary. |
| `av_be_chan_trau` | A buffalo-herder child: a smiling boy in a nón lá and shorts sitting on a water buffalo's back, playing a bamboo flute, light-green paddy background. |
| `av_mai_an_tiem` | Mai An Tiêm from the watermelon legend: a young man in simple clothes holding a big striped watermelon cut open to show red flesh, sea-blue background. |

## Đợt 29 (bản 1.19.0) — cá mới và món mới (8 ảnh)

Chưa có ảnh thì game dùng emoji. Cách làm như đợt 25 (dán `item_catra` làm mẫu + **PHONG CÁCH BIỂU TƯỢNG** + lời nhắc riêng). Lưu vào `art_src/` rồi chạy `dart run tool/sprites.dart <tên>`.

| Tên file | Lời nhắc riêng |
|---|---|
| `item_cache` | A whole Vietnamese walking catfish (cá trê): dark olive-brown smooth body without scales, long whiskers, flat head, on a green banana leaf. |
| `item_ech` | Two plump green-brown Vietnamese rice-field frogs (ếch đồng) sitting on a lotus leaf, cute but realistic. |
| `item_cabasa` | A whole Mekong basa catfish (cá basa): plump pale silver-white body, smooth skin without scales, short whiskers, rounder belly than a cá tra, on a banana leaf. |
| `item_calang` | A whole Vietnamese hemibagrus river catfish (cá lăng): long pinkish-grey body, long whiskers, a tall dorsal fin, on a banana leaf. |
| `item_catrenuong` | A grilled walking catfish (cá trê nướng) on a bamboo grill clamp, charred golden-brown skin, a small dish of ginger fish sauce and some herbs beside it. |
| `item_canhchuabasa` | A bowl of Vietnamese sour soup with basa fish (canh chua cá basa): clear orange-red broth with fish pieces, tomato, pineapple, bean sprouts and green herbs on top. |
| `item_echxaosaot` | A small plate of frog stir-fried with lemongrass and chili (ếch xào sả ớt): golden pieces glossy with sauce, chopped lemongrass, red chili slices and green leaves. |
| `item_laucalang` | A clay hotpot of hemibagrus fish hotpot (lẩu cá lăng): yellow turmeric broth with fish pieces, green dill and tomato, a plate of fresh greens beside it. |

## Đợt 30 (bản 1.19.0) — trang trí quà chợ nổi và mùa vụ (8 ảnh, không bắt buộc)

Chưa có ảnh thì game vẽ bằng code. Cách làm như đợt 15 (dán `thuyen_nan` làm mẫu + **PHONG CÁCH** + lời nhắc riêng, không đế ô đất, ô 1x1). Lưu vào `art_src/` rồi chạy `dart run tool/sprites.dart <tên>`.

| Tên file | Lời nhắc riêng |
|---|---|
| `beo_cho_noi` | A Mekong floating-market display pole (cây bẹo): a tall bamboo pole standing upright with a bunch of green leaves tied at the top and a few fruits hanging below it (a pineapple, a bunch of bananas, a pumpkin). |
| `xuong_ba_la` | A small Mekong three-plank wooden boat (xuồng ba lá) pulled up on the grass, dark brown wood, a wooden oar resting across it. |
| `khap_nuoc` | Two big dark-brown glazed clay water jars (khạp sành), one taller than the other, clear water inside the open mouths, a coconut-shell ladle on one rim. |
| `den_hoa_dang` | Three pink lotus-shaped paper lanterns (đèn hoa đăng) with a small candle glowing warm yellow in each, sitting on the ground. |
| `guong_nuoc` | A bamboo water wheel (guồng nước) on two posts over a short wooden trough, bamboo tubes around the rim, a little water spilling into the trough. |
| `co_hoi` | A tall wooden village festival flag pole with five-coloured triangular flags (red, yellow, green, blue, white) fluttering down one side, a small golden knob on top. |
| `den_keo_quan` | A Vietnamese paper revolving lantern (đèn kéo quân) on a short wooden post: a hexagonal red-and-yellow paper lantern glowing from inside, shadow figures of a horse rider on its paper walls. |
| `trong_hoi` | A big Vietnamese festival drum (trống hội) on a wooden A-frame stand: red-lacquered barrel, pale cowhide face with a red centre, gold studs on the rim, one drumstick resting on the stand. |
