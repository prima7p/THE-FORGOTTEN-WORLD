# MYSTIC ISLAND: THE FORGOTTEN WORLD — Ancient Village

Game **2D Pixel Art Top-Down Adventure RPG** area **Ancient Village**, dibangun menggunakan **Godot Engine 4.4** dan **GDScript** untuk **Windows PC 64-bit** (`1280 x 720`, renderer ringan `GL Compatibility`).

Repository: https://github.com/prima7p/THE-FORGOTTEN-WORLD.git

## Cuplikan Layar (Screenshots)

### Main Menu
![Main Menu - MYSTIC ISLAND: Ancient Village](docs/screenshots/main_menu.jpg)

### Gameplay — Ancient Village
![Gameplay - Ancient Village Central Plaza](docs/screenshots/gameplay_ancient_village.png)

## Fitur Utama
- **Main Menu Beranimasi**: Latar ilustrasi senja fantasi (`1280 x 720`) dengan bintang berkedip, kunang-kunang emas & spora mistik *cyan*, dan efek *slow zoom*.
- **Dunia Ancient Village (`TileMapLayer`)**:
  - Alun-alun batu *cobblestone* dengan sumur kuno dan papan pengumuman quest.
  - Rumah penduduk medieval, penginapan **Moonlight Hearth Inn** (interior), dan toko senjata **Ironforge Smithy** (interior).
  - Pasar tradisional, taman bunga, sungai berkilau dengan 2 jembatan kayu, lampu jalan & obor menyala.
  - Area timur **Ancient Forest** dengan **Monolit Rune Kuno** dan pohon mistik bergoyang tertiup angin.
  - Atmosfer *twilight* hangat dengan kunang-kunang dan kelopak bunga melayang.
- **Sistem NPC Interaktif (`[E]`)**:
  - **Elder Aldric** (pemberi & penerima misi utama)
  - **Merchant Bram** (toko ramuan, roti, & misi pasar)
  - **Blacksmith Gorin** (toko senjata, perisai, & sepatu)
  - **Innkeeper Mira** (istirahat pulihkan HP penuh & simpan progress)
  - **Villagers** (Lyra, Toma, & Forest Scout Kael)
- **UI Kayu Hangat RPG**: Health Bar, Gold, ATK/DEF, Pelacak Quest, Indikator `[E]`, Inventory, Quest List, Dialogue Box, Shop Interface, dan Pause Menu.
- **Save / Load JSON**: Menyimpan posisi pemain, status interior, HP, Gold, item, perlengkapan terpasang, objek yang sudah diambil, dan progres kelima quest ke `user://ancient_village_save.json`.
- **Aset Agent Sprite Forge**: Folder terpisah `res://assets/forge_assets/` berisi *sprite sheet* transparan hasil proses *chroma-key* (`player_forge_sheet.png` dan `npcs_forge_sheet.png`).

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
| **E** | Bicara NPC, ambil item, masuk/keluar bangunan, periksa papan quest, sumur, & monolit |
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
│   ├── player/      # Player.tscn (CharacterBody2D + Camera2D zoom 3.2)
│   ├── npc/         # VillageElder, Merchant, Blacksmith, Innkeeper, Villager
│   ├── buildings/   # Houses, Inn, Blacksmith, MarketStall, Well, QuestBoard, Trees, Lamps, Monolith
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
