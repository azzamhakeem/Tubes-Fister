# Skrip Visualisasi Gnuplot Proyek FISTER (Simulasi Numerik & Arduino Virtual)
set datafile separator whitespace
set encoding utf8
set grid lw 0.8 lc rgb "#cccccc"
set border 3 lw 1.2
set tics nomirror out

DATAFILE = "hasil_gabungan.dat"

# 1. Grafik Debit (Q) dan Kecepatan Aliran (v2)
set terminal pngcairo enhanced font "Arial,11" size 1200,520
set output "grafik_debit_kecepatan.png"
set multiplot layout 1,2 title "Pengaruh Rasio Penyempitan Pipa ({/Symbol b} = D_2/D_1) terhadap Debit dan Kecepatan" font ",13"

set title "(a) Debit Aliran Q vs {/Symbol b}"
set xlabel "Rasio Diameter {/Symbol b} = D_2 / D_1"
set ylabel "Debit Aliran Q (L/menit)"
set xrange [0.20:1.05]
set yrange [0:34]
set key bottom right box opaque
plot DATAFILE using 2:3 with linespoints lw 2 pt 7 ps 1.1 lc rgb "#1f77b4" title "Model Viscous Python", \
     DATAFILE using 2:4:5 with yerrorbars pt 5 ps 1.1 lw 1.5 lc rgb "#d62728" title "Sensor Virtual Arduino (+/- u_c)"

set title "(b) Kecepatan di Penyempitan v_2 vs {/Symbol b}"
set xlabel "Rasio Diameter {/Symbol b} = D_2 / D_1"
set ylabel "Kecepatan Aliran v_2 (m/s)"
set xrange [0.20:1.05]
set yrange [0:7.5]
set key top right box opaque
plot DATAFILE using 2:6 with linespoints lw 2 pt 7 ps 1.1 lc rgb "#2ca02c" title "Model Viscous Python", \
     DATAFILE using 2:7:8 with yerrorbars pt 5 ps 1.1 lw 1.5 lc rgb "#d62728" title "Sensor Virtual Arduino (+/- u_c)"

unset multiplot
unset output

# 2. Grafik Tekanan Statis (P1, P2) dan Beda Tekanan (Delta P)
set terminal pngcairo enhanced font "Arial,11" size 1200,520
set output "grafik_tekanan.png"
set multiplot layout 1,2 title "Karakteristik Tekanan Statis dan Penurunan Tekanan terhadap Penyempitan Pipa" font ",13"

set title "(a) Tekanan Statis Hulu (P_1) dan Penyempitan (P_2)"
set xlabel "Rasio Diameter {/Symbol b} = D_2 / D_1"
set ylabel "Tekanan Gauge (kPa)"
set xrange [0.20:1.05]
set yrange [0:62]
set key top right box opaque
plot DATAFILE using 2:9 with lines lw 2 lc rgb "#1f77b4" title "P_1 Model Python", \
     DATAFILE using 2:10:11 with yerrorbars pt 7 ps 1.0 lw 1.5 lc rgb "#1f77b4" title "P_1 Arduino Virtual", \
     DATAFILE using 2:12 with lines lw 2 dt 2 lc rgb "#ff7f0e" title "P_2 Model Python", \
     DATAFILE using 2:13:14 with yerrorbars pt 5 ps 1.0 lw 1.5 lc rgb "#ff7f0e" title "P_2 Arduino Virtual"

set title "(b) Beda Tekanan {/Symbol D}P = P_1 - P_2: Teori vs Simulasi vs Sensor Virtual"
set xlabel "Rasio Diameter {/Symbol b} = D_2 / D_1"
set ylabel "Beda Tekanan {/Symbol D}P (kPa)"
set xrange [0.20:1.05]
set yrange [-2:40]
set key top right box opaque
plot DATAFILE using 2:15 with linespoints lw 2 dt 3 pt 9 ps 1.1 lc rgb "#7f7f7f" title "Teori Bernoulli Ideal", \
     DATAFILE using 2:16 with linespoints lw 2 pt 7 ps 1.1 lc rgb "#1f77b4" title "Model Viscous Python", \
     DATAFILE using 2:17:18 with yerrorbars pt 5 ps 1.1 lw 1.5 lc rgb "#d62728" title "Sensor Virtual Arduino (+/- u_c)"

unset multiplot
unset output

# 3. Grafik Kehilangan Head (h_L) dan Bilangan Reynolds (Re_2)
set terminal pngcairo enhanced font "Arial,11" size 1200,520
set output "grafik_headloss_reynolds.png"
set multiplot layout 1,2 title "Analisis Kehilangan Head dan Rezim Aliran pada Zona Penyempitan" font ",13"

set title "(a) Kehilangan Head Total (h_L) vs {/Symbol b}"
set xlabel "Rasio Diameter {/Symbol b} = D_2 / D_1"
set ylabel "Kehilangan Head Total h_L (m)"
set xrange [0.20:1.05]
set yrange [0:4.2]
set key top right box opaque
plot DATAFILE using 2:19 with linespoints lw 2 pt 7 ps 1.2 lc rgb "#9467bd" title "h_L Total (Simulasi)"

set title "(b) Bilangan Reynolds di Penyempitan (Re_2) vs {/Symbol b}"
set xlabel "Rasio Diameter {/Symbol b} = D_2 / D_1"
set ylabel "Bilangan Reynolds Re_2"
set xrange [0.20:1.05]
set yrange [0:62000]
set key bottom left box opaque
plot DATAFILE using 2:20 with linespoints lw 2 pt 7 ps 1.2 lc rgb "#8c564b" title "Re_2 (Simulasi)", \
     4000 with lines lw 1.5 dt 2 lc rgb "#e377c2" title "Batas Aliran Turbulen (Re = 4000)"

unset multiplot
unset output
