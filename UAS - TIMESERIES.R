# BAGIAN 1: ANALISIS FAKTOR (METODE PCA) UNTUK MENGHASILKAN SKOR FAKTOR
library(psych)
library(GPArotation)
library(forecast)

# 0. Read Data
df <- read.csv("DATAREADY.csv", check.names = FALSE)
data_fa <- df[, c("KOPSU (X1)", "EXPRESSO BASED (X2)", "SIGNATURE (X3)", 
                  "NON COFFEE (X4)", "SNACK (X5)", "JUMLAH NOTA (X6)")]
summary(df)

# 1. Membentuk Matriks Korelasi (Bartlett, KMO, dan MSA)
mat_cor <- cor(data_fa)
det(mat_cor)
KMO(mat_cor)
cortest.bartlett(mat_cor, n = nrow(data_fa))

# 2. Ekstraksi Awal dengan Metode PCA & Penentuan Banyaknya Faktor
pca_awal <- principal(mat_cor, nfactors = ncol(data_fa), rotate = "none", n.obs = nrow(data_fa))
round(pca_awal$values, 3)

# 3. Rotasi Faktor (2 Faktor Terpilih: RC1 dan RC2) & Pengambilan Skor Faktor
fa_pca_rotasi <- principal(data_fa, nfactors = 2, rotate = "varimax")
print(fa_pca_rotasi, cut = 0.3, digits = 3)

# 3a. Penentuan berdasarkan Eigenvalues (Kriteria Kaiser: Eigenvalue > 1)
eigen_vals <- pca_awal$values
cat("Eigenvalues:", round(eigen_vals, 3), "\n")
cat("Jumlah faktor berdasarkan Kaiser (Eigenvalue > 1):", sum(eigen_vals > 1), "\n")

# 3b. Penentuan berdasarkan Scree Plot (titik siku / elbow)
scree(mat_cor, factors = FALSE, pc = TRUE, main = "Scree Plot Analisis Faktor (Metode PCA)")
abline(h = 1, col = "red", lty = 2) # Garis batas Eigenvalue = 1

# 3c. Penentuan berdasarkan Persentase Varian Kumulatif (target minimal >= 60% atau >= 70%)
prop_var <- eigen_vals / length(eigen_vals) * 100
cum_var  <- cumsum(prop_var)
tabel_varian <- data.frame(
  Faktor = paste0("Komponen_", 1:6),
  Eigenvalue = round(eigen_vals, 3),
  Persentase_Varian = round(prop_var, 2),
  Varian_Kumulatif = round(cum_var, 2)
)
print(tabel_varian)

# Simpan skor faktor (standar Z-score: rata-rata = 0, simpangan baku = 1)
skor_faktor <- as.data.frame(fa_pca_rotasi$scores)
head(skor_faktor, 10)

# 5a. Menampilkan matriks Factor Loadings hasil rotasi Varimax secara utuh
loadings_akhir <- unclass(fa_pca_rotasi$loadings)
print(round(loadings_akhir, 3))


# 5c. Visualisasi Diagram Jalur (Path Diagram) dan Skor Faktor per Tanggal
fa.diagram(fa_pca_rotasi, main = "Struktur Faktor Penjualan Ngendikan Kopi (PCA - Varimax)")

skor_faktor <- data.frame(TANGGAL = df$TANGGAL, round(fa_pca_rotasi$scores, 3))
head(skor_faktor, 10)


# BAGIAN 2A: TIME SERIES (ETS & ARIMA) PADA FAKTOR 1 (VOLUME TRAFIK & MINUMAN)
hari  <- 1:62
y_rc1 <- as.numeric(skor_faktor[, 1])   # Skor Faktor 1 (RC1)
ts_rc1 <- ts(y_rc1, start = 1, frequency = 7)
ts_rc1

# Model ETS (Faktor 1)
fit_ets_1 <- ets(ts_rc1)
fit_ets_1$method
round(fit_ets_1$par, 4)

