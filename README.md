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
| Procurement | Coordinate pickup and bookings |
| Market information | Access agricultural updates |
| Smart agriculture | Explore AI-assisted agricultural services |

---

## 🚀 Features

### 🛒 Marketplace

- Tamil Nadu agricultural marketplace.
- Agricultural product discovery.
- Product registration.
- My Products management.
- Public user profiles.
- Selling location information.

### 🚚 Procurement and Logistics

- Pickup slot interface.
- Vehicle-related information.
- Booking confirmation.
- Procurement tracking.
- Nearby procurement hub information.
- Payment-status interface.

### 🤖 Smart Agriculture

The project includes feature areas intended for future intelligent agricultural assistance.

| Feature | Purpose |
|---|---|
| AI Chatbot | Farming-related questions |
| Crop Recommendations | Crop-related suggestions |
| Price Prediction | Crop-price estimation |
| Disease Detection | Possible crop-disease identification |
| Demand Forecasting | Demand estimation |
| Language Translation | Multilingual communication |
| Crop Care | Agricultural guidance |
| Weather | Weather information |

**Implementation status:** The presence of a feature interface does not necessarily mean its AI service is connected. Live functionality depends on the relevant API, backend, and data integrations.

### 📊 Market Information

- Market Insights.
- Today's Updates.
- Agricultural information.
- Procurement-related information.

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

<div align="center">

| Technology | Purpose |
|---|---|
| Flutter | Mobile application framework |
| Dart | Application programming language |
| Android Studio | Android development |
| Node.js | Separate optional notification component |
| Firebase Admin SDK | Optional server-side notification integration |
| Firebase Cloud Messaging | Optional push notifications |

</div>

### Application Architecture

```mermaid
flowchart TD
    A["Farmers and Customers"] --> B["Farm2Home Mobile App"]
    B --> C["Demo Authentication"]
    B --> D["Marketplace"]
    B --> E["Product Management"]
    B --> F["Procurement Features"]
    B --> G["Agricultural Information"]
    H["Optional Node.js Service"] -.-> I["Firebase Cloud Messaging"]
```

*The notification component is separate from the current demo authentication flow.*

---

## 🏗️ Project Structure

```text
farm2home/
│
├── android/
├── ios/
├── macos/
├── web/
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
│
├── pubspec.yaml
├── pubspec.lock
├── analysis_options.yaml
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

The current demo authentication flow does not require Firebase authentication configuration.

### Build a Release APK

```bash
flutter build apk --release
```

Standard output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Publish the generated APK through GitHub Releases rather than committing generated build files to the source repository.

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
- [x] Demo authentication integration.
- [x] GitHub source repository.
- [x] v1.0.2 Android release.
- [ ] Improve marketplace workflows.
- [ ] Strengthen application testing.
- [ ] Develop production-ready authentication and backend.
- [ ] Integrate and validate AI-assisted services.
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

No open-source license has currently been added to this repository. All rights remain with the respective owners unless a license is added.

---

<div align="center">

<img src="assets/icon/app_icon.png" width="76" alt="Farm2Home logo"/>

# 🌱 Farm2Home

### Connecting Farmers. Empowering Agriculture.

**Technology with Purpose. Innovation for Agriculture.**

[Download App](https://github.com/aadithiyan001/farm2home/releases/latest) · [GitHub Repository](https://github.com/aadithiyan001/farm2home)

<sub>Built with Flutter and Dart.</sub>

</div>
