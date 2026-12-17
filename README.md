# Analisis Faktor (PCA) & Peramalan Time Series (ETS vs ARIMA) — Ngendikan Kopi

Repositori ini berisi skrip R (`UAS - TIMESERIES.R`) untuk proyek Ujian Akhir Semester (UAS) Statistika. Analisis dilakukan dalam dua tahap utama: **Analisis Faktor metode PCA (*Principal Component Analysis*)** untuk mereduksi dimensi variabel penjualan menu menjadi skor faktor laten, dilanjutkan dengan **Pemodelan & Peramalan *Time Series* (ETS dan ARIMA)** pada skor faktor yang terbentuk.

---

## Struktur Repositori

```text
.
├── UAS - TIMESERIES.R   # Skrip utama analisis faktor (PCA) & time series (ETS/ARIMA)
├── DATAREADY.csv        # Dataset penjualan harian (wajib disiapkan di folder yang sama)
└── README.md            # Dokumentasi proyek
```

---

## Prasyarat & Instalasi

Pastikan perangkat Anda sudah terpasang:
- **R** (versi 4.0 atau lebih baru disarankan)
- **RStudio** (opsional, direkomendasikan untuk melihat plot dengan nyaman)

### Paket (*Libraries*) yang Dibutuhkan
Skrip ini menggunakan tiga paket R berikut:
- `psych` — uji KMO, Bartlett, ekstraksi PCA, scree plot, dan diagram jalur (*path diagram*)
- `GPArotation` — mendukung rotasi faktor *Varimax*
- `forecast` — pemodelan otomatis `ets()`, `auto.arima()`, dan peramalan `forecast()`

Install paket tersebut melalui Console R dengan perintah:

```r
install.packages(c("psych", "GPArotation", "forecast"))
```

---

## Format Dataset (`DATAREADY.csv`)

Pastikan file `DATAREADY.csv` berada di **working directory yang sama** dengan skrip `UAS - TIMESERIES.R` dan memuat **62 baris pengamatan harian** dengan kolom minimal sebagai berikut:

| Nama Kolom | Keterangan |
| :--- | :--- |
| `TANGGAL` | Tanggal transaksi harian |
| `KOPSU (X1)` | Jumlah/penjualan menu Kopi Susu |
| `EXPRESSO BASED (X2)` | Jumlah/penjualan menu Espresso Based |
| `SIGNATURE (X3)` | Jumlah/penjualan menu Signature |
| `NON COFFEE (X4)` | Jumlah/penjualan menu Non Coffee |
| `SNACK (X5)` | Jumlah/penjualan menu Snack |
| `JUMLAH NOTA (X6)` | Total jumlah nota/struk transaksi harian |

---

## Cara Menjalankan Kode

### Opsi 1: Menggunakan RStudio (Direkomendasikan)
1. Clone atau unduh repositori ini ke komputer lokal Anda.
2. Buka file `UAS - TIMESERIES.R` di RStudio.
3. Pastikan working directory diarahkan ke folder repositori:
   - Klik menu **Session → Set Working Directory → To Source File Location**.
4. Jalankan seluruh skrip dengan menekan **`Ctrl + Alt + R`** (Windows/Linux) atau **`Cmd + Option + R`** (macOS), atau klik tombol **Source**.

### Opsi 2: Menggunakan Terminal / Command Prompt
Pastikan Anda berada di dalam direktori repositori, lalu jalankan:

```bash
Rscript "UAS - TIMESERIES.R"
```

---

## Ringkasan Alur Analisis & Keluaran (Output)

Saat dijalankan, skrip akan menghasilkan keluaran **teks/tabel di Console** dan **visualisasi di panel Plots** sebagai berikut:

### Bagian 1: Analisis Faktor (Metode PCA)
1. **Ringkasan Data & Uji Kelayakan Korelasi**
   - Statistik deskriptif seluruh kolom (`summary(df)`).
   - Determinan matriks korelasi (`det(mat_cor)`).
   - Uji **KMO** & nilai **MSA** per variabel untuk menilai kelayakan analisis faktor.
   - Uji **Bartlett's Test of Sphericity** untuk memastikan matriks korelasi bukan matriks identitas.
