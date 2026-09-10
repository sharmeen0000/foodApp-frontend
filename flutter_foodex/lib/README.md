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
    │   ├── order.dart           # Order entity & live OrderStatus enum
    │   └── user_account.dart    # User credentials, salted hash, and saved addresses
    ├── services/                # Cryptography & Backend Services
    │   └── secure_auth_service.dart # Salted SHA-256 hashing, OTP generation & user store
    ├── providers/               # State management (ChangeNotifier / Provider)
    │   ├── auth_provider.dart   # Sign-up, login, password reset & session state
    │   └── foodex_provider.dart # Cart state, multi-criteria filtering, search & orders
    ├── theme/                   # Centralized design system
    │   └── app_theme.dart       # Zomato Red (#E23744), typography, rating badges
    └── views/                   # Presentation layer
        ├── screens/
        │   ├── auth/
        │   │   ├── login_screen.dart            # Email/password login with guest bypass
        │   │   ├── signup_screen.dart           # User registration with validation
        │   │   └── forgot_password_screen.dart  # 2-step OTP password reset wizard
        │   ├── home_screen.dart                 # Discovery, live search, quick filter chips
        │   ├── restaurant_detail_screen.dart    # Parallax banner, menu search, cart conflict guard
        │   ├── cart_screen.dart                 # Bill breakdown, address changer & tip picker
        │   ├── order_tracking_screen.dart       # Live tracking stepper & OTP verification
        │   └── profile_screen.dart              # User info, security status & past orders
        └── widgets/
            ├── filter_sort_modal.dart           # Comprehensive 2-column filter & sort modal
            ├── veg_indicator.dart               # Standard Veg/Non-Veg symbol (FSSAI style)
            ├── restaurant_card.dart             # Image banner, rating badge, ETA pill
            └── menu_item_card.dart              # Add/Increment/Decrement stepper card
```

---

## ✨ Features Implemented

### 1. 🍽️ Restaurant & Menu Browsing
- **Restaurant Discovery**: Browse curated restaurants with high-resolution imagery, cuisine tags, delivery duration, cost for two, and rating tags.
- **Detailed Menus**: Categorized dishes (Biryani, Starters, Main Course, Breads, Desserts, Beverages) with descriptions, pricing, and bestseller indicators.
- **In-Restaurant Search**: Real-time search bar inside individual restaurant menus.
- **Dietary Filter**: Instant toggle for 100% Pure Veg dishes.
- **Cart Management**: Add items to cart with live stepper controls (+/-), bottom floating cart summary with item count and subtotal, and single-restaurant cart conflict protection with discard confirmation.

### 2. 🔐 User Authentication System & Secure Storage
- **Sign-Up**: Name, email, mobile phone number, and password with validation.
- **Login**: Email/password authentication with remember me and error handling.
- **Password Reset**: Two-step verification flow with OTP generation and secure new password creation.
- **Secure Storage**: Passwords are never stored in plaintext; user credentials are encrypted with random cryptographic salts and SHA-256 hashing.
- **Guest Access**: Seamless "Skip as Guest" mode with persistent cart and instant sign-in prompts.

### 3. 🔍 Robust Search & Filtering System
- **Omni-Search**: Search by restaurant name, cuisine keywords, address, or specific dish items.
- **Sorting Options**:
  - Popularity (Default)
  - Rating: High to Low
  - Delivery Time: Fastest First
  - Cost: Low to High
  - Cost: High to Low
- **Filter Sheet (Zomato 2-Column Style)**:
  - Rating: 3.5+, 4.0+, 4.5+
  - Price Tier: Budget (< ₹250), Moderate (₹250 - ₹500), Premium (> ₹500)
  - Delivery Time: Under 25 mins, Under 35 mins
  - Pure Veg and Offers toggles
  - Dynamic result counter on the Apply button and Clear All reset action.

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
