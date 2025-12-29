# SONIC UI Blueprint — High-Fidelity Interaction System

Dokumen ini mendefinisikan arsitektur layer UI untuk SONIC, mengalihkan fokus dari grid statis ke sistem **Play-Line & Note Flow** (Yousician-like).

## 1. UI Component Breakdown

### Layer 0: AMOLED Surface (Container)
- **Background:** Pure Black (`0xFF000000`).
- **Orientation:** Forced Landscape (`DeviceOrientation.landscapeLeft/Right`).

### Layer 1: Fretboard Backdrop (`CustomPainter`)
- **Strings:** 6 garis horizontal dengan gradien halus (Silver/Chrome).
- **Play-Line:** Garis vertikal statis di sisi kiri (anchor point untuk evaluasi input).
- **Abstract Frets:** Marker vertikal transparan untuk orientasi spasial.

### Layer 2: Real-time Note Flow (`CustomPainter`)
- **Note Rendering:** Bentuk pill atau lingkaran neon dengan pendar (`MaskFilter.blur`).
- **X-Axis Mapping:** `x = (startTime - currentTime) * pixelsPerSecond`.
- **Y-Axis Mapping:** Berdasarkan index senar (1-6).

### Layer 3: Interaction Overlay
- **Feedback Burst:** `CustomPainter` transien yang merender riak (`ripple`) atau kilatan (`flash`) saat menerima `FeedbackEvent`.
- **Minimal Navigation:** Global switcher glassmorphic di bagian bawah (Explore, Understand, Practice).

---

## 2. Interaction Flow

1. **Reactive Polling:** `TimeEngine` menyuplai `Stream<double> currentTime`.
2. **Positional Transform:** `PracticeProvider` (Riverpod) memetakan `NoteEvent[]` yang aktif ke koordinat layar berdasarkan selisih waktu.
3. **Canvas Animation:** `FretboardPainter` melakukan repaint setiap frame menggunakan `AnimationController.repeat()` atau stream listener.
4. **Input Capture:** 
   - User tap di koordinat `(x, y)`.
   - UI mengonversi `y` menjadi `stringIndex`.
   - UI mengirimkan `TapEvent(currentTime, stringIndex)` ke `InteractionEngine`.
5. **Feedback Loop:** 
   - `InteractionEngine` memicu `FeedbackEvent(Type, Location)`.
   - UI merender efek visual khusus (Hit: Glow Hijau, Miss: Fade Abu-abu, etc).

---

## 3. CustomPainter Responsibilities

`FretboardPainter` harus menangani logika visual tanpa menghitung logika musik:
- **String Spacing:** Membagi `size.height` menjadi 7 bagian.
- **Note Clipping:** Hanya merender note yang berada dalam rentang waktu yang terlihat.
- **Glow Optimization:** Menggunakan `Paint.maskFilter` untuk efek neon tanpa membebani GPU.
- **Play-Line Sync:** Memastikan note tepat berada di Play-Line saat `startTime == currentTime`.

---

## 4. Suggested Widgets & Tools

- **Layout:** `Stack` + `Positioned.fill` untuk memisahkan Layer Background, Notes, dan Control.
- **Painter:** `CustomPaint` dengan `RepaintBoundary` untuk performa rendering tinggi.
- **State:** `StateNotifierProvider` untuk mengelola stream waktu dan daftar note aktif secara efisien.
- **Vfx:** `TweenAnimationBuilder` untuk memudar (fading) elemen feedback secara mandiri.

---

## 5. Separation of Concerns (UI vs Core)

| Layer | Tanggung Jawab | Data yang Dikonsumsi |
| :--- | :--- | :--- |
| **Logic (Core)** | Hit/Miss, Time calculation, Music theory | Audio input, note database |
| **UI Rendering** | Draw pixels, handle orientation, animation | `currentTime`, `List<NoteEvent>`, `feedbackType` |
| **Interaction** | Map taps to string indices | `TapDownDetails` |

---

> [!IMPORTANT]
> Sistem ini deterministik: UI tidak pernah menebak di mana note berada. Posisi `x` adalah fungsi murni dari waktu.
