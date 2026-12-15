\documentclass[11pt, a4paper]{article}

\usepackage[a4paper, margin=2.5cm]{geometry}
\usepackage[utf8]{inputenc}
\usepackage[T1]{fontenc}
\usepackage[indonesian]{babel}
\usepackage{amsmath, amssymb}
\usepackage{booktabs}
\usepackage{graphicx}
\usepackage{float}
\usepackage{hyperref}

\title{\textbf{Pemodelan Dinamika Peluruhan Putaran Flywheel dan Estimasi Parameter Gesekan Menggunakan Simulasi Incremental Rotary Encoder}}

\author{
  Tim Mahasiswa Teknik Instrumentasi\\
  \small Departemen Teknik Instrumentasi, Fakultas Vokasi, Institut Teknologi Sepuluh Nopember (ITS)\\
  \small Mata Kuliah: Fisika Terapan (Dinamika Rotasi)
}

\date{\today}

\begin{document}

\maketitle

\begin{abstract}
Identifikasi parameter gesekan pada sistem mekanik berputar merupakan aspek krusial dalam perancangan dan pemeliharaan instrumentasi rotasi. Studi kasus ini memodelkan peluruhan kecepatan sudut (\textit{spin-down}) sebuah flywheel cakram pejal homogen akibat torsi gesek kering Coulomb ($\tau_c$) dan redaman viskos ($b\omega$), serta mengevaluasi akurasi estimasi parameter gesekan dari pembacaan \textit{incremental rotary encoder} berbasis simulasi. Persamaan gerak rotasi diselesaikan secara numerik menggunakan metode Runge-Kutta Orde 4 (RK4) dengan deteksi kejadian berhenti ($\omega = 0$) dan diverifikasi terhadap solusi analitik eksak maupun neraca usaha-energi rotasi. Pembacaan sensor dimodelkan sebagai kuantisasi pulsa kuadratur mode $1\times$ dan $4\times$, kemudian diolah menggunakan regresi \textit{Ordinary Least Squares} (OLS) untuk merekonstruksi nilai $\tau_c$ dan $b$. Hasil verifikasi menunjukkan galat waktu berhenti RK4 sebesar $0{,}000717\%$ dan selisih neraca energi sebesar $9{,}92 \times 10^{-9}\%$ pada langkah waktu $\Delta t_{\text{RK4}} = 0{,}0005\text{ s}$. Eksperimen parametrik terkontrol membuktikan bahwa penggunaan encoder $\ge 360\text{ PPR}$ dengan dekoding kuadratur $4\times$ ($1440\text{ CPR}$) serta interval waktu cuplik $\Delta t_s = 0{,}05\text{ s}$ menghasilkan galat estimasi $\hat{\tau}_c$ sebesar $0{,}06\%$ dan $\hat{b}$ sebesar $0{,}38\%$, sehingga memenuhi target akurasi di bawah $1\%$ sekaligus menghindari dominasi derau kuantisasi pada putaran rendah. Seluruh data encoder dalam penelitian ini merupakan data simulasi kuantisasi matematis.
\end{abstract}

\noindent\textbf{Kata Kunci:} dinamika rotasi, flywheel, gesekan Coulomb, redaman viskos, incremental rotary encoder, Runge-Kutta orde 4, least squares.

\section{Pendahuluan}
Sistem penyimpanan energi kinetik rotasi (\textit{flywheel}) dan mesin rotasi skala laboratorium mengalami perlambatan alami ketika daya penggerak diputus akibat disipasi energi pada bantalan poros~\cite{halliday2014, radhy2026}. Dalam praktik teknik instrumentasi, uji peluruhan putaran bebas (\textit{coast-down} atau \textit{spin-down test}) dimanfaatkan untuk mengkarakterisasi kondisi pelumasan dan keausan bantalan secara non-invasif melalui pemantauan kecepatan sudut $\omega(t)$ menggunakan sensor \textit{incremental rotary encoder}~\cite{omron2020}.

Secara fisis, torsi hambatan pada bantalan poros terdiri atas komponen gesek kering Coulomb ($\tau_c$) yang bernilai konstan terhadap besar kecepatan dan komponen redaman viskos ($b\omega$) yang berbanding lurus dengan kecepatan sudut~\cite{olsson1998}. Tantangan utama pada sisi instrumentasi adalah menentukan kombinasi resolusi encoder (\textit{Pulses Per Revolution}, PPR) dan interval waktu cuplik ($\Delta t_s$) yang mampu menekan galat kuantisasi pulsa, khususnya ketika putaran melambat menjelang berhenti, sehingga parameter $\tau_c$ dan $b$ dapat diperkirakan secara akurat.

