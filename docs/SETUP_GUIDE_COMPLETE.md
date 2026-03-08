# Plant Illness Detector - Complete Setup Guide

> **Note:** This guide includes iOS and multi-platform setup instructions for reference. For this mockup Android-only project, skip the iOS sections.

---

## ✅ Completed Setup

The following components have been automatically configured:

### 1. **Providers**

- ✅ `DetectionProvider` - Manages plant disease detection workflow
- ✅ `HistoryProvider` - Manages detection history with filtering and statistics
- ✅ `AuthProvider` - Already configured for Firebase Auth + Google Sign-In + Apple Sign-In

### 2. **Error Handling & Logging**

- ✅ `Logger` utility - Debug, info, warning, error, and critical level logging
- ✅ `ErrorHandler` utility - User-friendly error messages
- ✅ Custom exceptions - `ApiException`, `FirebaseException`, `ValidationException`
- ✅ `Result<T>` wrapper - Type-safe result handling for async operations

### 3. **Environment Configuration**

- ✅ `AppConfig` - Development, Staging, Production environment support
- ✅ Platform-aware API URL selection (Android Emulator vs iOS/Web)
- ✅ Feature flags for analytics, crash reporting, offline mode, and debug logs

### 4. **Android Configuration**

- ✅ Network Security Configuration (network_security_config.xml)
- ✅ ProGuard rules (proguard-rules.pro)
- ✅ Release signing configuration with environment variables
- ✅ Multiplatform support and version management

### 5. **Firebase Firestore**

- ✅ Offline persistence enabled
- ✅ Cache size set to unlimited
- ✅ Real-time streaming support with `streamUserDetections()`

---

## ⚠️ Manual Setup Required

### 1. **iOS Firebase Configuration**

#### Step 1: Generate GoogleService-Info.plist

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **"plant-42a4a"**
3. Go to **Project Settings** → **Your Apps** → **iOS app**
4. Download **GoogleService-Info.plist**
5. Move it to: `ios/Runner/`

**Verify:** The file should contain your iOS bundle ID and credentials.

#### Step 2: Update firebase_options.dart for iOS

The file `lib/firebase_options.dart` has placeholder iOS values. Update it:

```dart
// In lib/firebase_options.dart, replace the iOS section:
static const FirebaseOptions ios = FirebaseOptions(
  apiKey: 'YOUR_iOS_API_KEY',           // From GoogleService-Info.plist
  appId: 'YOUR_iOS_APP_ID',              // From GoogleService-Info.plist
  messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',  // From plist
  projectId: 'plant-42a4a',              // Should match Android
  storageBucket: 'plant-42a4a.firebasestorage.app',
  iosClientId: 'YOUR_IOS_CLIENT_ID',    // From plist
  iosBundleId: 'com.example.plant',      // Your iOS bundle ID
);
```

**Where to find these values:**

- Open `GoogleService-Info.plist` in Xcode or a text editor
- Find: `CLIENT_ID`, `STORAGE_BUCKET`, `BUNDLE_ID`, etc.

#### Step 3: Update iOS Bundle Identifier

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select **Runner** target
3. Go to **Build Settings** → Search for **Bundle Identifier**
4. Change from `com.example.plant` to your actual bundle ID (must match Firebase config)
5. Set **Team ID** for automatic signing
6. Go to **Signing & Capabilities**
7. Add capability: **Push Notifications** (if Cloud Messaging is needed)

**Example valid bundle IDs:**

- `com.yourcompany.plant`
- `com.detectionapp.plant`
- Must be unique on Apple App Store (if planning public release)

#### Step 4: Install iOS Pods

```bash
cd ios
pod repo update
pod install
cd ..
```

#### Step 5: Update iOS Info.plist (if needed)

Check `ios/Runner/Info.plist` for required keys:

```xml
<!-- Camera permissions -->
<key>NSCameraUsageDescription</key>
<string>We need camera access to detect plant diseases</string>

<!-- Photo library permissions -->
<key>NSPhotoLibraryUsageDescription</key>
<string>We need access to your photos to analyze plant images</string>

<!-- Photo library add only -->
<key>NSPhotoLibraryAddOnlyUsageDescription</key>
<string>We need to save detection results</string>
```

---

### 2. **Android Release Signing**

#### Step 1: Generate Keystore (if you don't have one)

```bash
# Windows PowerShell
keytool -genkey -v `
  -keystore "$env:USERPROFILE\plant-release-key.jks" `
  -keyalg RSA `
  -keysize 2048 `
  -validity 10000 `
  -alias plant `
  -storepass your_store_password `
  -keypass your_key_password

