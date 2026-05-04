# Corpocafe - Premium Food Delivery App

A fully modernized Flutter food delivery application with a consistent design system, robust navigation, and integrated Razorpay payments.

## ✨ Features
- **Premium UI/UX**: Unified design system using Inter fonts and a vibrant color palette.
- **Role-Based Dashboards**: Specialized panels for Users, Admins, Chefs, Staff, and Managers.
- **End-to-End Ordering**: Discovery -> Menu -> Cart -> Payment -> Success.
- **Razorpay Integration**: Secure online payment flow with support for COD.
- **Real-time State**: Powered by Firebase Firestore and Provider.

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (^3.10.7)
- Firebase Account (for backend services)
- Razorpay Test Key

### Installation
```bash
flutter pub get
```

### Run the App
```bash
flutter run
```

## 🔐 Testing Credentials (Dummy Auth)

| Role | Email | Password |
| :--- | :--- | :--- |
| **User** | `user@foodie.com` | `123456` |
| **Admin** | `admin@foodie.com` | `123456` |
| **Chef** | `chef@foodie.com` | `123456` |
| **Staff** | `staff@foodie.com` | `123456` |
| **Manager** | `manager@foodie.com` | `123456` |

## 🎨 Design System
Defined in `lib/theme/app_theme.dart`.

- **Primary Color**: `#FF6B35` (Vibrant Orange)
- **Typography**: Inter (Google Fonts)
- **Components**: Rounded cards (16px), Elevated buttons (14px radius), Floating SnackBars.

## 🛠 Project Structure
- `lib/theme`: Global styles and themes.
- `lib/providers`: State management (Cart, etc.).
- `lib/screens`: All screen implementations organized by role.
- `lib/widgets`: Reusable UI components.
