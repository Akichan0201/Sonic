# PRD: SONIC Database Infrastructure (Local vs Server)

## 1. Analisa Kondisi Saat Ini
Saat ini, **SONIC** adalah aplikasi *local-first*. Berdasarkan file `pubspec.yaml` dan `systemdesign.md`, aplikasi menggunakan:
- **Teknologi:** [Drift](https://pub.dev/packages/drift) (SQLite).
- **Lokasi:** Lokal pada perangkat pengguna (menggunakan `path_provider`).
- **Data yang Disimpan:** 
  - Struktur kurikulum (`modules`).
  - Progress belajar (`user_progress`).
  - Log sesi latihan (`session_logs`).
  - Refleksi pengguna (`reflections`).

### Mengapa Lokal?
1. **Low Latency:** Audio engine membutuhkan respon cepat; akses database lokal jauh lebih cepat daripada API call.
2. **Privacy:** Data latihan kognitif bersifat personal.
3. **Offline-Ready:** Pengguna bisa berlatih kapan saja tanpa gangguan internet.
4. **Fokus:** Menghindari distraksi notasi atau sinkronisasi yang tidak perlu (sesuai filosofi "Slow is intentional").

---

## 2. Potensi Penggunaan Server Database
Meskipun saat ini bersifat lokal, terdapat potensi untuk mengintegrasikan server di masa depan (Phase 2):

| Fitur | Manfaat Server | Prioritas |
| :--- | :--- | :--- |
| **Sync across Devices** | Pengguna bisa melanjutkan progress dari tablet ke HP. | Medium |
| **Cloud Backup** | Data tidak hilang saat ganti perangkat atau uninstall aplikasi. | High |
| **Content Update** | Update modul tanpa harus update aplikasi di Play Store. | Medium |
| **Anonymized Analytics** | Mengumpulkan data akurasi secara anonim untuk riset pedagogi. | Low |
| **Community Content** | Sharing preset modul atau feedback antar pengguna (opsional). | Low |

---

## 3. Rekomendasi Arsitektur (Roadmap)

### Tahap 1: Local-First (Current)
Tetap menggunakan Drift. Fokus pada performa engine audio dan integritas data lokal.

### Tahap 2: Sync-Ready (Next Step)
Menggunakan **Firebase Auth** untuk identitas dan **Firestore/Supabase** untuk sinkronisasi. 
> [!IMPORTANT]
> Sinkronisasi harus berjalan di background (asynchronous) agar tidak mengganggu *Training Flow*.

### Tahap 3: Hybrid Architecture
Data master (Modul) ditarik dari server, namun data operasional (Progress) tetap disimpan di lokal dan disinkronkan berkala saat internet tersedia.

---

## 4. Requirement Teknis untuk Server Integration
Jika diputuskan menggunakan server, berikut requirements-nya:
1. **Authentication:** Support Google/Email Login.
2. **Data Model:** Mendukung versioning untuk menghindari konflik data (Last-Write-Wins atau Vector Clocks).
3. **Security:** AES encryption untuk data refleksi pribadi.
4. **API Strategy:** GraphQL atau REST API dengan caching layer yang kuat.

---

## 5. Kesimpulan & Keputusan
Untuk saat ini, **Database Lokal adalah pilihan terbaik** untuk mempertahankan nilai inti SONIC (fokus dan tanpa distraksi). Server sebaiknya hanya digunakan sebagai **Secondary Layer** untuk backup dan sinkronisasi lintas perangkat, bukan sebagai sumber data utama yang menghambat performa offline.
