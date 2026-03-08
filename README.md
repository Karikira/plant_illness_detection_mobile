# Plant Illness Detector - Flutter App

AI-powered mobile application for detecting plant illnesses with real-time camera capture and gallery upload functionality.

## 🌟 Features

- ✅ **Firebase Authentication**
  - Email/Password sign-in
  - Google Sign-In
  - Apple Sign-In (iOS)
  
- ✅ **Plant Detection**
  - Real-time camera capture with preview
  - Gallery image picker
  - AI-powered illness detection via FastAPI
  
- ✅ **Results & History**
  - Disease name identification
  - Treatment recommendations
  - Prevention tips
  - Detection history with Firebase sync
  
- ✅ **Modern UI**
  - Cards with gradients
  - Smooth animations
  - Responsive design

## 📋 Prerequisites

Before you begin, ensure you have:

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / Xcode (for emulators)
- Firebase account
- Node.js (for Firebase CLI)

## 🚀 Setup Instructions

### 1. Clone & Install Dependencies

```bash
cd plant_illness_detector
flutter pub get
```

### 2. Firebase Setup

#### a. Install Firebase CLI & FlutterFire CLI

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Login to Firebase
firebase login
```

#### b. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Enable the following services:
   - Authentication (Email/Password, Google, Apple)
   - Cloud Firestore
   - Firebase Storage

#### c. Configure Firebase for Flutter

```bash
# Run this command in your project directory
flutterfire configure

# Select your Firebase project
# Select platforms: Android, iOS
# This will generate lib/firebase_options.dart automatically
```

### 3. Firebase Authentication Setup

#### Email/Password Authentication
1. Go to Firebase Console → Authentication → Sign-in method
2. Enable "Email/Password"

#### Google Sign-In Setup
1. Enable "Google" in Firebase Console → Authentication
2. For **Android**:
   - The SHA-1 key will be automatically configured by FlutterFire
   - Or manually add it in Firebase Project Settings → Your apps → Android app
   
3. For **iOS**:
   - FlutterFire handles most configuration
   - Add `CFBundleURLTypes` to `ios/Runner/Info.plist` (auto-added by FlutterFire)

#### Apple Sign-In Setup (iOS only)
1. Enable "Apple" in Firebase Console → Authentication
2. In Xcode:
   - Open `ios/Runner.xcworkspace`
   - Select Runner → Signing & Capabilities
   - Add "Sign in with Apple" capability

### 4. Android Configuration

#### android/app/build.gradle

```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        applicationId "com.yourcompany.plant_illness_detector"
        minSdkVersion 21  // Minimum for Firebase
        targetSdkVersion 34
        multiDexEnabled true
    }
}

dependencies {
    implementation 'com.android.support:multidex:1.0.3'
}
```

#### android/app/src/main/AndroidManifest.xml

Add permissions:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
```

### 5. iOS Configuration

#### ios/Runner/Info.plist

Add camera and photo library permissions:

```xml
<key>NSCameraUsageDescription</key>
<string>We need camera access to capture plant images</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>We need photo library access to select plant images</string>
```

Minimum iOS version in `ios/Podfile`:

```ruby
platform :ios, '12.0'
```

### 6. API Integration

Open `lib/services/api_service.dart` and configure your FastAPI endpoint:

```dart
static const String BASE_URL = 'https://your-api-endpoint.com';
static const String DETECT_ENDPOINT = '/detect';
static const String IMAGE_FIELD_NAME = 'image'; // or 'file', depending on your API
```

Then uncomment the actual API call code and remove the mock response.

### 7. Firestore Security Rules

Set up Firestore rules in Firebase Console → Firestore Database → Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Detections collection
    match /detections/{detectionId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
      allow update, delete: if request.auth != null && resource.data.userId == request.auth.uid;
    }
    
    // Activity logs (admin only)
    match /activityLogs/{logId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

### 8. Firebase Storage Rules

Set up Storage rules in Firebase Console → Storage → Rules:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /detections/{userId}/{imageId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
      allow delete: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## 🏃 Running the App

### Android

```bash
flutter run
```

### iOS

```bash
cd ios
pod install
cd ..
flutter run
```

## 📱 Building for Release

### Android APK

```bash
flutter build apk --release
```

### Android App Bundle (for Play Store)

```bash
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

Then open Xcode and archive the app.

## 🗂️ Project Structure

```
lib/
├── models/              # Data models
│   ├── user_model.dart
│   └── detection_model.dart
├── providers/           # State management
│   └── auth_provider.dart
├── screens/            # UI screens
│   ├── splash_screen.dart
│   ├── auth/           # Authentication screens
│   ├── home/           # Home screen
│   ├── detection/      # Camera & detection screens
│   ├── history/        # History screen
│   └── profile/        # Profile screen
├── services/           # Business logic
│   ├── firestore_service.dart
│   ├── storage_service.dart
│   └── api_service.dart
├── utils/              # Utilities
│   └── app_theme.dart
├── firebase_options.dart
└── main.dart
```

## 🔧 Configuration Checklist

- [ ] Firebase project created
- [ ] FlutterFire configured (`flutterfire configure`)
- [ ] Firebase Authentication enabled (Email, Google, Apple)
- [ ] Cloud Firestore enabled
- [ ] Firebase Storage enabled
- [ ] Firestore security rules set
- [ ] Storage security rules set
- [ ] API endpoint configured in `api_service.dart`
- [ ] Android permissions added
- [ ] iOS permissions added
- [ ] Google Sign-In SHA-1 configured (Android)
- [ ] Apple Sign-In capability added (iOS)

## 🐛 Troubleshooting

### Firebase Issues

**Problem:** "No Firebase App has been created"
- **Solution:** Make sure you ran `flutterfire configure` and the `firebase_options.dart` file was generated

**Problem:** Google Sign-In not working on Android
- **Solution:** Add your SHA-1 certificate fingerprint to Firebase Console

### Camera Issues

**Problem:** Camera not working on Android
- **Solution:** Ensure `minSdkVersion` is at least 21 and camera permissions are added

**Problem:** Camera not working on iOS
- **Solution:** Check that camera usage description is in `Info.plist`

### Build Issues

**Problem:** "Kotlin version" errors on Android
- **Solution:** Update `android/build.gradle`:
  ```gradle
  ext.kotlin_version = '1.9.0'
  ```

## 📞 Support

For issues or questions:
1. Check the troubleshooting section above
2. Review Firebase and Flutter documentation
3. Check your API endpoint is properly configured

## 📄 License

This project is created for educational purposes.

---

**Note:** Remember to replace all placeholder values (like API endpoints, Firebase config) with your actual values before deploying to production!