# macOS/Linux:
keytool -genkey -v \
  -keystore ~/plant-release-key.jks \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias plant \
  -storepass your_store_password \
  -keypass your_key_password
```

**Save these values securely:**

- Keystore Path: `C:\Users\YourName\plant-release-key.jks`
- Store Password: `your_store_password`
- Key Alias: `plant`
- Key Password: `your_key_password`

#### Step 2: Set Environment Variables (Development Machine)

**Windows (PowerShell):**

```powershell
$env:KEYSTORE_PATH = "C:\Users\$env:USERNAME\plant-release-key.jks"
$env:KEYSTORE_PASSWORD = "your_store_password"
$env:KEY_ALIAS = "plant"
$env:KEY_PASSWORD = "your_key_password"
```

**macOS/Linux (bash):**

```bash
export KEYSTORE_PATH=~/plant-release-key.jks
export KEYSTORE_PASSWORD=your_store_password
export KEY_ALIAS=plant
export KEY_PASSWORD=your_key_password
```

**Or create `android/local.properties`:**

```properties
storeFile=C:/Users/YourName/plant-release-key.jks
storePassword=your_store_password
keyAlias=plant
keyPassword=your_key_password
```

#### Step 3: Build Release APK/AAB

```bash
# Build Release APK
flutter build apk --release

# Build Android App Bundle (for Play Store)
flutter build appbundle --release
```

**Output locations:**

- APK: `build/app/outputs/flutter-apk/app-release.apk`
- AAB: `build/app/outputs/bundle/release/app-release.aab`

---

### 3. **Update Application ID (Important if not using com.example.plant)**

If you plan to publish on stores, change the Application ID:

**In `android/app/build.gradle.kts`:**

```kotlin
defaultConfig {
    applicationId = "com.yourcompany.plant"  // Change this
    // ... rest of config
}
```

**In iOS:**

1. Xcode → Runner target → Build Settings → Product Bundle Identifier
2. Change to match Android ID (without underscore differences, iOS uses dots)

---

### 4. **API Configuration**

#### For Development (Localhost)

Android emulator already configured to use `10.0.2.2:8000`.
For iOS simulator or physical device: Update in `lib/utils/app_config.dart` if needed.

#### For Production

1. Update API URLs in `lib/utils/app_config.dart`:

```dart
class AppConfig {
  static const String _prodApiUrl = 'https://your-actual-domain.com';
  // ...
}
```

1. Update network security config in `android/app/src/main/res/xml/network_security_config.xml`:

```xml
<domain includeSubdomains="true">your-actual-domain.com</domain>
<domain includeSubdomains="true">api.your-actual-domain.com</domain>
```

1. Enable HTTPS certificate pinning (optional but recommended):

```xml
<domain-config>
    <domain includeSubdomains="true">api.your-domain.com</domain>
    <pin-set expiration="2026-12-31">
        <pin digest="SHA-256">YOUR_CERT_SHA256_HERE</pin>
    </pin-set>
</domain-config>
```

---

### 5. **Enable FCM (Cloud Messaging) - Optional**

If you want push notifications:

#### Android

1. Firebase Console → Project Settings → Cloud Messaging
2. Copy **Server API Key**
3. Add to your notification service

#### iOS

1. Firebase Console → Project Settings → Cloud Messaging
2. Upload your APNs Certificate from Apple Developer Account
3. Add capability in Xcode: Signing & Capabilities → + Capability → Push Notifications

---

### 6. **Firestore Security Rules**

Go to **Firebase Console** → **Firestore Database** → **Rules** tab.

**Replace with:**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can access their own data
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    
    // Users can access their own detections
    match /detections/{detectionId} {
      allow read, create: if request.auth.uid == resource.data.userId;
      allow update, delete: if request.auth.uid == resource.data.userId;
    }
    
    // Disallow direct access to activity logs (admin only)
    match /activityLogs/{logId} {
      allow read, write: if false;
    }
  }
}
```

**Publish rules:**

Click **Publish** button.

---

### 7. **Storage Security Rules**

Go to **Firebase Console** → **Storage** → **Rules** tab.

