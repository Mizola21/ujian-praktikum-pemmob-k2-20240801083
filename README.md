# Study Room Booking

Tugas Pemrograman Mobile minggu 10.

Nama: Muhammad Amizola Rahmandani
NIM: 20240801083

## Fitur
- 5 halaman: splash, daftar ruang (grid 2 kolom), detail dan form reservasi, ringkasan reservasi, profil dan pengaturan
- Navigasi pakai Navigation Drawer
- AppBar format `#083 | [Judul]` dengan tombol mode gelap
- Tema oranye dan bahasa default Indonesia (bisa ganti Inggris)
- Ambil data ruang dari API GET, pesan ruang pakai POST dengan NIM di judul, batal pakai DELETE
- Ambil koordinat lokasi pakai geolocator
- Simpan data ke file lokal `room_bookings.json`

## Hasil flutter test
```
00:00 +0: RoomBooking.fromJson bisa konversi json dari api
00:00 +1: hitungBooked menghitung jumlah ruang yg isBooked == true
00:00 +2: AppBar menampilkan #083 dan form nama pemesan tidak boleh kosong
00:02 +3: All tests passed!
```

## APK
Hasil build release ada di folder `release/app-release.apk`.