# Ramalan ETS 7 Hari ke Depan (Hari ke-63 s.d. ke-69)
ramal_ets_1 <- forecast(fit_ets_1, h = 7)
round(as.numeric(ramal_ets_1$mean), 3)

# Model ARIMA (Faktor 1)
fit_arima_1 <- auto.arima(ts_rc1)
fit_arima_1
round(coef(fit_arima_1), 4)

ramal_arima_1 <- forecast(fit_arima_1, h = 7)


# Fungsi Evaluasi Akurasi Manual
rmse <- function(aktual, ramal) sqrt(mean((aktual - ramal)^2))
mae  <- function(aktual, ramal) mean(abs(aktual - ramal))
mape <- function(aktual, ramal) mean(abs((aktual - ramal) / aktual)) * 100

round(rbind(
  RMSE = c(ETS = rmse(y_rc1, fitted(fit_ets_1)), ARIMA = rmse(y_rc1, fitted(fit_arima_1))),
  MAE  = c(ETS = mae(y_rc1, fitted(fit_ets_1)),  ARIMA = mae(y_rc1, fitted(fit_arima_1))),
  MAPE = c(ETS = mape(y_rc1, fitted(fit_ets_1)), ARIMA = mape(y_rc1, fitted(fit_arima_1)))
), 3)

# Tabel Perbandingan Ramalan Skor Faktor 1 (7 Hari ke Depan)
round(cbind(
  Hari_ke = 63:69,
  ETS     = as.numeric(ramal_ets_1$mean),
  ARIMA   = as.numeric(ramal_arima_1$mean)
), 3)

# Visualisasi Faktor 1
t_all         <- 1:69
garis_ets_1   <- c(as.numeric(fitted(fit_ets_1)), as.numeric(ramal_ets_1$mean))
garis_arima_1 <- c(as.numeric(fitted(fit_arima_1)), as.numeric(ramal_arima_1$mean))

plot(t_all, garis_ets_1, type = "l",
     col = "blue", lwd = 2, ylim = c(-2, 4.5), xlab = "Hari ke-",
     ylab = "Skor Faktor 1 (RC1)",
     main = "Peramalan Skor Faktor 1 (Volume Trafik): ETS vs ARIMA")

lines(t_all, garis_arima_1,
      col = "darkgreen", lwd = 2, lty = 2)

points(hari, y_rc1, pch = 19)
abline(h = 0, lty = 3, col = "gray60")    # Garis rata-rata skor faktor (0)
abline(v = 62.5, lty = 3, col = "gray40") # Batas data aktual & ramalan

legend("topleft", c("Skor Aktual RC1", "ETS", "ARIMA"),
       col = c("black", "blue", "darkgreen"), lty = c(NA, 1, 2),
       pch = c(19, NA, NA))

# Uji Ramal Data Uji Faktor 1 (55 Hari Latih, 7 Hari Uji Terakhir)
y_latih_1 <- ts(y_rc1[1:55], frequency = 7)
y_uji_1   <- y_rc1[56:62]

fit_ets_h1   <- ets(y_latih_1)
ramal_ets_h1 <- as.numeric(forecast(fit_ets_h1, h = 7)$mean)

fit_arima_h1   <- auto.arima(y_latih_1)
ramal_arima_h1 <- as.numeric(forecast(fit_arima_h1, h = 7)$mean)

round(cbind(
  Aktual = y_uji_1,
  ETS    = ramal_ets_h1,
  ARIMA  = ramal_arima_h1
), 3)

round(rbind(
  RMSE = c(ETS = rmse(y_uji_1, ramal_ets_h1), ARIMA = rmse(y_uji_1, ramal_arima_h1)),
  MAE  = c(ETS = mae(y_uji_1, ramal_ets_h1),  ARIMA = mae(y_uji_1, ramal_arima_h1)),
  MAPE = c(ETS = mape(y_uji_1, ramal_ets_h1), ARIMA = mape(y_uji_1, ramal_arima_h1))
), 3)


