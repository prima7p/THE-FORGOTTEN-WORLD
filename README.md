# MYSTIC ISLAND: THE FORGOTTEN WORLD — Ancient Village

Game **2D Pixel Art Top-Down Adventure RPG** area **Ancient Village**, dibangun menggunakan **Godot Engine 4.4** dan **GDScript** untuk **Windows PC 64-bit** (`1280 x 720`, renderer ringan `GL Compatibility`).

Repository: https://github.com/prima7p/THE-FORGOTTEN-WORLD.git

## Cuplikan Layar (Screenshots)

### Main Menu
![Main Menu - MYSTIC ISLAND: Ancient Village](docs/screenshots/main_menu.jpg)

### Gameplay — Alun-Alun & Pasar Tradisional (Agent Sprite Forge 1x Pixel Art)
![Gameplay - Ancient Village Central Plaza & Market](docs/screenshots/gameplay_ancient_village_forge.png)

### Deretan Bangunan Desa — Cottage, Ironforge Blacksmith & Moonlight Hearth Inn
![Ancient Village Buildings Row](docs/screenshots/ancient_village_buildings.png)

### Hutan Kuno — Jembatan Sungai & Monolit Rune
![Ancient Forest Bridge & Rune Monolith](docs/screenshots/ancient_forest_monolith.png)

### Sistem Dialog Interaktif & Potret NPC
![NPC Dialogue with Elder Aldric](docs/screenshots/npc_dialogue_forge.png)

### Interior — Moonlight Hearth Inn
![Moonlight Hearth Inn Interior](docs/screenshots/inn_interior_forge.png)

## Fitur Utama
- **Main Menu Beranimasi**: Latar ilustrasi senja fantasi (`1280 x 720`) dengan bintang berkedip, kunang-kunang emas & spora mistik *cyan*, dan efek *slow zoom*.
- **Dunia Ancient Village (`TileMapLayer` + Agent Sprite Forge 1x Pixel Art)**:
  - Alun-alun batu *cobblestone* dengan air mancur animasi 3-frame, sumur kuno, dan papan pengumuman quest.
  - Rumah penduduk medieval (terakota & atap lumut), penginapan **Moonlight Hearth Inn** (interior), dan toko senjata **Ironforge Smithy** (interior).
  - Pasar tradisional (kios makanan & kios ramuan), taman bunga organik, gerbang masuk desa selatan, sungai animasi 3-frame dengan jembatan kayu, lampu jalan & obor api animasi.
  - Area timur **Ancient Forest** dengan **Monolit Rune Kuno** dan pohon roh bercahaya yang bergoyang tertiup angin.
  - **Siklus Siang/Malam (`[T]`) & Cuaca Dinamis (`[R]`)**: Pencahayaan `PointLight2D` pada 33 titik lampu/obor/monolit, efek hujan rintik, angin, kelopak bunga, dan kunang-kunang.
- **Sistem NPC Interaktif (`[E]`) dengan Potret Dialog Pixel Art**:
  - **Elder Aldric** (pemberi & penerima misi utama)
  - **Merchant Bram** (toko ramuan, roti, & misi pasar)
  - **Blacksmith Gorin** (toko senjata, perisai, & sepatu)
  - **Innkeeper Mira** (istirahat pulihkan HP penuh & simpan progress)
  - **Village Guards** (Guard Roland di Gerbang Selatan & Guard Marcus di Jembatan Timur)
  - **Villagers** (Lyra, Toma, & Forest Scout Kael)
- **UI Kayu Hangat RPG**: Health Bar, Gold, ATK/DEF, Indikator Waktu & Cuaca, Pelacak Quest, Indikator `[E]`, Inventory, Quest List, Dialogue Box, Shop Interface, dan Pause Menu.
- **Save / Load JSON**: Menyimpan posisi pemain, status interior, HP, Gold, item, perlengkapan terpasang, objek yang sudah diambil, dan progres kelima quest ke `user://ancient_village_save.json`.
- **Aset Agent Sprite Forge**: Folder terpisah `res://assets/forge_assets/` berisi aset true-1x hasil pipeline resmi (`master_still.py`, `pixel_look.py`, `route_media.py`, `snap_prop_sheet.py`, `extract_prop_pack.py`) untuk karakter Hero, 8 NPC + potret dialog, bangunan desa, pohon, landmark alun-alun, prop jalan/interior, dan tileset desa baru.

