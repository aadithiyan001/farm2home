 <div align="center">

<img src="assets/icon/app_icon.png" width="120" alt="Farm2Home logo" />

# 🌱 Farm2Home

### Connecting Farmers. Empowering Agriculture.

**A smarter connection between farms and homes.**

<img src="https://readme-typing-svg.demolab.com?font=JetBrains+Mono&weight=700&size=22&duration=3000&pause=1000&color=238B57&center=true&vCenter=true&width=700&lines=Technology+for+Agriculture;Connecting+Farmers+and+Customers;Building+a+Smarter+Marketplace;Innovation+for+Tomorrow's+Farming" alt="Animated Farm2Home tagline" />

<br/>

[![Download APK](https://img.shields.io/badge/Download-Android%20APK-238B57?style=for-the-badge&logo=android&logoColor=white)](https://github.com/aadithiyan001/farm2home/releases/latest)
[![Latest Release](https://img.shields.io/badge/Release-v1.0.2-2E8B57?style=for-the-badge)](https://github.com/aadithiyan001/farm2home/releases)
[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart)](https://dart.dev/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)

[Explore Project](#-about-the-project) · [Features](#-features) · [Installation](#-getting-started) · [Roadmap](#-roadmap)

</div>

---

## 🌾 About the Project

**Farm2Home** is an agricultural technology project developed to connect farmers and customers through a digital marketplace.

The platform aims to simplify agricultural product discovery, improve marketplace accessibility, and support procurement-related activities through a mobile application.

Our vision is to create a more accessible agricultural ecosystem where technology helps bridge the gap between farmers and consumers.

> From the farm to the home — making agricultural connections simpler.

## 🎯 The Problem We're Addressing

Traditional agricultural marketplaces can involve several challenges:

- Limited direct access between farmers and customers.
- Dependence on multiple intermediaries.
- Difficulty discovering suitable markets.
- Challenges in coordinating product pickup and procurement.
- Limited access to useful agricultural information.

## 💡 Our Solution

Farm2Home brings different agricultural marketplace activities together in one application.

| Area | Purpose |
|---|---|
| Marketplace | Discover agricultural products |
| Farmer services | Manage product listings |
| Procurement | Explore pickup and booking workflows |
| Market information | Access agricultural reference information |
| Smart agriculture | Explore rule-based agricultural assistance |

---

## 🚀 Features

### 🛒 Marketplace

- Tamil Nadu agricultural marketplace interface.
- Agricultural product discovery.
- Product registration.
- My Products management.
- User profile features.
- Selling location information.

### 🚚 Procurement and Logistics

- Pickup slot interface.
- Vehicle-related information.
- Booking confirmation interface.
- Procurement tracking interface.
- Procurement hub information.
- Payment-status interface.

*Note: Procurement and booking workflows are currently part of the application prototype. They are not connected to a live logistics or payment backend.*

### 🤖 Smart Agriculture

The application includes agricultural assistance features using local rule-based logic and prototype interfaces.

| Feature | Purpose | Current implementation |
|---|---|---|
| Crop Recommendations | Crop-related suggestions | Rule-based prototype |
| Crop Analysis | Basic agricultural analysis | Local simulation |
| Price Prediction | Crop-price estimation | Not connected to a live prediction model |
| Disease Detection | Possible crop-disease identification | Not connected to a production AI model |
| Demand Forecasting | Demand estimation | Rule-based simulation |
| AI Chatbot | Farming-related questions | Not connected to a live AI service |
| Language Translation | Multilingual communication | Integration planned |
| Crop Care | Agricultural guidance | Prototype feature |

**Implementation transparency:** These feature names describe the intended functionality. They should not be interpreted as proof of connected AI models, external APIs, or production-ready services.

### 📊 Market Information

- Market Insights.
- Agricultural updates.
- APMC reference market prices.
- Procurement-related information.

*Market prices are static reference data and are not real-time market feeds.*

### 🔔 Notifications

- Android local notification support.
- Notification scheduling using Flutter notification packages.
- Separate optional Node.js Firebase Cloud Messaging reference script.

*Remote push notifications are not integrated into the main Flutter application.*

### 📴 Offline Support

- Local application data storage.
- Local offline queue management.
- Local-only synchronization workflow.

*The current synchronization feature does not upload queued data to a remote server.*

---

## 📱 Application Showcase

<div align="center">

### Explore the Farm2Home experience

<table>
<tr>
<td align="center">
<img src="screenshots/homepage.png" width="210" alt="Home screen"/>
<br/><b>Home</b>
</td>
<td align="center">
<img src="screenshots/marketplace.png" width="210" alt="Marketplace"/>
<br/><b>Marketplace</b>
</td>
<td align="center">
<img src="screenshots/profile.png" width="210" alt="Profile"/>
<br/><b>Profile</b>
</td>
</tr>
</table>

[View All Application Screenshots →](https://github.com/aadithiyan001/farm2home/tree/main/screenshots)

</div>

---

## ⚙️ Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Mobile application framework |
| Dart | Application programming language |
| SharedPreferences | Local demo authentication and preferences |
| flutter_local_notifications | Android local notifications |
| timezone | Notification scheduling support |
| flutter_map | Map interface |
| OpenStreetMap | Map tile data |
| geolocator | Location functionality |
| Node.js | Separate optional notification reference component |
| Firebase Admin SDK | Optional server-side notification reference |
| Firebase Cloud Messaging | Optional remote notification integration |

**Backend status:** The current Flutter application operates primarily as a local prototype. It does not have a connected production backend, live authentication service, payment gateway, or external AI API.

### Application Architecture

```mermaid
flowchart TD
    A["Farmers and Customers"] --> B["Farm2Home Flutter App"]
    B --> C["Local Demo Authentication"]
    B --> D["Marketplace"]
    B --> E["Product Management"]
    B --> F["Procurement Features"]
    B --> G["Agricultural Information"]
    B --> H["Local Storage"]
    I["Optional Node.js Reference Script"] -.-> J["Firebase Cloud Messaging"]
```

*The optional notification reference component is separate from the current demo authentication and application workflows.*

---

## 🏗️ Project Structure

```text
farm2home/
│
├── android/
├── ios/
├── macos/
├── web/
├── windows/
├── linux/
│
├── assets/
│   ├── crops/
│   ├── vehicles/
│   ├── farmers/
│   ├── hero/
│   └── icon/
│
├── backend/
│   └── send_fcm_notification.js
│
├── lib/
│   ├── models/
│   ├── screens/
│   ├── services/
│   ├── state/
│   ├── theme/
│   └── widgets/
│
├── screenshots/
│   ├── homepage.png
│   ├── marketplace.png
│   └── profile.png
│
├── test/
│   ├── ai_procurement_test.dart
│   ├── final_ui_features_test.dart
│   └── widget_test.dart
│
├── .gitignore
├── analysis_options.yaml
├── LICENSE
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

---

## 💻 Getting Started

### Requirements

- Flutter SDK
- Dart SDK
- Android Studio
- Android SDK
- Git
- Android device or emulator

### 1. Clone the repository

```bash
git clone https://github.com/aadithiyan001/farm2home.git
```

Navigate into the project:

```bash
cd farm2home
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Run the application

```bash
flutter run
```

The current demo authentication flow uses local storage and does not require Firebase Authentication configuration.

### 4. Run static analysis

```bash
flutter analyze
```

### 5. Run tests

```bash
flutter test
```

### 6. Build a Release APK

```bash
flutter build apk --release
```

Standard output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Publish generated APKs through GitHub Releases rather than committing generated build files to the source repository.

---

## 🔐 Demo Authentication

Farm2Home currently provides local demo authentication.

- Farmer Demo access.
- Customer Demo access.
- Local session and preference storage.
- SharedPreferences-based demo flow.

**Important:** This is not production authentication. The current implementation does not provide server-side identity verification, OTP authentication, or Firebase Authentication.

---

## 📦 Latest Release

<div align="center">

### Farm2Home v1.0.2

<img src="https://img.shields.io/badge/STATUS-PUBLISHED-238B57?style=for-the-badge" alt="Published"/>

**Android Release**

[![Download APK](https://img.shields.io/badge/Download%20Farm2Home-APK-238B57?style=for-the-badge&logo=android)](https://github.com/aadithiyan001/farm2home/releases/latest)

</div>

| Release information | Details |
|---|---|
| Version | v1.0.2 |
| Platform | Android |
| APK | app-arm64-v8a-release.apk |
| Architecture | ARM64 |
| Distribution | GitHub Releases |

[View all releases →](https://github.com/aadithiyan001/farm2home/releases)

---

## 🗺️ Roadmap

Our development direction:

- [x] Flutter application development.
- [x] Initial Android APK release.
- [x] Local demo authentication.
- [x] GitHub source repository.
- [x] v1.0.2 Android release.
- [x] Android local notification support.
- [ ] Improve marketplace workflows.
- [ ] Strengthen application testing.
- [ ] Develop production-ready authentication and backend.
- [ ] Integrate and validate AI-assisted services.
- [ ] Integrate live agricultural market data.
- [ ] Expand multilingual support.
- [ ] Improve application accessibility.

*The roadmap describes planned work, not completed functionality.*

---

## 🔐 Security

- Never commit private API keys or passwords.
- Keep service-account credentials outside GitHub.
- Do not upload `.env` files containing secrets.
- Keep Android signing keys private.
- Validate backend permissions and data.
- Review repository contents before changing its visibility.
- Restrict client API keys through the relevant provider settings.

---

## 🏆 Project Background

**Smart India Hackathon 2026**

Farm2Home was developed in the context of Smart India Hackathon 2026, exploring how technology can help address agricultural marketplace challenges.

The project combines mobile application development, agricultural use cases, and ideas for intelligent digital services.

---

## 🔮 Future Scope

- AI-assisted crop recommendations.
- Reliable crop-price analysis.
- Crop disease identification integrations.
- Demand forecasting.
- Regional-language support.
- Improved procurement management.
- Production backend and authentication.
- Better accessibility and performance.

---

## 🧰 Development Tools

| Tool | Usage |
|---|---|
| Android Studio | Development and testing |
| Google Antigravity | AI-assisted coding |
| ChatGPT | Technical guidance and debugging |
| Canva | Visual design and project presentation |

---

## 📄 License

Farm2Home's original source code is licensed under the **MIT License**.

Copyright (c) 2026 Aadithiyan G. J.

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.

See the [LICENSE](LICENSE) file for the complete license terms.

**Third-party resources:** Images, icons, libraries, fonts, map tiles and other external resources may have their own licenses and usage conditions. They are not automatically covered by this project's MIT License.

---

<div align="center">

<img src="assets/icon/app_icon.png" width="76" alt="Farm2Home logo"/>

# 🌱 Farm2Home

### Connecting Farmers. Empowering Agriculture.

**Technology with Purpose. Innovation for Agriculture.**

[Download App](https://github.com/aadithiyan001/farm2home/releases/latest) · [GitHub Repository](https://github.com/aadithiyan001/farm2home)

<sub>Built with Flutter and Dart.</sub>

</div>