2. **Ekstraksi Awal & Penentuan Jumlah Faktor**
   - Nilai *Eigenvalue* untuk seluruh 6 komponen utama.
   - Evaluasi kriteria **Kaiser** (*Eigenvalue > 1*).
   - Tabel proporsi varian dan varian kumulatif (`Komponen_1` s.d. `Komponen_6`).
   - **Plot 1 — Scree Plot Analisis Faktor (Metode PCA):** menampilkan titik siku (*elbow*) lengkap dengan garis batas putus-putus merah pada *Eigenvalue* = 1.
3. **Rotasi Varimax, Factor Loadings & Skor Faktor**
   - Hasil rotasi 2 faktor terpilih (`RC1` dan `RC2`) dengan batas tampilan *loading* `cut = 0.3`.
   - Matriks *Factor Loadings* utuh hasil rotasi Varimax.
   - 10 baris pertama **Skor Faktor** (standar Z-score: rata-rata ≈ 0, simpangan baku ≈ 1) sebelum dan sesudah digabungkan dengan kolom `TANGGAL`.
   - **Plot 2 — Diagram Jalur (*Path Diagram*):** memvisualisasikan struktur hubungan variabel X1–X6 ke `RC1` dan `RC2`.

### Bagian 2A: Time Series Faktor 1 (`RC1` — Volume Trafik & Minuman)
- Objek *time series* mingguan (`frequency = 7`) untuk 62 hari pengamatan.
- **Model ETS (`fit_ets_1`):** tipe model terpilih (mis. `ETS(M,N,N)`/`ETS(A,N,N)`), parameter pemulusan, dan ramalan 7 hari ke depan (hari ke-63 s.d. ke-69).
- **Model ARIMA (`fit_arima_1`):** orde model otomatis, koefisien model, dan ramalan 7 hari ke depan.
- **Tabel Evaluasi Akurasi *In-Sample*:** perbandingan **RMSE**, **MAE**, dan **MAPE** antara ETS dan ARIMA.
- **Tabel Perbandingan Ramalan (Hari ke-63 s.d. ke-69):** nilai ramalan harian ETS vs ARIMA.
- **Plot 3 — Grafik Peramalan Skor Faktor 1 (Volume Trafik): ETS vs ARIMA:** membandingkan skor aktual (titik hitam), kurva ETS (biru solid), dan kurva ARIMA (hijau putus-putus), dilengkapi garis batas aktual-ramalan di hari ke-62,5.
- **Evaluasi Data Uji (*Hold-out Test*):** pembagian 55 hari data latih (`1:55`) dan 7 hari data uji (`56:62`), menghasilkan tabel perbandingan nilai aktual vs ramalan serta tabel RMSE, MAE, dan MAPE data uji.

### Bagian 2B: Time Series Faktor 2 (`RC2` — Coffee-Snack Pairing)
Tahapan dan format keluaran identik dengan Bagian 2A untuk skor faktor kedua (`RC2`):
- Model ETS dan ARIMA beserta parameter/koefisiennya.
- Tabel evaluasi akurasi *in-sample* (RMSE, MAE, MAPE).
- Tabel perbandingan ramalan 7 hari ke depan (hari ke-63 s.d. ke-69).
- **Plot 4 — Grafik Peramalan Skor Faktor 2 (Coffee-Snack Pairing): ETS vs ARIMA**.
- Tabel perbandingan dan metrik akurasi (RMSE, MAE, MAPE) pada data uji (hari ke-56 s.d. ke-62).

---

## Catatan Teknis Penting

Sebelum mempublikasikan atau menjalankan ulang skrip untuk laporan akhir, perhatikan baris berikut pada `UAS - TIMESERIES.R`:

```r
skor_faktor <- data.frame(TANGGAL = df$TANGGAL, round(fa_pca_rotasi$scores, 3))
...
y_rc1 <- as.numeric(skor_faktor[, 1])   # Saat ini mengarah ke kolom TANGGAL
...
y_rc2 <- as.numeric(skor_faktor[, 2])   # Saat ini mengarah ke kolom RC1
```

Karena kolom `TANGGAL` diletakkan di indeks ke-1, pemanggilan `skor_faktor[, 1]` akan mengambil kolom tanggal (bukan `RC1`), dan `skor_faktor[, 2]` akan mengambil `RC1` (bukan `RC2`). Jika Anda ingin menggunakan kolom skor faktor secara akurat, ubah indeksnya menjadi nama kolom eksplisit:

```r
y_rc1 <- as.numeric(skor_faktor$RC1)
y_rc2 <- as.numeric(skor_faktor$RC2)
```
