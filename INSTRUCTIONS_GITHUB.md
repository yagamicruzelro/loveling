# Panduan Hosting & Auto-Update Loveling 🚀

Panduan ini menjelaskan bagaimana cara mengunggah project Loveling ke GitHub Anda agar fitur **In-App Auto Update** dapat bekerja secara otomatis setiap kali Anda memperbarui aplikasi.

---

## 1. Persiapan Awal di GitHub
1. Buat repository baru di GitHub dengan nama `loveling`.
2. Biarkan repository tersebut bertipe **Public** agar aplikasi bisa mendeteksi file `version.json` tanpa token otentikasi.
3. Dapatkan username GitHub Anda (misal: `ryonaila`).

---

## 2. Menghubungkan Project ke GitHub
Gunakan terminal komputer Anda di dalam folder `loveling` untuk inisialisasi git dan melakukan push pertama:

```bash
# Inisialisasi git repository
git init

# Tambahkan file
git add .

# Buat commit pertama
git commit -m "Initial commit Loveling v2.0"

# Hubungkan dengan GitHub Anda (Ganti ryonaila dengan username Anda)
git remote add origin https://github.com/ryonaila/loveling.git

# Set nama branch utama ke main dan push
git branch -M main
git push -u origin main
```

---

## 3. Konfigurasi Kode di Flutter
Buka file [update_service.dart](file:///D:/Antigravity%20Ngod/loveling/lib/services/update_service.dart) lalu sesuaikan baris berikut dengan username GitHub Anda:

```dart
// Ganti dengan username GitHub Anda
static const String githubUsername = "ryonaila"; 
static const String repoName = "loveling";
```

Setelah itu, silakan push kembali perubahan kodenya:
```bash
git add .
git commit -m "Update GitHub username in UpdateService"
git push origin main
```

---

## 4. Cara Melakukan Update Aplikasi ke Depan
Setiap kali Anda meminta saya untuk menambahkan fitur baru atau merapikan tampilan, berikut alur kerjanya agar HP Anda dan pasangan otomatis terupdate:

1. **Ubah Versi di Kode**:
   Buka [update_service.dart](file:///D:/Antigravity%20Ngod/loveling/lib/services/update_service.dart) dan ubah nilai versinya:
   ```dart
   static const String currentVersionName = "2.1.0"; // Naikkan versi name
   static const int currentVersionCode = 3;          // Naikkan versi code (+1)
   ```
   *Catatan: Naikkan juga versi di `pubspec.yaml` bagian `version: 1.0.0+1` menjadi `version: 2.1.0+3`.*

2. **Ubah Info di `version.json`**:
   Buka file [version.json](file:///D:/Antigravity%20Ngod/loveling/version.json) di root project dan sesuaikan dengan versi baru:
   ```json
   {
     "versionName": "2.1.0",
     "versionCode": 3,
     "changelog": "Menambahkan fitur kustomisasi baru dan peningkatan peta.",
     "downloadUrl": "https://github.com/ryonaila/loveling/raw/main/app-release.apk"
   }
   ```

3. **Build APK Release Baru**:
   Jalankan perintah berikut di terminal untuk menghasilkan file APK release yang optimal dan ringan:
   ```bash
   flutter build apk --release
   ```
   File APK hasil compile akan berada di: `build/app/outputs/flutter-apk/app-release.apk`.

4. **Copy & Push ke GitHub**:
   Copy file `app-release.apk` tersebut dari folder `build/...` ke root folder project (sejajar dengan `version.json` dan `pubspec.yaml`).
   Lalu push semuanya ke GitHub:
   ```bash
   git add .
   git commit -m "Release update v2.1.0"
   git push origin main
   ```

---

## 5. Hasil Akhir
Begitu file dipush ke GitHub:
* Saat Anda atau pasangan membuka aplikasi Loveling di HP masing-masing, aplikasi akan mendeteksi perbedaan versi antara local (v2.0) dengan remote GitHub (v2.1).
* Dialog pop-up akan muncul secara otomatis di dalam aplikasi.
* Klik **"Update Sekarang"** → Browser akan mengunduh file `app-release.apk` langsung dari GitHub dan memandu Anda memasang pembaruan secara instan!
