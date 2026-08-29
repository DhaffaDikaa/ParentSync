<div align="center">

  <img src="'assets/images/logo.png'" alt="ParentSync logo" width="180" />


  # ParentSync

  **Aplikasi manajemen tugas kolaboratif untuk keluarga dan pasangan dengan fitur peringatan panggilan darurat untuk tugas prioritas.**

  <br />

  ![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
  ![Platform](https://img.shields.io/badge/Platform-Web-4285F4?style=for-the-badge&logo=googlechrome&logoColor=white)
  ![Framework](https://img.shields.io/badge/Framework-Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
  ![Backend](https://img.shields.io/badge/Backend-Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)

</div>

---

## Table of contents

- [Project overview](#project-overview)
- [Key features](#key-features)
- [Technology stack](#technology-stack)
- [Project structure](#project-structure)
- [Getting Started](#getting-started)
- [Team](#team)

## Project overview

| Item | Details |
| --- | --- |
| Application Type | Cross-platform |
| Primary Platform | Android / Web |

ParentSync adalah aplikasi manajemen tugas bersama yang dirancang untuk membantu pasangan dan keluarga mengoordinasikan rutinitas harian dan tanggung jawab mereka. Dengan sinkronisasi *real-time* dan sistem notifikasi "Urgent Call" layar penuh untuk tugas berprioritas tinggi, aplikasi ini memastikan tidak ada pekerjaan penting yang terlewat, sehingga menciptakan kedisiplinan dan keharmonisan di dalam rumah tangga.

## Key features

| Feature | What the user can do |
| --- | --- |
| Shared Task Management | Membuat, menugaskan, dan melacak tugas rumah tangga secara *real-time* di dalam ruangan keluarga yang sama. |
| Urgent Call Alerts | Menerima notifikasi panggilan layar penuh (full-screen intent) yang menembus *lock screen* untuk tugas berprioritas tinggi/mendesak. |
| Family Rooms | Membuat ruangan khusus atau bergabung menggunakan kode unik untuk berkolaborasi bersama anggota keluarga. |
| Real-time Synchronization | Melihat pembaruan tugas, penyelesaian, dan penugasan baru secara instan di semua perangkat yang terhubung. |

## Technology stack

| Category | Technology | Purpose |
| --- | --- | --- |
| Frontend | Flutter (Dart) | Pengembangan UI aplikasi *cross-platform*. |
| Architecture | Feature-First | Pemisahan *codebase* agar lebih terstruktur dan mudah dirawat (*scalable*). |
| State Management | Provider | Manajemen *state* yang efisien dan injeksi dependensi antar modul. |
| Backend & Database | Supabase (PostgreSQL) | Layanan *backend* dan sinkronisasi basis data secara *real-time*. |
| Authentication | Supabase Auth | Autentikasi dan manajemen sesi pengguna yang aman. |
| Push Notifications | Firebase Cloud Messaging (FCM) & Awesome Notifications | Menangani notifikasi latar belakang dan peringatan darurat dengan suara kustom. |

## Project structure

```text
lib/
├── core/            # Konfigurasi global, layanan (Notifikasi), dan rute aplikasi
├── features/        # Modul fitur utama aplikasi (Feature-First Architecture)
│   ├── auth/        # Fitur autentikasi, splash screen, dan orientasi (onboarding)
│   ├── home/        # Navigasi utama dan dasbor keluarga
│   ├── profile/     # Manajemen profil pengguna dan pengaturan notifikasi
│   ├── rooms/       # Fitur pembuatan dan manajemen anggota ruangan keluarga
│   └── tasks/       # Pembuatan tugas, pelacakan, dan tampilan Urgent Call
├── firebase_options.dart # Konfigurasi Firebase untuk layanan Push Notification
└── main.dart        # Entry point aplikasi dan inisialisasi MultiProvider
```
## Getting Started

To get a local copy up and running, follow these simple steps.

### Prerequisites

*   Flutter SDK installed on your machine.
*   An editor like VS Code or Android Studio.

### Installation

1.  **Clone the repo**
    ```sh
    git clone https://github.com/DhaffaDikaa/ParentSync
    ```
2.  **Navigate to the project directory**
    ```sh
    cd [DIRECTORY]
    ```
3.  **Install dependencies**
    ```sh
    flutter pub get
    ```
4.  **Run the app**
    ```sh
    flutter run
    ```

---

## Team

<!-- Required. Add or remove rows to match the team. -->

| Name | Role | Responsibilities | Contact |
| --- | --- | --- | --- |
| Viona Putri Maghfiroh  | Product Manager | Merancang visi produk, mengelola prioritas fitur, dan menyusun alur kerja aplikasi secara keseluruhan. | https://www.linkedin.com/in/viona-putrim-/recent-activity/all/ |
| [Tiara Aristawidya] | UI/UX Designer | Merancang antarmuka (UI), membuat mockup, dan memastikan pengalaman pengguna (UX) yang nyaman serta intuitif.| linkedin.com/tiararistaw|
| Muhammad Dhaffa Andika Natsir Putra | Mobile Engineer | Mengembangkan aplikasi cross-platform dengan Flutter, mengintegrasikan database Supabase | https://www.linkedin.com/in/muhammad-dhaffa-andika/ |