Penelitian ini bertujuan menjawab tiga pertanyaan operasional: (1) berapa lama waktu berhenti total flywheel untuk berbagai variasi parameter gesekan; (2) seberapa akurat parameter $\tau_c$ dan $b$ dapat direkonstruksi ulang dari data pencacahan pulsa simulasi encoder menggunakan metode \textit{Ordinary Least Squares} (OLS); serta (3) bagaimana pengaruh resolusi PPR dan waktu cuplik $\Delta t_s$ terhadap galat estimasi kecepatan sudut dan parameter gesekan. Seluruh data keluaran sensor dalam kajian ini merupakan hasil simulasi komputasi dan bukan hasil pengukuran perangkat keras secara langsung.

\section{Model Fisika}
\subsection{Geometri dan Momen Inersia Flywheel}
Flywheel dimodelkan sebagai cakram pejal kaku dan homogen dengan massa total $M$, jari-jari luar $R$, ketebalan $h$, dan rapat massa seragam $\rho = M / (\pi R^2 h)$. Dengan membagi cakram menjadi cincin-cincin tipis konsentris berjari-jari $r$ dengan elemen massa $dm = \rho (2\pi r h \, dr) = (2M/R^2) r \, dr$, momen inersia terhadap sumbu simetri tetap yang melalui pusat massa diperoleh melalui integrasi:
\begin{equation}
    I = \int_{0}^{R} r^2 \, dm = \frac{2M}{R^2} \int_{0}^{R} r^3 \, dr = \frac{1}{2}MR^2
    \label{eq:inersia}
\end{equation}
dengan satuan SI $\text{kg}\cdot\text{m}^2$.

\subsection{Persamaan Gerak dan Solusi Analitik}
Arah putaran berlawanan jarum jam (CCW) ditetapkan sebagai arah positif ($\theta > 0$, $\omega = d\theta/dt > 0$). Gaya berat $M\vec{g}$ dan gaya reaksi tumpuan poros bekerja tepat pada sumbu rotasi sehingga tidak menimbulkan torsi. Selama rezim gerak maju ($\omega > 0$), torsi gesek Coulomb $\tau_c$ dan torsi redaman viskos $b\omega$ bekerja melawan arah putaran:
\begin{equation}
    I \frac{d\omega}{dt} = -\tau_c - b\omega, \qquad \omega(t) > 0
    \label{eq:ode_rotasi}
\end{equation}
Integrasi Persamaan~\eqref{eq:ode_rotasi} dari kondisi awal $\omega(0) = \omega_0$ menghasilkan solusi analitik tertutup untuk kecepatan sudut:
\begin{equation}
    \omega(t) = \left(\omega_0 + \frac{\tau_c}{b}\right) e^{-\frac{b}{I}t} - \frac{\tau_c}{b}, \qquad 0 \le t \le t_s
    \label{eq:omega_analitik}
\end{equation}
Waktu berhenti total ($t_s$) dicapai saat $\omega(t_s) = 0$:
\begin{equation}
    t_s = \frac{I}{b} \ln\left(1 + \frac{b\omega_0}{\tau_c}\right)
    \label{eq:waktu_berhenti}
\end{equation}
Selanjutnya, integrasi $\omega(t) = d\theta/dt$ dengan syarat awal $\theta(0) = 0$ menghasilkan perpindahan sudut:
\begin{equation}
    \theta(t) = \frac{I}{b}\left(\omega_0 + \frac{\tau_c}{b}\right)\left(1 - e^{-\frac{b}{I}t}\right) - \frac{\tau_c}{b}t, \qquad 0 \le t \le t_s
    \label{eq:theta_analitik}
\end{equation}

\subsection{Asumsi dan Domain Keberlakuan}
Model ini berlaku pada domain $0 \le t \le t_s$ dengan asumsi: (a) cakram kaku dan seimbang secara dinamis tanpa eksentrisitas; (b) efek lonjakan gesekan statis \textit{Stribeck} pada kecepatan sangat rendah serta variasi suhu pelumas diabaikan~\cite{olsson1998}; dan (c) setelah $\omega(t)$ mencapai nol pada $t = t_s$, gesekan statis menahan cakram sehingga $\omega(t) = 0$ untuk $t \ge t_s$ tanpa gerak osilasi balik.

