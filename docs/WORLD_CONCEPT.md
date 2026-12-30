# WORLD CONCEPT & VISUAL ART BIBLE
## MYSTIC ISLAND: THE FORGOTTEN WORLD

### 1. Identitas Visual (*Visual Art Direction*)
- **Engine & Target**: Godot 4.4, GDScript, 2D Top-Down Adventure RPG, `1280 x 720` (Windows PC 64-bit, `GL Compatibility`).
- **Standar Resolusi Pixel (*Texel Density*)**:
  - **Base Tile Grid**: `16 x 16 px` (*nearest-neighbor*, `snap_2d_transforms_to_pixel = true`, kamera `zoom = 3.0` agar 1 *art pixel* = tepat 3x3 *screen pixels*, tajam tanpa pecah atau buram).
  - **Karakter (Player, NPC, Guard)**: `24 x 24 px` konsisten 1:1 dengan grid dunia, *outline* cokelat-indigo hangat (`#261E2A`), pencahayaan atas-kiri, dan *ground drop shadow*.
  - **Bangunan & Dekorasi**: Skala proporsional `48x40` hingga `112x88` dengan palet warna harmonis yang sama di seluruh aset.
- **Palet Warna Harmonis (*Vibrant Fantasy Palette*)**:
  - Padang rumput & hutan desa: `#569E48` (rumput utama), `#7AC25C` (highlight), `#346B3B` (bayangan), `#246E64` & `#5CF2FF` (hutan kuno mistik).
  - Jalan & arsitektur medieval: `#B88B5A` (jalan tanah), `#9C9490` (batu *cobblestone*), `#EDE0C2` (plester dinding), `#75492B` (balok kayu ek), `#BE4C38` (genteng terakota), `#426E9E` (genteng biru batu).
  - Air & cahaya atmosfer: `#2B8AD4` → `#9EE8FF` (sungai & air mancur), `#FFD46B` (lentera/obor `PointLight2D`), `#66F4FF` (rune kuno).

### 2. Konsep Pulau & Pembagian Wilayah (*Mystic Island*)
**Mystic Island** adalah pulau fantasi kuno yang terputus dari dunia luar oleh kabut waktu. Wilayah awal yang dapat dijelajahi pemain adalah **Ancient Village** beserta perbatasan **Ancient Forest**:

| Wilayah | Koordinat Dunia | Landmark & Fungsi |
| :--- | :--- | :--- |
| **1. Village Entrance (Selatan)** | `tx 32..40, ty 43..50` | Gerbang lengkung batu-kayu (*Village Entrance Arch*), lentera penyambut, dan penjagaan **Village Guard**. |
| **2. Village Center & Plaza** | `tx 30..42, ty 20..30` | Alun-alun batu *cobblestone*, **Animated Fountain** & **Sumur Kuno**, **Papan Quest**, dan **Village Elder Aldric**. |
| **3. NPC Gathering & Flower Garden** | `tx 29..43, ty 31..42` | Taman bunga mawar, lili biru, & marigold, bangku kayu, dan tempat berkumpul **Villager Lyra & Toma**. |
| **4. Village Inn & Blacksmith Avenue (Utara)** | `tx 18..42, ty 6..18` | **Moonlight Hearth Inn** (interior + **Innkeeper Mira**) dan **Ironforge Blacksmith** (interior + **Blacksmith Gorin**). |
| **5. Medieval Residential Lane (Barat)** | `tx 5..26, ty 8..38` | Rumah penduduk bergaya medieval (termasuk Rumah Studi Elder yang dapat dimasuki), jalan tanah, dan taman. |
| **6. Traditional Marketplace (Tenggara)** | `tx 40..54, ty 31..42` | Kios pasar berkanopi merah-krem & biru-emas, peti dagang, dan **Merchant Bram**. |
| **7. Silver River & Wooden Bridges** | `tx 56..61, ty 1..50` | Sungai beranimasi (*3-frame shimmering water*) dengan 2 jembatan kayu menuju hutan & taman bunga tepi sungai. |
| **8. Ancient Forest Outskirts (Timur)** | `tx 62..82, ty 2..49` | Pohon mistik bercahaya, **Monolit Rune Kuno**, spora *cyan*, *Moonlit Forest Herb*, dan penjagaan **Forest Scout & Guard**. |

### 3. Status Implementasi Roadmap (Phase 1–8)
- **Phase 1**: World Concept & Visual Art Bible (`docs/WORLD_CONCEPT.md`).
- **Phase 2**: Tileset 16x16 konsisten + *3-frame Animated Water*, *grass/dirt/stone/sand/flowers/bridges*.
- **Phase 3**: Ancient Village lengkap (*Village Center, Blacksmith, Marketplace, Village Inn, NPC Houses, Garden, Animated Fountain, Village Entrance Arch*).
- **Phase 4**: Character Design konsisten (*Main Character, Village Elder, Merchant, Blacksmith, Innkeeper, Villagers, Village Guards*).
- **Phase 5**: `AnimatedSprite2D` 6 animasi (*Idle, Walk, Run [Shift], Attack [Space], Interact [E], Hurt [H]*).
- **Phase 6**: Environment Animation (*Animated Water, Swaying Trees, Wind Streaks, Falling Leaves, Animated Fire, Day/Night Cycle [T], Weather System [R], PointLight2D*).
- **Phase 7**: Game UI lengkap (*Main Menu, Health Bar + Time/Weather HUD, Inventory, Quest Menu, Dialogue Box, Shop Interface, Pause Menu*).
- **Phase 8**: Integrasi penuh Godot 4 (`TileMapLayer`, `AnimatedSprite2D`, `CharacterBody2D`, `Area2D`, `CanvasLayer`, `PointLight2D`, JSON Save/Load).
