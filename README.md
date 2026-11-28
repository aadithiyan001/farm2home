<!--
Farm2Home — Premium project README
Before publishing: verify the screenshot folder contents, Firebase setup steps,
and which AI modules are connected to working services.
-->

<div align="center">

<img src="assets/icon/app_icon.png" alt="Farm2Home app icon" width="112" />

<img src="https://readme-typing-svg.demolab.com?font=JetBrains+Mono&weight=700&size=34&pause=1200&color=238B57&center=true&vCenter=true&width=760&height=64&lines=Farm2Home;Connecting+Farmers+and+Markets;Technology+with+Purpose" alt="Farm2Home animated title" />

### Connecting Farmers. Empowering Agriculture.

A Flutter-based agricultural marketplace designed to make it easier for farmers and customers to discover products, coordinate procurement, and access useful agricultural information.

<br />

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=111111)](https://firebase.google.com/)
[![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=111111)](https://developer.android.com/)

[**Download Android APK**](https://github.com/aadithiyan001/farm2home/releases/latest) · [View Releases](https://github.com/aadithiyan001/farm2home/releases) · [Browse Source](https://github.com/aadithiyan001/farm2home)

</div>

---

## Table of Contents

- [Overview](#overview)
- [The Problem](#the-problem)
- [Our Approach](#our-approach)
- [Features](#features)
- [Application Showcase](#application-showcase)
- [Technology Stack](#technology-stack)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Build an Android APK](#build-an-android-apk)
- [Backend Notifications](#backend-notifications)
- [Security Notes](#security-notes)
- [Testing and Quality Checks](#testing-and-quality-checks)
- [Releases](#releases)
- [Smart India Hackathon 2026](#smart-india-hackathon-2026)
- [Future Scope](#future-scope)
- [Development Tools](#development-tools)
- [Project Information](#project-information)
- [License](#license)

---

## Overview

**Farm2Home** is a mobile application project focused on improving digital access to agricultural markets. It is designed to bring farmers and customers closer through product discovery, marketplace features, procurement coordination, and farming-related information.

The project brings several agriculture-focused modules together in one Flutter application, with Firebase used for backend services. A separate Node.js script is included for server-side Firebase Cloud Messaging (FCM) notifications.

> **Project principle:** make agricultural marketplace interactions clearer, more accessible, and easier to coordinate through mobile technology.

## The Problem

Farmers may face challenges such as limited visibility into available markets, difficulty reaching potential buyers, fragmented procurement coordination, and limited access to timely agricultural information. The number of intermediaries and the exact challenges vary by crop, region, and supply chain.

Farm2Home explores a digital approach to these challenges by providing a shared place to discover products and manage related marketplace and procurement activities.

## Our Approach

Farm2Home is designed around three connected areas:

1. **Marketplace access** — help users discover agricultural products and product information.
2. **Procurement coordination** — bring booking, pickup, tracking, and payment-status modules into the app.
3. **Agricultural assistance** — provide market information and AI-assisted feature areas where the relevant services and data are configured.

The application is a technology project, not a guarantee of crop prices, buyer availability, disease diagnosis, or financial outcomes.

## Features

The application includes the following feature areas and modules.

### Marketplace and Product Management

| Module | Purpose |
|---|---|
| Tamil Nadu Marketplace | Browse agricultural marketplace listings |
| Product Registration | Add agricultural products to the app |
| My Products | Manage a user's listed products |
| Public Profile | Present user or farmer profile information |
| Sell Location Map | Show a product or selling location |

### Procurement and Logistics

| Module | Purpose |
|---|---|
| Pickup Slot | Coordinate a pickup time slot |
| Vehicle Section | Display or manage vehicle-related information |
| Booking Confirmation | Present booking confirmation details |
| Procurement Tracking | Follow procurement progress |
| Nearby Procurement Hubs | Find relevant procurement-hub information |
| Payment Status | View payment-status information |

### Smart Agriculture and AI-Assisted Modules

| Module | Intended purpose |
|---|---|
| AI Analysis | Present AI-assisted agricultural analysis |
| AI Recommendations | Provide crop-related recommendations |
| AI Chatbot | Support farming-related questions |
| Crop Price Prediction | Estimate possible crop-price trends from available data |
| Crop Disease Detection | Assist with identifying possible crop-disease symptoms |
| Demand Forecasting | Estimate potential demand patterns |
| Language Translation | Support communication across languages |
| Crop Care | Provide crop-care information |
| Weather | Present weather-related information |

**Implementation note:** the feature names above describe the app's modules and intended capabilities. Live AI output depends on the relevant model/API, data source, backend connection, and configuration being implemented and tested. Predictions and AI-generated suggestions should be treated as decision support, not as guaranteed results or a substitute for qualified agricultural advice.

### Market Information

- Market Insights
- Today's Updates
- Agricultural and procurement-related information

## Application Showcase

A look at the current Farm2Home Android application.

<div align="center">

<table>
  <tr>
    <td align="center" width="33%">
      <img src="screenshots/homepage.png" alt="Farm2Home home screen" width="220" />
      <br /><strong>Home</strong>
    </td>
    <td align="center" width="33%">
      <img src="screenshots/marketplace.png" alt="Farm2Home marketplace screen" width="220" />
      <br /><strong>Marketplace</strong>
    </td>
    <td align="center" width="33%">
      <img src="screenshots/profile.png" alt="Farm2Home profile screen" width="220" />
      <br /><strong>Profile</strong>
    </td>
  </tr>
</table>

[View all screenshots](https://github.com/aadithiyan001/farm2home/tree/main/screenshots)

</div>

## Technology Stack

| Technology | Role in the project |
|---|---|
| [Flutter](https://flutter.dev/) | Mobile application framework |
| [Dart](https://dart.dev/) | Application programming language |
| [Firebase](https://firebase.google.com/) | Backend and cloud services |
| [Node.js](https://nodejs.org/) | Runtime for the separate notification script |
| [Firebase Admin SDK](https://firebase.google.com/docs/admin/setup) | Server-side Firebase messaging integration |
| [Firebase Cloud Messaging](https://firebase.google.com/docs/cloud-messaging) | Push-notification delivery |
| [Android Studio](https://developer.android.com/studio) | Development and Android testing environment |

## Architecture

The diagram below is a **high-level project view**. It shows the known Flutter, Firebase, and notification components; AI connections are represented as optional because their live provider configuration has not been verified here.

```mermaid
flowchart TB
    USERS[Farmers and Customers]
    APP[Farm2Home Mobile App<br/>Flutter and Dart]
    MODULES[Marketplace · Products<br/>Procurement · Market Information]
    FIREBASE[Firebase Backend]
    NOTIFY[Node.js FCM Dispatcher<br/>Firebase Admin SDK]
    FCM[Firebase Cloud Messaging]
    AI[AI Models or APIs<br/>when configured]

    USERS --> APP
    APP --> MODULES
    APP <--> FIREBASE
    NOTIFY --> FCM
    FCM --> APP
    APP -. optional integration .-> AI
```

## Project Structure

The repository is organised around the Flutter application, platform-specific folders, assets, and the notification component.

```text
farm2home/
├── android/                  # Android platform project
├── ios/                      # iOS platform project
├── web/                      # Flutter web platform files
├── assets/
│   ├── crops/
│   ├── vehicles/
│   ├── farmers/
│   ├── hero/
│   └── icon/
├── backend/
│   └── send_fcm_notification.js
├── lib/
│   ├── models/
│   ├── screens/
│   ├── services/
│   ├── state/
│   ├── theme/
│   └── widgets/
├── screenshots/
├── pubspec.yaml
├── pubspec.lock
├── analysis_options.yaml
├── .gitignore
└── README.md
```

## Getting Started

These instructions describe the standard Flutter workflow. A local run also requires the Firebase configuration expected by this project.

### Prerequisites

- Flutter SDK and Dart SDK
- Android Studio with the Android SDK
- Git
- Access to the Farm2Home repository
- The Firebase app configuration required by the project

### 1. Clone the repository

```bash
git clone https://github.com/aadithiyan001/farm2home.git
cd farm2home
```

The repository is currently private. A GitHub account must be granted repository access before cloning it.

### 2. Install Flutter dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

Set up the Firebase configuration required by the Flutter app and the Android project. Use the configuration belonging to the correct Firebase project and keep administrative credentials outside the source repository.

### 4. Run the application

Connect an Android device with debugging enabled or start an Android emulator, then run:

```bash
flutter run
```

## Build an Android APK

To generate a release APK:

```bash
flutter build apk --release
```

The standard Flutter output path is:

```text
build/app/outputs/flutter-apk/app-release.apk
```

The `build/` directory contains generated files and should not be uploaded as source code. Publish the APK as a GitHub Release asset instead.

## Backend Notifications

The repository includes `backend/send_fcm_notification.js`, a Node.js reference script using the Firebase Admin SDK to send Firebase Cloud Messaging notifications for example application events.

The script is intended to run in a trusted server-side environment. It is **not** part of the Flutter client and must not be packaged into the Android app. A valid Firebase Admin service-account credential must be supplied securely through the server environment; never commit the credential JSON file or paste private keys into source code.

## Security Notes

- Never commit Firebase service-account JSON files, private API keys, signing keys, or passwords.
- Keep `.env`, `serviceAccountKey.json`, keystores, and local machine configuration out of Git.
- Apply Firebase Security Rules that match the app's data-access requirements.
- Validate data and permissions on trusted backend services; do not rely only on client-side checks.
- Review the repository for accidentally committed credentials before changing its visibility.

## Testing and Quality Checks

Run these checks from the project root when the relevant dependencies and tests are available:

```bash
flutter doctor -v
flutter analyze
flutter test
flutter build apk --release
```

A successful local build does not by itself verify every app flow, Firebase rule, notification route, or AI integration. Test those features on the intended device and backend environment before publishing a release.

## Releases

### Latest Android Release

[![Download latest APK](https://img.shields.io/badge/Download-Latest%20Android%20APK-238636?style=for-the-badge&logo=android&logoColor=white)](https://github.com/aadithiyan001/farm2home/releases/latest)

- **Latest GitHub release tag:** `v1.0.1`
- **Release asset:** `app-arm64-v8a-release.apk`
- **Package format:** Android APK (ARM64)
- **Release page:** [GitHub Releases](https://github.com/aadithiyan001/farm2home/releases)

> The release tag is the GitHub release identifier. The Flutter package version in `pubspec.yaml` is maintained separately.

The `releases/latest` link points to the newest published GitHub Release. Since the repository is private, only users with repository access can view the release and download its assets.

## Smart India Hackathon 2026

Farm2Home was developed as a project for **Smart India Hackathon (SIH) 2026**. The project explores how mobile technology, digital marketplaces, cloud services, and AI-assisted capabilities can support agricultural market access and procurement coordination.

## Future Scope

Potential areas for continued development include:

- Connect and validate AI modules against reliable, region-appropriate data sources.
- Improve the quality and explainability of crop-price and demand estimates.
- Expand regional-language support.
- Strengthen marketplace discovery and procurement workflows.
- Improve accessibility, performance, and usability across devices.
- Add automated tests for critical application and backend flows.

## Development Tools

The following tools supported the development workflow:

- **Android Studio** — application development and Android testing.
- **Google Antigravity** — AI-assisted development support.
- **ChatGPT** — technical guidance, debugging support, and problem-solving assistance.

These are development tools; the core application technologies are listed separately in the Technology Stack section.

## Project Information

| Item | Details |
|---|---|
| Project name | Farm2Home |
| Domain | Agriculture technology |
| Application type | Mobile application |
| Framework | Flutter |
| Language | Dart |
| Backend | Firebase |
| Notification component | Node.js and Firebase Admin SDK |
| Latest GitHub release tag | `v1.0.1` |
| Project context | Smart India Hackathon 2026 |

## License

No open-source license has been added to this repository. Until a license is selected and included, do not assume that permission has been granted to reuse, modify, or redistribute this project's code or assets.

---

<div align="center">

### Farm2Home

**Connecting Farmers. Empowering Agriculture.**

*Technology with purpose. Built around agriculture.*

</div>
