# Kamus Jepang

Kamus Jepang ↔ Indonesia / Inggris untuk macOS yang berjalan **offline**.
Tekan **⌥ Option + Spasi**, ketik, dan artinya langsung muncul.

<img width="360" height="330" alt="Screenshot 2026-12-14 at 21 03 24" src="https://github.com/user-attachments/assets/aa58d6e5-1024-4441-b5cb-b1975f892b4e" />
<img width="360" height="330" alt="Screenshot 2026-12-14 at 21 03 34" src="https://github.com/user-attachments/assets/56079029-210f-4385-b7fd-e8598251162f" />
<img width="360" height="330" alt="Screenshot 2026-12-14 at 21 03 47" src="https://github.com/user-attachments/assets/af0f7e53-67a8-460d-b052-3d98ec5f9d4e" />


## Fitur

- Cari lewat kanji, kana, romaji, bahasa Indonesia, atau bahasa Inggris
- Mengenali bentuk konjugasi (misalnya 見ます → 見る)
- Label kata umum, jenis kata, dan level JLPT N5–N1
- Tabel konjugasi bentuk biasa dan sopan, dengan suara
- Riwayat kata yang pernah dibuka
- Edit arti sendiri
- Pilihan bahasa arti (Indonesia / English) lewat menu bar

## Tombol

| Tombol | Fungsi |
|---|---|
| ⌥ Spasi | Buka atau tutup kamus |
| ↑ ↓ | Pilih hasil |
| ⏎ | Buka detail |
| ← / Esc | Kembali |
| ⌘ ← / ⌘ → | Ganti halaman |

## Struktur

Arsitektur MVVM dengan SwiftUI, AppKit, dan SQLite.

```
App/         jendela, tombol pintas, menu bar
Models/      data kata, bahasa, aturan konjugasi
ViewModels/  logika pencarian, riwayat, pagination
Views/       tampilan
Services/    database, riwayat, editan, suara
Utils/       pengolahan teks Jepang
```

## Menjalankan

1. Buka project di Xcode.
2. Unduh `kamus.sqlite` dari halaman **Releases**, lalu masukkan ke project
   (centang *Copy items if needed* dan target aplikasi).
3. Tekan **⌘ R**.

`kamus.sqlite` tidak disimpan di git karena ukurannya melebihi batas 100 MB GitHub.

## Sumber data

| Data | Sumber | Lisensi |
|---|---|---|
| Kata dan arti Inggris | [JMdict](https://www.edrdg.org/jmdict/j_jmdict.html) © EDRDG, melalui [jmdict-simplified](https://github.com/scriptin/jmdict-simplified) | [CC BY-SA 4.0](https://www.edrdg.org/edrdg/license.html) |
| Arti Indonesia | [JIDict](https://github.com/philiaspaceai/JIDict-yomitan) oleh Utawnyan dan Demonkzz | CC BY-NC 4.0 |
| Level JLPT | Jonathan Waller, melalui [yomitan-jlpt-vocab](https://github.com/stephenmk/yomitan-jlpt-vocab) | CC BY |

Data digabung dan diubah formatnya menjadi SQLite. Karena memuat data JIDict,
database ini **hanya untuk penggunaan nonkomersial**.

Arti kata bisa saja keliru. Untuk belajar, cocokkan dengan sumber lain.
