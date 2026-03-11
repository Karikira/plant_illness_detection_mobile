# Flutter App Setup Guide - Connecting to Plant Disease Detector API

## Overview
Your Flutter app will communicate with this Python/FastAPI backend. The backend handles:
- User authentication (register/login)
- Disease prediction via AI
- Prediction history storage

Firebase will be used for:
- Real-time notifications
- Cloud authentication (optional, if you want)
- Cloud storage (optional, for image backups)

---

## Step-by-Step Setup

### Step 1: Add HTTP Package to Flutter
Edit your `pubspec.yaml` file and add http package:

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0
  image_picker: ^1.0.0  # For picking images from gallery/camera
  provider: ^6.0.0      # For state management (optional)
  firebase_core: ^2.24.0
  firebase_auth: ^4.13.0
  cloud_firestore: ^4.26.0
```

Run: `flutter pub get`

---

### Step 2: Create API Service File
Create a new file: `lib/services/api_service.dart`

This file will handle all API calls. Copy the content from the provided `api_service.dart` file in your Flutter project.

---

### Step 3: Update Your API Base URL
In `api_service.dart`, find this line and update it with your actual server address:

```dart
final String baseUrl = 'http://localhost:8000';  // Change this for production
```

If deploying:
- Development: `http://192.168.x.x:8000` (your computer's IP)
- Production: `https://yourdomain.com`

---

### Step 4: Firebase Setup (Optional but Recommended)

#### Initialize Firebase in your main.dart:
```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp());
}
```

Run: `flutterfire configure` (requires Firebase CLI)

---

## How to Use the API Service

### Import the Service
```dart
import 'package:your_app/services/api_service.dart';

final apiService = ApiService();
```

### 1. Register User
```dart
try {
  var response = await apiService.registerUser(
    name: 'John Doe',
    email: 'john@example.com',
    password: 'securePassword123',
  );
  print('Registration successful: ${response['message']}');
} catch (e) {
  print('Error: $e');
}
```

### 2. Login User
```dart
try {
  var response = await apiService.loginUser(
    email: 'john@example.com',
    password: 'securePassword123',
  );
  print('Login successful: ${response['message']}');
  // Save token or user info to SharedPreferences
} catch (e) {
  print('Error: $e');
}
```

### 3. Predict Disease (Main Feature)
```dart
import 'dart:io';
import 'package:image_picker/image_picker.dart';

final picker = ImagePicker();
final pickedFile = await picker.pickImage(source: ImageSource.camera);

if (pickedFile != null) {
  File imageFile = File(pickedFile.path);
  
  try {
    var result = await apiService.predictDisease(imageFile);
    print('Disease: ${result['disease_name']}');
    print('Confidence: ${result['confidence']}%');
  } catch (e) {
    print('Error: $e');
  }
}
```

### 4. Get Prediction History
```dart
try {
  // supply the current user ID to the method
  var historyList = await apiService.getPredictionHistory(userId);
  for (var prediction in historyList) {
    print('Disease: ${prediction['disease_name']}');
    print('Date: ${prediction['date']}');
  }
} catch (e) {
  print('Error: $e');
}
```

---

## Firebase Integration Examples

### Save Prediction to Firestore
```dart
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> savePredictionToFirebase(
  String diseaseName,
  double confidence,
  String imageUrl,
) async {
  final user = FirebaseAuth.instance.currentUser;
  
  if (user != null) {
    await FirebaseFirestore.instance
        .collection('predictions')
        .add({
          'userId': user.uid,
          'diseaseName': diseaseName,
          'confidence': confidence,
          'imageUrl': imageUrl,
          'timestamp': FieldValue.serverTimestamp(),
        });
  }
}
```

### Real-Time Notifications
```dart
import 'package:firebase_messaging/firebase_messaging.dart';

void setupFirebaseMessaging() {
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('Message: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
    // Show notification to user
  });
}
```

---

## Testing the Connection

### 1. Start Your Backend
```bash
cd c:\Users\tanka\CCe\CCE106 Final Project\CCE106 Final Project\plant_disease_detector
pip install -r requirements.txt
python -m uvicorn app:app --reload
```

### 2. Run Flutter App
```bash
flutter run
```

### 3. Test by Making a Request
Add this to your Flutter app's initState() or a test button:

```dart
void testConnection() async {
  final apiService = ApiService();
  try {
    // Test with dummy data
    var response = await apiService.registerUser(
      name: 'Test User',
      email: 'test@example.com',
      password: 'test123',
    );
    print('Connected successfully: $response');
  } catch (e) {
    print('Connection failed: $e');
  }
}
```

---

## Network Security (Android & iOS)

### Android
Edit `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET" />
```

### iOS
Edit `ios/Runner/Info.plist`:
```xml
<key>NSLocalNetworkUsageDescription</key>
<string>App needs access to local network for API communication</string>
<key>NSBonjourServices</key>
<array>
  <string>_http._tcp</string>
</array>
```

---

## Common Issues & Solutions

### Issue 1: Connection Refused (localhost:8000)
**Problem:** Flutter can't reach backend on localhost  
**Solution:** 
- Use your computer's actual IP: `http://192.168.x.x:8000`
- Check if backend is running: `python -m uvicorn app:app --reload`
- Firewall blocking? Check Windows Firewall settings

### Issue 2: CORS Errors
**Problem:** "No 'Access-Control-Allow-Origin' header"  
**Solution:**
Backend already has CORS enabled, but if issues persist, the backend settings in `app.py` are:
```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allow all origins in development
    allow_methods=["*"],
    allow_headers=["*"],
)
```

### Issue 3: Image Upload Fails
**Problem:** File too large or format not supported  
**Solution:**
- Compress image before sending
- Supported formats: JPEG, PNG, WebP
- Max size: 10MB (adjust in backend if needed)

### Issue 4: Firebase Authentication Conflict
**Problem:** Using both API authentication and Firebase Auth  
**Solution:**
Choose one:
- **Option A:** Use API authentication (recommended for this project)
- **Option B:** Replace API auth with Firebase Auth integration

---

## Project Structure (Recommended)

```
lib/
├── screens/
│   ├── login_screen.dart
│   ├── register_screen.dart
│   └── predict_screen.dart
├── services/
│   ├── api_service.dart      # Copy from provided file
│   └── firebase_service.dart  # Optional
├── models/
│   ├── user_model.dart
│   └── prediction_model.dart
└── main.dart
```

---

## Environment Variables in Flutter

To avoid hardcoding URLs, use:

```dart
const String API_BASE_URL = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8000');
```

Build with: `flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8000`

---

## Next Steps

1. ✅ Copy `api_service.dart` to your Flutter project
2. ✅ Update the base URL for your server
3. ✅ Add http package to pubspec.yaml
4. ✅ Run the backend server
5. ✅ Test with the provided examples
6. ✅ Integrate Firebase (optional)
7. ✅ Build and deploy

---

## Support Resources

- **API Issues:** Check `API_DOCUMENTATION.md`
- **Backend Logs:** Check terminal running `uvicorn`
- **Flutter Docs:** https://flutter.dev/docs
- **Firebase Docs:** https://firebase.google.com/docs/flutter
- **HTTP Package:** https://pub.dev/packages/http

