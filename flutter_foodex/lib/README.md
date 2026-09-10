# FoodEx - Flutter & Dart Food Delivery App (iOS & Android)

A complete, production-grade food delivery application crafted in **Flutter & Dart**, modeled after modern food delivery platforms like Zomato and Swiggy.

## 📱 Supported Platforms
- **Android**: API 21+ (Lollipop through Android 14+)
- **iOS**: iOS 13+ (iPhone & iPad with Cupertino & Material Design 3)

---

## 🏗️ Architecture & Code Pattern

This Flutter codebase follows **Clean Architecture & MVVM (Model-View-ViewModel / Provider Pattern)**:

```
flutter_foodex/
├── pubspec.yaml                 # Dependencies (provider, intl, cupertino_icons)
└── lib/
    ├── main.dart                # Application entrypoint & MultiProvider setup
    ├── models/                  # Core domain entities & data serialization
    │   ├── restaurant.dart      # Restaurant schema with reviews, distance & menu
    │   ├── menu_item.dart       # Dish details, veg/non-veg, bestsellers
    │   ├── cart_item.dart       # Cart state entity with quantity calculations
    │   └── order.dart           # Order entity & live OrderStatus enum
    ├── providers/               # State management (ChangeNotifier / Provider)
    │   └── foodex_provider.dart # Cart state, search/filter logic & order simulation
    ├── theme/                   # Centralized design system
    │   └── app_theme.dart       # Zomato Red (#E23744), typography, rating badges
    └── views/                   # Presentation layer
        ├── screens/
        │   ├── home_screen.dart             # Discovery, search, category carousel & filters
        │   ├── restaurant_detail_screen.dart# Parallax banner, menu, veg toggle & cart bar
        │   ├── cart_screen.dart             # Bill breakdown, address changer & tip picker
        │   ├── order_tracking_screen.dart   # Live tracking stepper & OTP verification
        │   └── profile_screen.dart          # User info, address management & past orders
        └── widgets/
            ├── veg_indicator.dart           # Standard Veg/Non-Veg symbol (FSSAI style)
            ├── restaurant_card.dart         # Image banner, rating badge, ETA pill
            └── menu_item_card.dart          # Add/Increment/Decrement stepper card
```

---

## 🚀 How to Run

### 1. Install Dependencies
```bash
cd flutter_foodex
flutter pub get
```

### 2. Run on Android
```bash
flutter run -d android
```

### 3. Run on iOS
```bash
cd ios && pod install && cd ..
flutter run -d ios
```

---

## 🔥 Optional Firebase Integration (Android & iOS)

To connect live Firebase Authentication and Cloud Firestore:
1. Add dependencies in `pubspec.yaml`:
   ```yaml
   dependencies:
     firebase_core: ^3.1.0
     firebase_auth: ^5.1.0
     cloud_firestore: ^5.0.1
   ```
2. Run FlutterFire CLI:
   ```bash
   flutterfire configure
   ```
3. Initialize in `main.dart`:
   ```dart
   WidgetsFlutterBinding.ensureInitialized();
   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
   ```