## Cara Menjalankan Project
- **Langsung main dari PowerShell**:
  ```powershell
  Godot_v4.4.1-stable_win64.exe --path "c:\Primada\THE-FORGOTTEN-WORLD"
  ```
- **Buka di Godot Editor** (lalu tekan **F5**):
  ```powershell
  Godot_v4.4.1-stable_win64.exe -e --path "c:\Primada\THE-FORGOTTEN-WORLD"
  ```

## Kontrol Permainan
| Tombol | Fungsi |
| :--- | :--- |
| **W / A / S / D** atau **Panah** | Berjalan 4 arah |
| **Shift** (tahan) | Berlari cepat (*sprint*) dengan efek debu |
| **Space** | Serangan tebasan pedang (*attack*) |
| **E** | Bicara NPC, ambil item, masuk/keluar bangunan, periksa papan quest, air mancur, sumur, & monolit |
| **T** | Ganti Siklus Waktu (Pagi/Siang → Senja → Malam) |
| **R** | Ganti Cuaca (Cerah → Berangin → Hujan Ringan) |
| **H** | Uji animasi *hurt* / terima damage |
| **I** / **Tab** | Buka / tutup Inventory & pasang perlengkapan |
| **Q** / **J** | Buka / tutup Quest List (Jurnal 5 Misi) |
| **ESC** | Buka / tutup Pause Menu (Save / Load JSON) |

## Daftar 5 Misi Utama
1. **Welcome to Ancient Village** — Berkenalan dengan warga desa / Papan Pengumuman Quest dan lapor ke Village Elder Aldric.
2. **Find the Missing Item** — Temukan *Elder's Mystic Amulet* di taman bunga tepi sungai barat daya jembatan.
3. **Help the Village Merchant** — Kumpulkan 2 *Merchant's Supply Parcel* dan serahkan pada Merchant Bram di Pasar Tradisional.
4. **Explore the Ancient Forest** — Seberangi jembatan kayu timur menuju *Ancient Forest*, periksa *Monolit Rune Kuno*, dan ambil *Moonlit Forest Herb*.
5. **Return to the Village Elder** — Laporkan penemuan dari *Ancient Forest* kembali kepada Village Elder Aldric untuk memperoleh *Ancient Rune Blade*.

## Struktur Folder
```text
res://
├── scenes/
│   ├── world/       # AncientVillage.tscn
│   ├── player/      # Player.tscn (CharacterBody2D + AnimatedSprite2D + Camera2D zoom 2.0)
│   ├── npc/         # VillageElder, Merchant, Blacksmith, Innkeeper, Villager, VillageGuard
│   ├── buildings/   # Houses, Inn, Blacksmith, MarketStall, Fountain, Well, Entrance, QuestBoard, Trees, Lamps, Monolith
│   └── ui/          # MainMenu, GameUI, DialoguePanel, InventoryPanel, QuestPanel, ShopPanel, PausePanel
├── scripts/
│   ├── player/      # player_controller.gd
│   ├── npc/         # npc_controller.gd, dialogue_ui.gd
│   ├── quest/       # quest_manager.gd, quest_ui.gd
│   ├── inventory/   # inventory_manager.gd, inventory_ui.gd, shop_ui.gd
│   └── systems/     # audio_manager.gd, game_state.gd, save_manager.gd, ancient_village_world.gd, ui_theme_helper.gd
├── assets/
│   ├── sprites/     # Sprite 2D Pixel Art, potret NPC, ikon item, main_menu_bg.png
│   ├── tilesets/    # village_tileset.png & village_tileset.tres
│   ├── audio/       # village_bgm.wav & efek suara SFX
│   └── forge_assets/# Aset baru dari Agent Sprite Forge (non-destruktif)
└── data/
    ├── quests/      # quests.json
    └── items/       # items.json
```
