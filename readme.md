# Panduan UI/UX Game Freefall (Dari Kahfiya untuk Wisnu & Raffasya)

Halo **Wisnu** dan **Raffasya**! 

Ini **Kahfiya Nur Gunami**. Aku sudah merapikan dan meng-audit seluruh aset visual, tata letak, serta sistem transisi UI/UX di proyek game **Freefall** kita. Semuanya sudah dipastikan berjalan lancar dan siap kalian pakai.

Aku menulis panduan ini khusus buat kalian berdua agar kalian bisa 100% utak-atik kodenya, menyambungkan audio, dan mengintegrasikan gameplay tanpa takut merusak keindahan visual (*layout*) yang sudah kita sepakati. Tolong dibaca baik-baik ya!

---

## ⚙️ Spesifikasi Awal Proyek
*   **Engine:** Godot 4.6 (Forward Plus).
*   **Physics:** Jolt Physics.
*   **Driver Rendering:** Vulkan (Forward Plus default). *Catatan: Driver d3d12 eksperimental yang kemarin bikin bug penanganan window di Windows sudah aku hapus dari project.godot agar stabil.*
*   **Resolusi Layar:** Full HD (1920 x 1080) dengan mode Fullscreen secara default.

---

## 📂 Daftar Berkas UI/UX & Fungsinya
Biar rapi dan gampang di-maintain, aku sudah menamai ulang semua berkas menggunakan standar huruf kecil (*snake_case*). Berikut adalah pembagian berkasnya:

