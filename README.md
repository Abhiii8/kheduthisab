# 🌾 Khedut Hisab (ખેડૂત હિસાબ)

> [!IMPORTANT]
> **Private Project — Portfolio & Placement Review Only**
>
> This is a **private, proprietary project** and is **not open-source**. It has been made publicly visible **solely for placement companies and recruiters** to review my work.
>
> **Do not copy, clone, fork, redistribute, modify, or use** any part of this codebase, assets, or architecture for any personal, academic, or commercial purpose without explicit written permission from the author.

A premium, state-of-the-art agriculture management platform designed for modern farmers to track seasonal records, cash flow, and labor details with absolute precision.

---

## 🚀 Hosting Details
- **Domain:** [Kheduthisab.arcenix.xyz](http://Kheduthisab.arcenix.xyz)
- **Primary Color:** Forest Green (`#1B4332`)
- **Typography:** Outfit (Premium SaaS Style)

---

## 🗄️ Database Configuration (Production)
For hosting on a live server (cPanel/MySQL), use the following credentials:

| Setting | Value |
|---------|-------|
| **Database Name** | `loadmarx_Kheduthisab` |
| **Database User** | `loadmarx_Abhi` |
| **Host** | `localhost` |
| **Collation** | `utf8mb4_general_ci` |

---

## 🛠️ Installation & Setup

### 1. Server-Side (cPanel)
1. Log in to your **cPanel**.
2. Go to **MySQL® Databases** and create `loadmarx_Kheduthisab`.
3. Create user `loadmarx_Abhi` and assign it to the database with **ALL PRIVILEGES**.
4. Open **phpMyAdmin**, select the database, and import the `hosting/schema.sql` file provided in the project root.
5. Upload `hosting/api.php` to your server and update the `$db_name`, `$username`, and `$password` inside the script.

### 2. Client-Side (Flutter APK)
1. Open `lib/services/api_service.dart`.
2. Update the `baseUrl` to point to your live API (e.g., `https://Kheduthisab.arcenix.xyz/api.php`).
3. Build the release APK:
   ```powershell
   flutter build apk --release
   ```
4. **Deploy APK**:
   - Create a folder named `assets` on your cPanel (same level as `index.php`).
   - Rename your APK to `Khedut-Hisab.apk` and upload it into that `assets` folder.
   - Users can now download it via the "Download" button on your website.

---

## 🔐 Security Features
- **Email Authentication**: Secure signup and login using email and encrypted passwords.
- **Multi-User Isolation**: Every user’s data is stored in a separate, isolated store in the MySQL database.
- **4-Digit Passcode**: Set a quick-access PIN from **Settings** for faster daily logins.
- **Biometric Unlock**: Integrated Fingerprint and Face Recognition support.

---

## 📊 Feature Highlights
- **Detailed Ledger View**: Depth-first view of every single entry (Rokad, Anaj, Majoor).
- **Dynamic Units**: Automatically toggles between **KG** and **MANN** based on your settings.
- **Premium Reports**: Professional Tally-style PDF reports for Labor and Owners.
- **Gujarati Support**: Full native language support for all records and printed reports.

---

## 📂 Project Structure
- `lib/services/`: API and Authentication core logic.
- `lib/screens/`: High-end Glassmorphic UI screens.
- `hosting/`: Production-ready PHP API and MySQL Schema.
- `assets/translations/`: Localization files for English and Gujarati.

---
© 2026 Khedut Hisab. All rights reserved.