# BAGIAN 2B: TIME SERIES (ETS & ARIMA) PADA FAKTOR 2 (COFFEE-SNACK PAIRING)
# Object
y_rc2  <- as.numeric(skor_faktor[, 2])   # Skor Faktor 2 (RC2)
ts_rc2 <- ts(y_rc2, start = 1, frequency = 7)
ts_rc2

# Model ETS (Faktor 2)
fit_ets_2 <- ets(ts_rc2)
fit_ets_2$method
round(fit_ets_2$par, 4)

ramal_ets_2 <- forecast(fit_ets_2, h = 7)
round(as.numeric(ramal_ets_2$mean), 3)

# Model ARIMA (Faktor 2)
fit_arima_2 <- auto.arima(ts_rc2)
fit_arima_2
round(coef(fit_arima_2), 4)

ramal_arima_2 <- forecast(fit_arima_2, h = 7)

round(rbind(
  RMSE = c(ETS = rmse(y_rc2, fitted(fit_ets_2)), ARIMA = rmse(y_rc2, fitted(fit_arima_2))),
  MAE  = c(ETS = mae(y_rc2, fitted(fit_ets_2)),  ARIMA = mae(y_rc2, fitted(fit_arima_2))),
  MAPE = c(ETS = mape(y_rc2, fitted(fit_ets_2)), ARIMA = mape(y_rc2, fitted(fit_arima_2)))
), 3)

# Tabel Perbandingan Ramalan Skor Faktor 2 (7 Hari ke Depan)
round(cbind(
  Hari_ke = 63:69,
  ETS     = as.numeric(ramal_ets_2$mean),
  ARIMA   = as.numeric(ramal_arima_2$mean)
), 3)

# Visualisasi Faktor 2
garis_ets_2   <- c(as.numeric(fitted(fit_ets_2)), as.numeric(ramal_ets_2$mean))
garis_arima_2 <- c(as.numeric(fitted(fit_arima_2)), as.numeric(ramal_arima_2$mean))

plot(t_all, garis_ets_2, type = "l",
     col = "blue", lwd = 2, ylim = c(-2, 3.5), xlab = "Hari ke-",
     ylab = "Skor Faktor 2 (RC2)",
     main = "Peramalan Skor Faktor 2 (Coffee-Snack Pairing): ETS vs ARIMA")

lines(t_all, garis_arima_2,
      col = "darkgreen", lwd = 2, lty = 2)

points(hari, y_rc2, pch = 19)
abline(h = 0, lty = 3, col = "gray60")
abline(v = 62.5, lty = 3, col = "gray40")

legend("topleft", c("Skor Aktual RC2", "ETS", "ARIMA"),
       col = c("black", "blue", "darkgreen"), lty = c(NA, 1, 2),
       pch = c(19, NA, NA))

# Uji Ramal Data Uji Faktor 2 (55 Hari Latih, 7 Hari Uji Terakhir)
y_latih_2 <- ts(y_rc2[1:55], frequency = 7)
y_uji_2   <- y_rc2[56:62]

fit_ets_h2   <- ets(y_latih_2)
ramal_ets_h2 <- as.numeric(forecast(fit_ets_h2, h = 7)$mean)

fit_arima_h2   <- auto.arima(y_latih_2)
ramal_arima_h2 <- as.numeric(forecast(fit_arima_h2, h = 7)$mean)

round(cbind(
  Aktual = y_uji_2,
  ETS    = ramal_ets_h2,
  ARIMA  = ramal_arima_h2
), 3)

round(rbind(
  RMSE = c(ETS = rmse(y_uji_2, ramal_ets_h2), ARIMA = rmse(y_uji_2, ramal_arima_h2)),
  MAE  = c(ETS = mae(y_uji_2, ramal_ets_h2),  ARIMA = mae(y_uji_2, ramal_arima_h2)),
  MAPE = c(ETS = mape(y_uji_2, ramal_ets_h2), ARIMA = mape(y_uji_2, ramal_arima_h2))
), 3)