### 1. Menu Utama (Main Menu)
*   **[main_menu.tscn](file:///D:/Project%20Free%20Fall%20UI/main_menu.tscn)**: Tempat aku menata gambar latar belakang, logo game, shader post-processing (Vignette, Noise, Scanline), kontainer tombol, dan overlay sub-menu.
*   **[main_menu.gd](file:///D:/Project%20Free%20Fall%20UI/main_menu.gd)**: "Otak" menu utama. Di sini aku mengatur animasi booting, typewriter teks tombol, pergerakan selector kursor, dan layar bergetar (*screen shake*).

### 2. Pengaturan (Settings Menu)
*   **[settings_menu.tscn](file:///D:/Project%20Free%20Fall%20UI/settings_menu.tscn)**: Tampilan visual slider volume dan dropdown grafis.
*   **[settings_menu.gd](file:///D:/Project%20Free%20Fall%20UI/settings_menu.gd)**: Logika pengubah volume audio (`AudioServer`) dan setelan video (`DisplayServer`).

### 3. Kredit (Credits Menu)
*   **[credits_menu.tscn](file:///D:/Project%20Free%20Fall%20UI/credits_menu.tscn)**: Teks RichTextLabel berisi nama-nama lengkap tim pengembang kita (sudah aku perbaiki semua namanya agar lengkap dan tidak disingkat lagi).

### 4. Manajer UI Gameplay (Modular Gameplay UI)
*   **[game_ui_manager.tscn](file:///D:/Project%20Free%20Fall%20UI/game_ui_manager.tscn)** & **[game_ui_manager.gd](file:///D:/Project%20Free%20Fall%20UI/game_ui_manager.gd)**: Ini scene CanvasLayer gameplay modular yang sengaja aku buat khusus untuk mempermudah pekerjaan kalian. Di dalamnya sudah menyatu: HUD (HP, Skor, Ammo), Pause Menu (termasuk Settings), Game Over screen, dan Victory screen.

---

## 🛠️ Panduan Integrasi Teknis (Buat Wisnu & Raffasya)

### A. Cara Memasang File Suara Tombol (SFX) Asli
Wisnu, Raffasya, kalian tidak perlu membongkar logika kode pemutaran audio di bagian bawah. Aku sudah buatkan Dictionary **`SFX_LIST`** di bagian atas script menu utama:
1.  Buka **[main_menu.gd](file:///D:/Project%20Free%20Fall%20UI/main_menu.gd)**.
2.  Cari konstanta **`SFX_LIST`** di baris 98:
    ```gdscript
    const SFX_LIST = {
        "boot_rumble": "res://jumping_pad/pad_jump.wav",      # Ganti dengan suara boot asli kalian
        "logo_lock": "res://jumping_pad/pad_jump.wav",        # Ganti dengan suara kunci logo asli
        "impact_wood": "res://jumping_pad/pad_jump.wav",      # Ganti dengan suara benturan kayu asli
        ...
    }
    ```
3.  Kalian cukup mengganti path `"res://jumping_pad/pad_jump.wav"` dengan lokasi file suara asli kalian (misal: `"res://audio/click.wav"`). Fungsi `play_sfx` di bawahnya akan memuat suara baru tersebut secara otomatis.

### B. Cara Menghubungkan UI Gameplay ke Logika Game Kalian
Biar HUD, menu jeda, layar kalah, atau layar menang aktif di gameplay yang kalian buat:
1.  Instansiasi scene **[game_ui_manager.tscn](file:///D:/Project%20Free%20Fall%20UI/game_ui_manager.tscn)** ke dalam gameplay scene utama kalian.
2.  Panggil fungsi API publik yang sudah aku tulis dari script gameplay kalian seperti ini:
    ```gdscript
    # 1. Update HP (Darah) pemain (nilai 0.0 - 100.0, teranimasi mulus)
    $GameplayUI.update_hp(80.0)
    
    # 2. Update skor game
    $GameplayUI.update_score(1500)
    
    # 3. Update amunisi (peluru aktif, peluru cadangan)
    $GameplayUI.update_ammo(30, 90)
    
    # 4. Buka / tutup menu Pause secara manual
    $GameplayUI.show_pause_menu(true)
    
    # 5. Tampilkan layar Game Over (Kalah) beserta skor akhir
    $GameplayUI.show_game_over(skor_akhir)
    
    # 6. Tampilkan layar Victory (Menang) beserta skor akhir & jumlah bintang (1-3)
    $GameplayUI.show_victory(final_score, 3)
    ```

### C. Penyesuaian Tombol "EXIT" Baru & Skala Layout
*   Aku sudah menambahkan tombol kelima yaitu **EXIT** di bawah CREDITS.
*   Tombol visualnya ada di `main_menu.tscn` (`Button_4`) dan kodenya ada di `main_menu.gd` pada `_after_select_logic` indeks ke-4 yang memanggil `get_tree().quit()`. Jika kalian ingin mengubah transisinya sebelum keluar game, silakan ubah di fungsi tersebut.
*   **Pembaruan Ukuran Tombol & Sela Layout:** Supaya seluruh 5 tombol muat di layar 1080p dan tombol EXIT tidak keluar/terpotong di bawah layar, aku sudah merubah ukuran tombol menjadi **500x90** piksel (sebelumnya 580x118) dengan **GAP_TOMBOL = 20.0** (sebelumnya 50.0). Sekarang semua tombol terjamin muat dan terlihat proporsional!

### D. Penyetelan Ukuran Logo Game
*   Logo game "PROJECT FREE FALL" sudah aku perbesar menjadi **950x530** piksel agar terlihat megah dan aku posisikan di koordinat **(10, 10)** agar aman di pojok kiri atas (tidak terpotong keluar layar).
*   Jika kalian perlu menggesernya secara runtime, ganti koordinatnya di `_recalc_scaling` pada berkas **[main_menu.gd](file:///D:/Project%20Free%20Fall%20UI/main_menu.gd)**.

---

## 🐛 Catatan Perbaikan Bug Layar (Penting!)
Biar kalian tidak bingung kenapa ada beberapa baris kode baru di bagian pengaturan video:
1.  **Jeda Frame GPU (await process_frame):** Ketika mode diubah dari Fullscreen ke Windowed di Windows OS, mesin butuh jeda 1 frame sebelum merubah ukuran jendela. Aku menambahkan `await get_tree().process_frame` di `settings_menu.gd` agar perintah `DisplayServer.window_set_size` dan `window_set_position` tidak diabaikan oleh Windows OS.
2.  **Deteksi Jendela Fisik:** Aku mengganti pendeteksian resolusi dari `get_viewport().size` menjadi `DisplayServer.window_get_size()` agar ukuran jendela terdeteksi secara akurat, dan menambahkan mode `EXCLUSIVE_FULLSCREEN` pada pengecekan selected mode agar dropdown settings tidak salah baca.
3.  **Resizable Window:** Aku menyalakan `window/size/resizable=true` di `project.godot` agar jendela game diizinkan mengecil oleh Windows OS saat runtime.

---

Semangat buat kalian berdua, **Wisnu** dan **Raffasya**! Kalau ada bagian UI/UX yang kurang pas atau butuh aset visual/audio tambahan, langsung bilang ke aku saja ya, nanti aku siapkan.

Salam hangat,  
**Kahfiya Nur Gunami** (UI/UX Designer)
