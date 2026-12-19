# Myan Portfolio (Android APK — Flutter + Dart)

> **Build a verified global portfolio and get hired faster.**  
> Copyright (c) 2026 **LYNX**. All rights reserved.

## Features
- **Sign In & Sign Up (18+ Age Gate)** required for professional accounts
- **Worldwide Portfolio Discovery Feed** combining Linktree-style links and Credly-style verified credentials
- **Liquid Glass UI & Blur Backgrounds** with **Day / Night** theme toggle
- **Bilingual Support:** Live **English / မြန်မာ (Burmese Unicode)** switching
- **Global Degrees & Certificates** with external course verification URLs
- **Myanmar Educational MM Verification Portal** for companies, institutes, and academies to authorize certificates before they appear on public profiles
- **Settings & About** with open-source **MIT License** credits

## Build Android APK

### Option 1: GitHub Actions (No Local Setup)
1. Push this project to a GitHub repository.
2. Open the **Actions** tab and run **Build Myan Portfolio Android APK**.
3. Download `myan-portfolio-release-apk` (`app-release.apk`).

### Option 2: Local Flutter CLI
```bash
flutter pub get
flutter build apk --release
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk`