\section{Metode Simulasi dan Estimasi Parameter}
\subsection{Parameter Baseline}
Parameter baseline merepresentasikan sistem flywheel skala meja laboratorium beserta spesifikasi standar encoder industri~\cite{omron2020}, sebagaimana dirangkum pada Tabel~\ref{tab:parameter}.

\begin{table}[H]
\centering
\caption{Daftar parameter baseline simulasi peluruhan putaran flywheel.}
\label{tab:parameter}
\begin{tabular}{@{}lccl@{}}
\toprule
\textbf{Parameter} & \textbf{Simbol} & \textbf{Nilai Baseline} & \textbf{Satuan (SI)} \\
\midrule
Massa cakram flywheel & $M$ & $1{,}50$ & $\text{kg}$ \\
Jari-jari luar cakram & $R$ & $0{,}10$ & $\text{m}$ \\
Momen inersia cakram & $I$ & $7{,}50 \times 10^{-3}$ & $\text{kg}\cdot\text{m}^2$ \\
Kecepatan sudut awal & $\omega_0$ & $50{,}0$ & $\text{rad/s}$ \\
Torsi gesek Coulomb & $\tau_c$ & $0{,}015$ & $\text{N}\cdot\text{m}$ \\
Koefisien redaman viskos & $b$ & $5{,}0 \times 10^{-4}$ & $\text{N}\cdot\text{m}\cdot\text{s/rad}$ \\
Resolusi rotary encoder & $\text{PPR}$ & $360$ & $\text{pulsa/putaran}$ \\
Mode dekoding kuadratur & $m_q$ & $4$ ($1440\text{ CPR}$) & $\text{cacahan/pulsa}$ \\
Interval waktu cuplik & $\Delta t_s$ & $0{,}05$ & $\text{s}$ \\
Langkah waktu integrasi RK4 & $\Delta t_{\text{RK4}}$ & $0{,}0005$ & $\text{s}$ \\
\bottomrule
\end{tabular}
\end{table}

\subsection{Integrasi Numerik RK4 dan Kuantisasi Encoder}
Sistem persamaan keadaan $\mathbf{x} = [\theta, \omega]^T$ diintegrasikan menggunakan metode Runge-Kutta Orde 4 (RK4) dengan langkah waktu $\Delta t_{\text{RK4}} = 0{,}0005\text{ s}$. Ketika nilai kecepatan sudut melewati nol ($\omega_{n+1} \le 0$), waktu berhenti numerik ditentukan secara presisi menggunakan interpolasi linear kejadian:
\begin{equation}
    t_{s,\text{RK4}} = t_n + \frac{\omega_n}{\omega_n - \omega_{n+1}} \Delta t_{\text{RK4}}
    \label{eq:event_rk4}
\end{equation}

Untuk mensimulasikan pembacaan \textit{incremental rotary encoder} (data simulasi, bukan pengukuran fisik), posisi sudut kontinu $\theta(t)$ dicuplik setiap interval $\Delta t_s$ dan dikuantisasi menjadi jumlah cacahan kumulatif $N_k = \lfloor \theta(t_k) / \Delta\theta_{\min} \rfloor$, dengan resolusi sudut per cacahan $\Delta\theta_{\min} = 2\pi / (m_q \cdot \text{PPR})$. Kecepatan sudut terukur pada titik tengah selang waktu dihitung melalui metode pencacahan pulsa tetap (\textit{M-method}):
\begin{equation}
    \hat{\omega}_k = \frac{(N_{k+1} - N_k) \Delta\theta_{\min}}{\Delta t_s} = \frac{2\pi \Delta N_k}{\text{CPR} \cdot \Delta t_s}
    \label{eq:omega_enc}
\end{equation}

