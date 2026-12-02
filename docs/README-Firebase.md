# Troubleshooting: Firebase Configuration pada Flutter

## 1. Deskripsi Permasalahan

Pada pengembangan aplikasi mobile Bank Sampah Gemi menggunakan Flutter, ditemukan kendala ketika menjalankan aplikasi melalui Flutter Web.

Aplikasi tidak dapat melewati proses inisialisasi Firebase dan menampilkan error pada browser.

Error yang muncul:

```text
FirebaseOptions cannot be null when creating the default app.
```

Akibatnya, aplikasi tidak dapat berjalan sebagaimana mestinya.

## 2. Penyebab Permasalahan

Firebase membutuhkan konfigurasi khusus untuk setiap platform yang digunakan.

Konfigurasi tersebut berisi informasi seperti:

- Firebase Project ID.
- API Key.
- App ID.
- Messaging Sender ID.
- Storage Bucket.
- Konfigurasi platform Android dan Web.

Pada implementasi awal, aplikasi belum memiliki konfigurasi Firebase yang sesuai untuk platform yang dijalankan.

Selain itu, pemanggilan `Firebase.initializeApp()` belum memberikan Firebase Options yang dibutuhkan.

## 3. Solusi: Menggunakan FlutterFire CLI

FlutterFire CLI digunakan untuk menghubungkan project Flutter dengan Firebase dan menghasilkan file konfigurasi otomatis.

### A. Instalasi Firebase CLI

Pastikan Firebase CLI sudah terinstal.

Periksa menggunakan:

```bash
firebase --version
```

Jika belum tersedia, instal Firebase CLI sesuai panduan resmi Firebase.

### B. Instalasi FlutterFire CLI

Jalankan:

```bash
dart pub global activate flutterfire_cli
```

Periksa versi FlutterFire CLI:

```bash
dart pub global run flutterfire_cli:flutterfire --version
```

Jika perintah `flutterfire` belum dikenali, tambahkan direktori berikut ke PATH:

```bash
export PATH="$PATH:$HOME/.pub-cache/bin"
```

### C. Konfigurasi Firebase

Masuk ke direktori project Flutter, kemudian jalankan:

```bash
dart pub global run flutterfire_cli:flutterfire configure
```

Pilih Firebase Project:

```text
bank-sampah-gemi
```

Kemudian pilih platform yang digunakan:

```text
Android
Web
```

FlutterFire CLI akan menghasilkan file:

```text
lib/firebase_options.dart
```

File tersebut berisi konfigurasi Firebase untuk setiap platform yang dipilih.

**Catatan:** File `firebase_options.dart` harus sesuai dengan Firebase Project yang digunakan oleh aplikasi.

## 4. Implementasi Firebase pada main.dart

Setelah konfigurasi berhasil dibuat, buka:

```text
lib/main.dart
```

Tambahkan import:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
```

Kemudian inisialisasi Firebase sebelum aplikasi dijalankan:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}
```

Penjelasan:

- `WidgetsFlutterBinding.ensureInitialized()` memastikan Flutter siap menjalankan proses inisialisasi sebelum aplikasi dimulai.
- `Firebase.initializeApp()` menginisialisasi Firebase.
- `DefaultFirebaseOptions.currentPlatform` memilih konfigurasi Firebase sesuai platform yang sedang digunakan.

Dengan konfigurasi tersebut, aplikasi dapat menggunakan konfigurasi Firebase yang sesuai untuk Android maupun Web.

## 5. Penanganan Local Notifications pada Flutter Web

Pada proses debugging, ditemukan bahwa aplikasi juga melakukan inisialisasi plugin `flutter_local_notifications`.

Plugin tersebut digunakan untuk menangani notifikasi lokal pada perangkat mobile.

Namun, inisialisasi notifikasi lokal tidak perlu dijalankan pada Flutter Web.

Untuk menghindari pemanggilan plugin yang tidak diperlukan pada Web, gunakan pengecekan `kIsWeb`.

Tambahkan import:

```dart
import 'package:flutter/foundation.dart';
```

Kemudian sesuaikan pemanggilan fungsi inisialisasi notifikasi:

```dart
if (!kIsWeb) {
  await _initLocalNotifications();
}
```

Dengan demikian:

- Android dan iOS tetap menjalankan inisialisasi notifikasi lokal.
- Flutter Web melewati inisialisasi notifikasi lokal tersebut.

Inisialisasi Firebase tetap dijalankan pada platform yang sudah dikonfigurasi.

## 6. Alur Inisialisasi Firebase

Alur inisialisasi Firebase pada aplikasi Gemi:

1. Flutter menjalankan fungsi `main()`.
2. Flutter memastikan binding sudah diinisialisasi.
3. Firebase membaca konfigurasi dari `firebase_options.dart`.
4. Firebase memilih konfigurasi berdasarkan platform.
5. Firebase melakukan inisialisasi.
6. Aplikasi menjalankan `runApp()`.
7. Aplikasi dapat menggunakan layanan Firebase sesuai konfigurasi platform.

## 7. Pengujian Firebase

Setelah konfigurasi selesai, jalankan:

```bash
flutter clean
flutter pub get
```

Kemudian jalankan aplikasi Flutter Web:

```bash
flutter run -d chrome
```

Atau gunakan metode Flutter Web Server yang digunakan dalam pengujian.

Periksa console browser dan pastikan error berikut sudah tidak muncul:

```text
FirebaseOptions cannot be null when creating the default app.
```

Pastikan aplikasi dapat melewati proses splash screen dan menampilkan halaman aplikasi.

## 8. Catatan Pengembangan

- Jangan menghapus `firebase_options.dart` karena file tersebut berisi konfigurasi Firebase untuk platform yang dipilih.
- Jika menambahkan platform baru, jalankan kembali FlutterFire CLI untuk menghasilkan konfigurasi yang sesuai.
- Pastikan Firebase Project yang dipilih benar.
- Pastikan inisialisasi Firebase dilakukan sebelum `runApp()`.
- Inisialisasi plugin yang tidak mendukung Web perlu disesuaikan dengan platform menggunakan `kIsWeb`.
- Jangan menyimpan atau membagikan kredensial rahasia seperti Service Account Private Key ke repository publik.

---

**Status:** Berhasil diperbaiki dan aplikasi dapat melewati proses inisialisasi Firebase pada Flutter Web.