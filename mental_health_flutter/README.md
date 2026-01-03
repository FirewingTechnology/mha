# Mental Health Flutter App

A comprehensive mental health mobile application built with Flutter that provides appointment booking, chat, video calling, and payment features for patients, doctors, and counselors.

## 🚀 Features

### Authentication
- ✅ Email/Password login and registration
- ✅ Google Sign-In integration  
- ✅ Role-based access (Patient, Doctor, Counselor)
- ✅ Secure token management with auto-refresh

### For Patients
- 📅 Book appointments with doctors and counselors
- 💬 Real-time chat with healthcare providers
- 📹 Video calling using ZegoCloud
- 💳 Payment integration (Razorpay)
- 📋 View prescriptions and medical history
- ⭐ Review and rate doctors/counselors
- 💰 Wallet management

### For Doctors & Counselors
- 📊 Manage appointments
- 💬 Chat with patients/clients
- 📹 Video consultations
- 📝 Create prescriptions
- 🕐 Set availability schedule
- 💵 View earnings
- 👥 Patient/client management

## 🛠️ Tech Stack

- **Flutter SDK**: 3.9.2
- **State Management**: Provider
- **Networking**: Dio, Socket.IO
- **Video Calling**: ZegoCloud
- **Payment**: Razorpay
- **Authentication**: Google Sign-In
- **Storage**: Secure Storage, Shared Preferences

## 📁 Project Structure

```
lib/
├── config/          # App configuration
├── models/          # Data models
├── services/        # API services
├── providers/       # State management
├── screens/         # UI screens
├── widgets/         # Reusable widgets
└── utils/           # Helper functions
```

## ⚙️ Setup

1. **Install dependencies**
```bash
flutter pub get
```

2. **Run the app**
```bash
flutter run
```

## 🔗 Backend Integration

- **API URL**: https://mental-health-backend-5mt2.onrender.com
- **ZegoCloud App ID**: 425094433
- All endpoints configured in `lib/config/app_config.dart`

## 📱 Development Status

### ✅ Completed
- Project structure and architecture
- All data models and API services
- Authentication flow (login/register/Google)
- State management setup
- Base UI screens

### 🚧 In Progress
- Patient, Doctor, Counselor dashboards
- Chat interface
- Video calling screens
- Payment flows
- Profile management

## 🏗️ Build for Production

```bash
# Android
flutter build apk --release

# iOS  
flutter build ios --release
```

## 📄 License

This project is private and proprietary.