\subsection{Estimasi Parameter dengan Ordinary Least Squares (OLS)}
Deret data $\hat{\omega}_k$ pada fase aktif ($\hat{\omega}_k > 0$) diturunkan secara numerik menggunakan beda hingga pusat $\dot{\hat{\omega}}_k = (\hat{\omega}_{k+1} - \hat{\omega}_{k-1})/(2\Delta t_s)$. Dengan menyusun ulang Persamaan~\eqref{eq:ode_rotasi} menjadi bentuk regresi linear $-I\dot{\hat{\omega}}_k = \tau_c + b\hat{\omega}_k$, parameter $[\hat{\tau}_c, \hat{b}]^T$ diperoleh melalui penyelesaian kuadrat terkecil $\hat{\boldsymbol{\beta}} = (\mathbf{X}^T\mathbf{X})^{-1}\mathbf{X}^T\mathbf{y}$.

\section{Verifikasi Model dan Batas Validasi}
\subsection{Perbandingan Analitik dan Neraca Energi}
Pada kondisi baseline, solusi RK4 dibandingkan dengan Persamaan~\eqref{eq:omega_analitik}--\eqref{eq:waktu_berhenti} serta diuji kekekalan energinya. Energi kinetik awal cakram $E_{k0} = \frac{1}{2}I\omega_0^2 = 9{,}375000\text{ J}$ terdisipasi menjadi kerja gesekan Coulomb $W_{\text{Coulomb}} = \int_0^{\theta_s} \tau_c \, d\theta = 4{,}629403\text{ J}$ ($49{,}38\%$) dan kerja redaman viskos $W_{\text{viskos}} = \int_0^{\theta_s} b\omega \, d\theta = 4{,}745597\text{ J}$ ($50{,}62\%$). Rangkuman metrik verifikasi disajikan pada Tabel~\ref{tab:verifikasi}.

\begin{table}[H]
\centering
\caption{Hasil verifikasi numerik RK4 terhadap solusi analitik dan neraca energi pada kondisi baseline.}
\label{tab:verifikasi}
\begin{tabular}{@{}lcccc@{}}
\toprule
\textbf{Besaran Uji} & \textbf{Analitik / Teoretis} & \textbf{Numerik (RK4)} & \textbf{Galat Absolut} & \textbf{Galat Relatif} \\
\midrule
Waktu berhenti $t_s$ & $14{,}712439\text{ s}$ & $14{,}712544\text{ s}$ & $1{,}055 \times 10^{-4}\text{ s}$ & $0{,}000717\%$ \\
Kecepatan sudut $\omega(t)$ & Persamaan~\eqref{eq:omega_analitik} & Integrasi RK4 & $\text{RMSE} = 2{,}580 \times 10^{-7}\text{ rad/s}$ & $< 10^{-6}\%$ \\
Total kerja gesekan $W_{\text{gesek}}$ & $9{,}375000\text{ J}$ & $9{,}375000\text{ J}$ & $9{,}28 \times 10^{-10}\text{ J}$ & $9{,}92 \times 10^{-9}\%$ \\
\bottomrule
\end{tabular}
\end{table}

\subsection{Uji Konvergensi Langkah Waktu dan Batas Validasi}
Variasi langkah waktu $\Delta t_{\text{RK4}}$ dari $0{,}1\text{ s}$ hingga $0{,}0001\text{ s}$ menunjukkan penurunan galat waktu berhenti secara monoton (Tabel~\ref{tab:konvergensi} dan Gambar~\ref{fig:verifikasi}). Pemilihan $\Delta t_{\text{RK4}} = 0{,}0005\text{ s}$ memberikan rasio pencuplikan $100\times$ lebih rapat daripada $\Delta t_s = 0{,}05\text{ s}$ sehingga galat integrator dapat diabaikan terhadap kuantisasi sensor. Model estimasi OLS ini valid selama setiap jendela $\Delta t_s$ menangkap minimal dua cacahan pulsa ($\Delta N_k \ge 2$); bagian ekor saat $\hat{\omega}_k = 0$ wajib dipangkas sebelum regresi agar tidak membiaskan kemiringan kurva.