**Replace with:**

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Users can upload/read their own detection images
    match /detections/{userId}/{allPaths=**} {
      allow read, write: if request.auth.uid == userId;
    }
    
    // Public read for shared content (optional)
    // match /public/{allPaths=**} {
    //   allow read;
    //   allow write: if request.auth != null;
    // }
  }
}
```

---

## 🔧 Environment Setup Checklist

- [ ] iOS GoogleService-Info.plist downloaded and placed in `ios/Runner/`
- [ ] iOS bundle identifier updated in firebase_options.dart
- [ ] iOS bundle identifier updated in Xcode project
- [ ] iOS pods installed (`pod install`)
- [ ] Android keystore generated
- [ ] Environment variables set for keystore
- [ ] Application ID changed (if not using com.example.plant)
- [ ] API URLs configured for your backend
- [ ] Network security rules configured for your domain
- [ ] Firestore security rules applied
- [ ] Storage security rules applied
- [ ] FCM configured (if using push notifications)
- [ ] iOS push capabilities enabled (if using FCM)

---

## 📱 Testing

### Test Firebase Auth

```bash
flutter run --debug
# Navigate to Login/Signup screen
# Try signing up and logging in
# Check Firebase Console → Authentication for new users
```

### Test Firestore

```bash
# After logging in, make a detection
# Check Firebase Console → Firestore Database → Collections → detections
# Verify data is being saved correctly
```

### Test Storage

```bash
# After making a detection (with image)
# Check Firebase Console → Storage → detections/{userId}/
# Verify images are being uploaded
```

### Test Release Build

```bash
# Build and test release APK
flutter build apk --release

# Install on a physical device
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

---

## 🚀 Deployment Steps

### Play Store (Android)

1. **Create Developer Account:** [https://play.google.com/console](https://play.google.com/console)
2. **Prepare App Information:**
   - App name, description, screenshots
   - Privacy policy URL
   - Support email
3. **Build AAB (Recommended over APK):**

   ```bash
   flutter build appbundle --release
   ```

4. **Upload to Play Console:**
   - Internal testing → Beta → Production
   - Follow review guidelines

### App Store (iOS)

1. **Create Developer Account:** [https://developer.apple.com/](https://developer.apple.com/)
2. **Create App ID:** Apple Developer → Identifiers
3. **Create Certificate:** Signing certificate (.cer)
4. **Create Provision Profile:** Linked to App ID
5. **In Xcode:**
   - Select Runner target
   - Set signing certificate and profile
6. **Build & Archive:**

   ```bash
   flutter build ios --release
   ```

7. **Upload via App Store Connect:**
   - Xcode → Window → Organizer
   - TestFlight or Direct App Store submission

---

## 🐛 Troubleshooting

### Firebase Authentication Issues

**Problem:** "FirebaseException: [core/no-app] No Firebase App for..."

**Solution:**

- Verify GoogleService-Info.plist is in correct location
- Check bundle identifier matches Firebase config
- Run `flutter clean && flutter pub get`

### Network/API Connection Issues

**Problem:** "Connection refused" on Android emulator

**Solution:**

- Using `10.0.2.2` instead of `localhost` (already configured)
- Check backend server is running: `python main.py` or deployment URL

**Problem:** SSL certificate errors on production

**Solution:**

- Verify HTTPS certificate is valid
- Check domain in network_security_config.xml matches actual domain
- Consider disabling certificate verification only for development

### iOS Pod Issues

**Problem:** Pod installation fails

**Solution:**

```bash
cd ios
rm Podfile.lock
pod repo update
pod install
cd ..
```

### Keystore Issues

**Problem:**  "Keystore was tampered with" or "password incorrect"

**Solution:**

- Verify keystore path: `keytool -list -v -keystore path/to/keystore.jks`
- Regenerate keystore if lost/corrupted
- Ensure environment variables are set correctly

---

## 📚 Additional Resources

- [Flutter Firebase Setup](https://firebase.flutter.dev/)
- [Android App Signing](https://developer.android.com/studio/publish/app-signing)
- [iOS Deployment](https://flutter.dev/docs/deployment/ios)
- [Play Store Deployment](https://flutter.dev/docs/deployment/android)
- [App Store Deployment](https://flutter.dev/docs/deployment/ios)

---

## ✨ What's Next

After completing the setup:

1. **Complete Screen Implementations** - Wire screens with new providers
2. **Implement Navigation Flows** - Add proper navigation between screens
3. **Add Push Notifications** - Integrate FCM for notifications
4. **Add Analytics** - Track user interactions (optional)
5. **Performance Optimization** - Profile and optimize app performance
6. **Localization** - Add multi-language support
7. **Testing** - Write unit and widget tests

---

**Last Updated:** March 5, 2026

For questions or issues, refer to the Firebase documentation or Flutter community forums.
