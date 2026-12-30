<div align="center">

  <img src="assets/copland_logo.png" alt="NAVI Copland Eye Logo" width="140" />

  <h1>NAVI — Copland OS Enterprise // The Wired</h1>

  <p><strong>Asisten AI lokal &amp; offline dengan antarmuka bertema NAVI / Copland OS dari <em>Serial Experiments Lain</em>.<br/>Tanpa cloud. Tanpa filter. Berjalan penuh di perangkat Anda.</strong></p>

  <p><em>"Present day, present time. Hahahaha!"</em></p>

</div>

---

## Tampilan Aplikasi

### 1. Boot Splash — Copland OS Enterprise
Animasi boot 5-fase (*light slit*, *radial burst*, *Copland Eye*, *white flash*, hingga *concentric iris* &amp; 4 *wireframe 3D* berputar) yang tersinkronisasi dengan audio intro **"Present day... Present time! Hahahaha!"**.

<p align="center">
  <img src="docs/screenshots/boot_logo.png" alt="NAVI Boot Splash - Copland OS Enterprise Logo" width="49%" />
  <img src="docs/screenshots/boot_iris.png" alt="NAVI Boot Splash - Authorize User &amp; 3D Wireframes" width="49%" />
</p>

### 2. Ruang Utama &amp; Transmisi The Wired
Antarmuka gelap bernuansa **Copland OS** dengan panel kiri `LAYER 00 // SESSIONS`, quick prompt Bahasa Indonesia, indikator `WIRED ONLINE`, serta pengiriman pesan cepat (**Enter** untuk kirim, **Shift + Enter** untuk baris baru).

<p align="center">
  <img src="docs/screenshots/navi_home.png" alt="NAVI Home Screen - Present Day Present Time" width="49%" />
  <img src="docs/screenshots/navi_chat.png" alt="NAVI Chat - Lain The Wired Transmission" width="49%" />
</p>

### 3. Neural Models — Manajemen Model GGUF Lokal
Unduh, muat (*load*), atau impor model GGUF secara langsung, termasuk **Qwen 3 4B Abliterated** (ringan, fasih Bahasa Indonesia, *uncensored*), **Gemma 2 2B**, **Gemma 4 E4B Heretic**, dan lainnya.

<p align="center">
  <img src="docs/screenshots/navi_models.png" alt="NAVI Neural Models Screen" width="85%" />
</p>

---

## Fitur Utama

- **100% Offline &amp; Privat:** Berjalan lokal menggunakan engine `llama.cpp` (`llamadart`) — percakapan disimpan di perangkat dengan Hive dan tidak pernah dikirim ke server mana pun.
- **Boot Splash Copland OS Enterprise:** Port Flutter dari animasi boot `plymouth` milik [Senka07/copland-os](https://github.com/Senka07/copland-os) lengkap dengan *audio intro* Windows native (`winmm.dll`).
- **Live Token Streaming Tanpa Jeda:** Streaming langsung per-token (`_engine.generate`) dengan format native ChatML / Gemma / Llama 3 serta skip `<think>` otomatis pada Qwen 3 agar respon langsung mengalir.
- **Katalog &amp; Import Model GGUF:** Mendukung pengunduhan langsung dari Hugging Face atau import file `.gguf` lokal, dengan penyimpanan portabel di `Shared/models` jika tersedia.
- **Local OpenAI-Compatible API:** Server HTTP lokal bawaan di `http://127.0.0.1:4891/v1` (API Key: `local`) untuk integrasi ke tools atau IDE lain.
- **Single-Instance Launcher (Windows):** Proteksi di `windows/runner/main.cpp` dan `launch_ai.ps1` untuk mencegah proses ganda mengunci database Hive.

---

## Menjalankan dari Source Code (Windows)

### Prasyarat
- **Flutter SDK** (`^3.11.4` / Dart `^3.11.4`)
- **Visual Studio** dengan workload *Desktop development with C++*
- **Windows Developer Mode** aktif (untuk symlink plugin Flutter)

### Build &amp; Jalankan
```bash
git clone https://github.com/dvcdvcdd/NAVI-THE_WIRED.git
cd NAVI-THE_WIRED
flutter pub get
flutter build windows --release
```

Setelah build selesai, jalankan:
```text
build/windows/x64/runner/Release/portable_ai_flutter.exe
```

> **Catatan Model:** Folder `build/` dan file `.gguf` tidak ikut diunggah ke GitHub karena batas ukuran file. Di dalam aplikasi, buka tab **Neural Models** untuk mengunduh **Qwen 3 4B Abliterated** (~2.33 GB) atau impor file `.gguf` Anda sendiri.

---

## Kredit &amp; Lisensi

- Proyek ini dikembangkan di atas basis kode **[techjarves/Uncensored-Local-AI-Multiplatform](https://github.com/techjarves/Uncensored-Local-AI-Multiplatform)** (MIT License).
- Desain &amp; aset **Copland OS Enterprise** (logo `copland_logo.png` dan koreografi *boot splash*) diadaptasi dari **[Senka07/copland-os](https://github.com/Senka07/copland-os)** (MIT License, Copyright © 2026 Senka07).
- Diluncurkan di bawah **MIT License** — lihat file [LICENSE](LICENSE).

> *Disclaimer: Proyek penggemar non-komersial yang terinspirasi oleh anime **Serial Experiments Lain**. Jika Anda tidak ingin menyertakan klip audio `assets/present_day.mp3` pada repositori publik, Anda dapat menghapusnya atau menggantinya dengan file audio Anda sendiri.*