\begin{table}[H]
\centering
\caption{Uji konvergensi langkah waktu integrasi $\Delta t_{\text{RK4}}$ terhadap waktu berhenti $t_s$.}
\label{tab:konvergensi}
\begin{tabular}{@{}cccc@{}}
\toprule
\textbf{$\Delta t_{\text{RK4}}$ ($\text{s}$)} & \textbf{$t_{s,\text{RK4}}$ ($\text{s}$)} & \textbf{Galat Absolut $|\Delta t_s|$ ($\text{s}$)} & \textbf{Galat Relatif ($\%$)} \\
\midrule
$0{,}1000$ & $14{,}724867$ & $1{,}243 \times 10^{-2}$ & $0{,}0845\%$ \\
$0{,}0100$ & $14{,}714877$ & $2{,}438 \times 10^{-3}$ & $0{,}0166\%$ \\
$0{,}0010$ & $14{,}712878$ & $4{,}390 \times 10^{-4}$ & $0{,}0030\%$ \\
$0{,}0005$ & $14{,}712544$ & $1{,}055 \times 10^{-4}$ & $0{,}0007\%$ \\
$0{,}0001$ & $14{,}712478$ & $3{,}900 \times 10^{-5}$ & $0{,}0003\%$ \\
\bottomrule
\end{tabular}
\end{table}

\begin{figure}[H]
\centering
\includegraphics[width=0.95\textwidth]{grafik_verifikasi_konvergensi.png}
\caption{Profil galat absolut kecepatan sudut RK4 terhadap solusi analitik (kiri) dan uji konvergensi langkah waktu $\Delta t_{\text{RK4}}$ (kanan).}
\label{fig:verifikasi}
\end{figure}

\section{Hasil dan Pembahasan}
\subsection{Pengaruh Parameter Gesekan terhadap Waktu Berhenti}
Eksperimen satu-faktor-dalam-satu-waktu dilakukan untuk variasi $\tau_c$ dan $b$ (Tabel~\ref{tab:eksperimen_fisik} dan Gambar~\ref{fig:eksperimen_fisik}). Kenaikan torsi Coulomb $\tau_c$ sebesar $10\times$ (dari $0{,}005$ ke $0{,}050\text{ N}\cdot\text{m}$) mempercepat waktu berhenti sebesar $77{,}4\%$ dan meluruskan profil $\omega(t)$ karena perlambatan konstan $-\tau_c/I$ mendominasi. Sebaliknya, kenaikan koefisien viskos $b$ sebesar $30\times$ memangkas $t_s$ sebesar $72{,}2\%$ dan mempertajam kelengkungan eksponensial pada putaran tinggi. Pada kasus $b = 1{,}0 \times 10^{-4}\text{ N}\cdot\text{m}\cdot\text{s/rad}$, kelengkungan sangat landai sehingga sinyal viskos tertutup derau kuantisasi dan galat estimasi $\hat{b}$ meningkat menjadi $5{,}50\%$.

\begin{table}[H]
\centering
\caption{Hasil simulasi variasi parameter gesekan $\tau_c$ dan $b$ ($360\text{ PPR} \times 4$, $\Delta t_s = 0{,}05\text{ s}$).}
\label{tab:eksperimen_fisik}
\begin{tabular}{@{}lcccccc@{}}
\toprule
\textbf{Skenario Variasi} & \textbf{$t_s$ ($\text{s}$)} & \textbf{$\text{RMSE }\omega$ ($\text{rad/s}$)} & \textbf{$\hat{\tau}_c$ ($\text{N}\cdot\text{m}$)} & \textbf{Galat $\hat{\tau}_c$} & \textbf{$\hat{b}$ ($\text{N}\cdot\text{m}\cdot\text{s/rad}$)} & \textbf{Galat $\hat{b}$} \\
\midrule
$\tau_c = 0{,}005\text{ N}\cdot\text{m}$ & $26{,}876$ & $0{,}0357$ & $0{,}005016$ & $0{,}33\%$ & $4{,}960 \times 10^{-4}$ & $0{,}79\%$ \\
$\tau_c = 0{,}015\text{ N}\cdot\text{m}$ (Base) & $14{,}713$ & $0{,}0390$ & $0{,}015010$ & $0{,}06\%$ & $4{,}981 \times 10^{-4}$ & $0{,}38\%$ \\
$\tau_c = 0{,}030\text{ N}\cdot\text{m}$ & $9{,}092$ & $0{,}0354$ & $0{,}029818$ & $0{,}61\%$ & $4{,}984 \times 10^{-4}$ & $0{,}32\%$ \\
$\tau_c = 0{,}050\text{ N}\cdot\text{m}$ & $6{,}082$ & $0{,}0336$ & $0{,}049652$ & $0{,}70\%$ & $5{,}111 \times 10^{-4}$ & $2{,}22\%$ \\
\midrule
$b = 1{,}0 \times 10^{-4}\text{ N}\cdot\text{m}\cdot\text{s/rad}$ & $21{,}576$ & $0{,}0348$ & $0{,}014824$ & $1{,}18\%$ & $1{,}055 \times 10^{-4}$ & $5{,}50\%$ \\
$b = 1{,}5 \times 10^{-3}\text{ N}\cdot\text{m}\cdot\text{s/rad}$ & $8{,}959$ & $0{,}0355$ & $0{,}015075$ & $0{,}50\%$ & $1{,}491 \times 10^{-3}$ & $0{,}62\%$ \\
$b = 3{,}0 \times 10^{-3}\text{ N}\cdot\text{m}\cdot\text{s/rad}$ & $5{,}995$ & $0{,}0358$ & $0{,}015009$ & $0{,}06\%$ & $2{,}982 \times 10^{-3}$ & $0{,}61\%$ \\
\bottomrule
\end{tabular}
\end{table}

