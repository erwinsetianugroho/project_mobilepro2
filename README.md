# ubsi_sport

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


//markdown
# UBSI Sport Mobile App

Aplikasi pemesanan (*booking*) lapangan olahraga dan manajemen event berbasis Flutter & Supabase untuk mata kuliah Mobile Programming 2.

## Fitur Utama
- **Autentikasi Pengguna:** Login dan manajemen sesi pengguna.
- **Booking Lapangan:** Pemesanan berbagai jenis lapangan (Futsal, Badminton, Basket, Tenis, Voli, Padel) serta riwayat dan detail pemesanan.
- **Dashboard Admin:** Manajemen lapangan, manajemen event, riwayat pemasukan, dan ekspor laporan PDF.
- **Berbagi Info:** Bagikan detail booking/event langsung ke WhatsApp.

## Cara Menjalankan Proyek

1. **Clone repository ini**
   ```bash
   git clone https://github.com
   cd project_mobilepro2
   ```

2. **Siapkan file `.env`**
   Duplikat file `.env.example` menjadi `.env`, lalu isi dengan URL dan Anon Key proyek Supabase Anda:
   ```bash
   cp .env.example .env
   ```

3. **Install dependencies**
   ```bash
   flutter pub get
   ```

4. **Jalankan aplikasi**
   ```bash
   flutter run
   ```
