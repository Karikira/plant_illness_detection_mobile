# ✅ Complete Setup Checklist

## Automated Setup (Done ✅)

- [x] **DetectionProvider** - Image capture, detection, and storage
- [x] **HistoryProvider** - History management with filtering
- [x] **Logger & Error Handling** - Multi-level logging with custom exceptions
- [x] **AppConfig** - Environment configuration (dev/staging/prod)
- [x] **Android Network Security** - Secure domain configuration
- [x] **Android ProGuard** - App optimization rules
- [x] **Android Signing Config** - Release signing setup
- [x] **Firestore Offline Persistence** - Enabled for offline support
- [x] **Firebase Initialization** - Proper setup with error handling
- [x] **Documentation** - Comprehensive setup guides

---

## Manual Setup Required

### Android Release Signing (10 minutes)

- [ ] Generate keystore file

  ```powershell
  keytool -genkey -v -keystore "$env:USERPROFILE\plant-release-key.jks" ...
  ```

- [ ] Set environment variables:
  - [ ] `KEYSTORE_PATH`
  - [ ] `KEYSTORE_PASSWORD`
  - [ ] `KEY_ALIAS` (set to "plant")
  - [ ] `KEY_PASSWORD`
- [ ] Test release build: `flutter build apk --release`
- [ ] Verify APK is signed

### API Configuration (5 minutes)

- [ ] Update API URL in `lib/utils/app_config.dart`
  - [ ] Change `_prodApiUrl` to your actual domain
  - [ ] Verify `_kLocalhost` and `_kAndroidEmulator` for development
- [ ] Update `android/app/src/main/res/xml/network_security_config.xml`
  - [ ] Add your production domain
  - [ ] Keep development domains for testing

### Security Rules (Optional but Recommended)

- [ ] Apply Firestore Security Rules in Firebase Console
- [ ] Apply Storage Security Rules in Firebase Console
- [ ] Enable HTTPS only in production

### Application ID Update (If not com.example.plant)

- [ ] Update `android/app/build.gradle.kts`

  ```kotlin
  applicationId = "com.yourcompany.plant"
  ```

---

## Build & Test

### Development Build

```bash
# Clean and get dependencies
flutter clean
flutter pub get

# Run debug build
flutter run
```

### Release Build (Android)

```bash
# Ensure environment variables are set
set KEYSTORE_PATH=...    (on Windows)
export KEYSTORE_PATH=... (on macOS/Linux)

# Build APK
flutter build apk --release

# Build App Bundle (for Play Store)
flutter build appbundle --release
```

---

## Deployment

### Play Store (Android)

- [ ] Create Google Play Developer Account
- [ ] Build App Bundle: `flutter build appbundle --release`
- [ ] Upload to Play Console
- [ ] Add app info (description, screenshots, privacy policy)
- [ ] Submit for review (first to Internal Testing)

---

## Verification Checklist

### Before Development

- [ ] Firebase in console shows your Android app data
- [ ] Can run `flutter run` successfully
- [ ] Authentication works (test login/signup)

### Before Play Store

- [ ] App runs without errors on physical Android device
- [ ] Release APK/AAB is signed
- [ ] All API endpoints work properly
- [ ] Firestore data syncs correctly
- [ ] Images upload to Storage
- [ ] Offline mode works (enable airplane mode)

---

## Quick Reference: File Locations

| Resource | Location |
| --- | --- |
| Android Signing Config | `android/app/build.gradle.kts` |
| Network Security | `android/app/src/main/res/xml/network_security_config.xml` |
| ProGuard Rules | `android/app/proguard-rules.pro` |
| iOS Config | `lib/firebase_options.dart` |
| Environment Config | `lib/utils/app_config.dart` |
| Detection Provider | `lib/providers/detection_provider.dart` |
| History Provider | `lib/providers/history_provider.dart` |
| Logger & Errors | `lib/utils/logger.dart` |
| Main App Entry | `lib/main.dart` |
| GoogleService-Info | `ios/Runner/` (need to download) |

---

## Resources

- **Detailed Setup:** `SETUP_GUIDE_COMPLETE.md`
- **Android Signing:** `ANDROID_SIGNING_GUIDE.md`
- **Setup Summary:** `SETUP_SUMMARY.md`
- **API Documentation:** `API_DOCUMENTATION.md`
- **Flutter Setup:** `FLUTTER_SETUP_GUIDE.md`

---

## Critical Passwords & Files to Keep Safe

⚠️ **Store in secure location (password manager, encrypted file):**

- [ ] Keystore file (plant-release-key.jks)
- [ ] Keystore password
- [ ] Key password
- [ ] Firebase project credentials
- [ ] API backend credentials
- [ ] Play Store developer credentials

📌 **Never store in:**

- Plain text files in project
- Git repository
- Email or chat messages
- Screenshots

---

## Troubleshooting Quick Links

| Issue | Guide |
| --- | --- |
| Firebase not initializing | `SETUP_SUMMARY.md` → Troubleshooting |
| Keystore errors | `ANDROID_SIGNING_GUIDE.md` → Troubleshooting |
| Network connection | `SETUP_GUIDE_COMPLETE.md` → Troubleshooting |
| iOS pod issues | `SETUP_GUIDE_COMPLETE.md` → iOS Pod Issues |
| Signing errors | `SETUP_GUIDE_COMPLETE.md` → iOS Deployment |

---

## Time Estimates

| Task | Time |
| --- | --- |
| Android keystore generation | 5-10 minutes |
| API configuration | 5 minutes |
| Security rules setup | 10 minutes |
| Testing & verification | 20-30 minutes |
| **Total** | **40-55 minutes** |

---

## Next Steps After Setup

1. ✅ Complete all checks above
2. 📱 Test on physical devices
3. 🔍 Review Firestore data
4. 🚀 Deploy to test tracks (Internal Testing)
5. 📊 Monitor analytics (if enabled)
6. 🎉 Full deployment to production

---

**Last Updated:** March 5, 2026

**Status:** ✅ 8/8 automated tasks complete | ⏳ Waiting on Android keystore & API configuration