\begin{figure}[H]
\centering
\includegraphics[width=0.95\textwidth]{grafik_eksperimen_fisik.png}
\caption{Kurva peluruhan kecepatan sudut $\omega(t)$ pada variasi torsi gesek Coulomb $\tau_c$ (kiri) dan koefisien redaman viskos $b$ (kanan).}
\label{fig:eksperimen_fisik}
\end{figure}

\subsection{Pengaruh Resolusi Encoder (PPR) dan Waktu Cuplik ($\Delta t_s$)}
Tabel~\ref{tab:eksperimen_sensor} serta Gambar~\ref{fig:eksperimen_ppr} dan Gambar~\ref{fig:eksperimen_dts} memperlihatkan hubungan kuantitatif antara spesifikasi akuisisi sensor dan galat estimasi. Peningkatan PPR menurunkan resolusi kecepatan minimum $\Delta\omega_{\min} = 2\pi / (4 \cdot \text{PPR} \cdot \Delta t_s)$ secara hiperbolik, sehingga galat OLS turun dari $> 3\%$ (pada $60\text{ PPR}$) menjadi $< 0{,}4\%$ (pada $\ge 360\text{ PPR}$). Sebaliknya, pemilihan waktu cuplik $\Delta t_s$ terlalu kecil ($0{,}005\text{ s}$) memperbesar $\Delta\omega_{\min}$ menjadi $0{,}8727\text{ rad/s}$ dan melipatgandakan derau turunan numerik hingga galat $\hat{\tau}_c$ mencapai $11{,}74\%$. Untuk mencapai target galat parameter $< 1\%$ dan resolusi $\Delta\omega_{\min} < 0{,}1\text{ rad/s}$, direkomendasikan penggunaan encoder $\ge 360\text{ PPR}$ (mode $4\times$) dengan waktu cuplik $\Delta t_s = 0{,}05\text{ s}$.

\begin{table}[H]
\centering
\caption{Pengaruh variasi resolusi encoder (PPR) dan waktu cuplik ($\Delta t_s$) terhadap galat estimasi (data simulasi).}
\label{tab:eksperimen_sensor}
\begin{tabular}{@{}cccccc@{}}
\toprule
\textbf{PPR ($4\times$)} & \textbf{$\Delta t_s$ ($\text{s}$)} & \textbf{$\Delta\omega_{\min}$ ($\text{rad/s}$)} & \textbf{$\text{RMSE }\omega$ ($\text{rad/s}$)} & \textbf{Galat $\hat{\tau}_c$ ($\%$)} & \textbf{Galat $\hat{b}$ ($\%$)} \\
\midrule
$60$ & $0{,}050$ & $0{,}5236$ & $0{,}2393$ & $3{,}25\%$ & $3{,}18\%$ \\
$100$ & $0{,}050$ & $0{,}3142$ & $0{,}1378$ & $1{,}29\%$ & $1{,}60\%$ \\
$360$ & $0{,}050$ & $0{,}0873$ & $0{,}0390$ & $0{,}06\%$ & $0{,}38\%$ \\
$1000$ & $0{,}050$ & $0{,}0314$ & $0{,}0133$ & $0{,}38\%$ & $0{,}51\%$ \\
$2000$ & $0{,}050$ & $0{,}0157$ & $0{,}0064$ & $0{,}05\%$ & $0{,}18\%$ \\
\midrule
$360$ & $0{,}005$ & $0{,}8727$ & $0{,}3560$ & $11{,}74\%$ & $9{,}28\%$ \\
$360$ & $0{,}010$ & $0{,}4363$ & $0{,}1799$ & $4{,}96\%$ & $2{,}77\%$ \\
$360$ & $0{,}020$ & $0{,}2182$ & $0{,}0950$ & $0{,}78\%$ & $2{,}13\%$ \\
$360$ & $0{,}100$ & $0{,}0436$ & $0{,}0204$ & $0{,}45\%$ & $0{,}92\%$ \\
$360$ & $0{,}250$ & $0{,}0175$ & $0{,}0076$ & $0{,}001\%$ & $0{,}26\%$ \\
\bottomrule
\end{tabular}
\end{table}

\begin{figure}[H]
\centering
\includegraphics[width=0.95\textwidth]{grafik_eksperimen_ppr.png}
\caption{Penurunan $\text{RMSE }\omega$ dan galat relatif estimasi OLS seiring peningkatan resolusi encoder (PPR).}
\label{fig:eksperimen_ppr}
\end{figure}

\begin{figure}[H]
\centering
\includegraphics[width=0.95\textwidth]{grafik_eksperimen_dts.png}
\caption{Pengaruh interval waktu cuplik $\Delta t_s$ terhadap resolusi kecepatan sudut dan galat estimasi parameter.}
\label{fig:eksperimen_dts}
\end{figure}

\section{Instrumentasi}
Rantai pengukuran sistem terdiri atas piringan optik pada poros flywheel yang memodulasi berkas cahaya menjadi dua gelombang persegi berbeda fase $90^\circ$ (kanal A dan B)~\cite{omron2020}. Rangkaian dekoder kuadratur $4\times$ mendeteksi setiap tepi naik dan turun kedua kanal sehingga melipatgandakan resolusi efektif menjadi $\text{CPR} = 4 \times \text{PPR}$. Pencacah digital menghitung selisih pulsa $\Delta N_k$ selama gerbang waktu $\Delta t_s$ yang dikendalikan oleh pewaktu mikrokontroler.

Sumber galat utama pada rantai ukur ini adalah ketidakpastian kuantisasi sebesar $\pm 1\text{ cacahan}$ atau setara pita galat $\pm \Delta\omega_{\min}$. Pada fase putaran rendah menjelang berhenti ($\omega < \Delta\omega_{\min}$), nilai $\Delta N_k$ berfluktuasi antara $0$ dan $1$ cacahan sehingga menghasilkan efek tangga diskrit pada sinyal terukur (Gambar~\ref{fig:baseline}). Pada implementasi perangkat keras nyata, keterbatasan metode pencacahan pulsa tetap (\textit{M-method}) di putaran rendah dapat diatasi dengan beralih ke pengukuran periode waktu antar-pulsa (\textit{T-method}) atau metode hibrida \textit{M/T-method}.

\begin{figure}[H]
\centering
\includegraphics[width=0.88\textwidth]{grafik_baseline_encoder.png}
\caption{Perbandingan peluruhan kecepatan sudut kontinu RK4 dengan hasil simulasi kuantisasi encoder baseline dan profil galat kuantisasinya.}
\label{fig:baseline}
\end{figure}

\section{Kesimpulan}
Model dinamika peluruhan putaran flywheel cakram pejal di bawah pengaruh gesekan Coulomb dan redaman viskos telah berhasil diselesaikan secara analitik maupun numerik (RK4) dengan galat waktu berhenti $0{,}000717\%$ dan kekekalan energi terpenuhi hingga $9{,}92 \times 10^{-9}\%$. Melalui simulasi kuantisasi sinyal \textit{incremental rotary encoder} dan regresi OLS, parameter gesekan $\tau_c$ dan $b$ dapat direkonstruksi dengan galat di bawah $0{,}4\%$ pada kondisi baseline. Berdasarkan analisis parametrik, penggunaan encoder dengan resolusi minimal $360\text{ PPR}$ (dekoding kuadratur $4\times$) dan interval waktu cuplik $\Delta t_s = 0{,}05\text{ s}$ direkomendasikan sebagai titik operasi optimal untuk mencapai akurasi estimasi parameter di bawah $1\%$ sekaligus meminimalkan efek kuantisasi pada putaran rendah.

\bibliographystyle{ieeetr}
\bibliography{referensi}

\end{document}