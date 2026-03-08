# Android Release Signing - Environment Variable Setup

## Step 1: Generate Your Keystore

**Windows (PowerShell):**

```powershell
# Create a secure keystore file
keytool -genkey -v `
  -keystore "$env:USERPROFILE\plant-release-key.jks" `
  -keyalg RSA `
  -keysize 2048 `
  -validity 10000 `
  -alias plant `
  -storepass your_secure_store_password `
  -keypass your_secure_key_password `
  -dname "CN=Your Name,O=Your Company,L=City,ST=State,C=Country"
```

**macOS/Linux (Bash):**

```bash
keytool -genkey -v \
  -keystore ~/plant-release-key.jks \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias plant \
  -storepass your_secure_store_password \
  -keypass your_secure_key_password \
  -dname "CN=Your Name,O=Your Company,L=City,ST=State,C=Country"
```

You'll be prompted for additional information if you don't use `-dname`. Keep your passwords safe!

---

## Step 2: Verify Keystore

```bash
# Check keystore exists and contains your alias
keytool -list -v -keystore path/to/plant-release-key.jks -storepass your_password
```

---

## Step 3: Set Environment Variables

### **Method 1: Temporary (Current Terminal Session Only)**

**Windows (PowerShell):**

```powershell
$env:KEYSTORE_PATH = "C:\Users\YourUsername\plant-release-key.jks"
$env:KEYSTORE_PASSWORD = "your_secure_store_password"
$env:KEY_ALIAS = "plant"
$env:KEY_PASSWORD = "your_secure_key_password"

# Verify variables are set:
echo $env:KEYSTORE_PATH
echo $env:KEYSTORE_PASSWORD
echo $env:KEY_ALIAS
echo $env:KEY_PASSWORD
```

**macOS/Linux (Bash):**

```bash
export KEYSTORE_PATH=~/plant-release-key.jks
export KEYSTORE_PASSWORD=your_secure_store_password
export KEY_ALIAS=plant
export KEY_PASSWORD=your_secure_key_password

# Verify variables:
echo $KEYSTORE_PATH
echo $KEYSTORE_PASSWORD
```

---

### **Method 2: Permanent (Recommended)**

**Windows (PowerShell):**

1. Search for "Environment Variables" in Windows Search
2. Click "Edit the system environment variables"
3. Click "Environment Variables..." button
4. Click "New..." under "User variables"
5. Add each variable:
   - Variable name: `KEYSTORE_PATH`
   - Variable value: `C:\Users\YourUsername\plant-release-key.jks`
6. Repeat for: `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`
7. Click OK and close dialog
8. Restart your terminal/IDE for changes to take effect

**macOS/Linux (Bash):**

Add to `~/.bash_profile` or `~/.zshrc`:

```bash
export KEYSTORE_PATH=~/plant-release-key.jks
export KEYSTORE_PASSWORD=your_secure_store_password
export KEY_ALIAS=plant
export KEY_PASSWORD=your_secure_key_password
```

Then reload:

```bash
source ~/.bash_profile  # For bash
# or
source ~/.zshrc  # For zsh
```

---

### **Method 3: Android Studio**

If using Android Studio, you can also use **Build** → **Generate Signed Bundle/APK**:

1. Select **APK** or **Android App Bundle**
2. Click **Create new...**
3. Fill in keystore details
4. Android Studio will use your keystore for the build

---

## Step 4: Build Release APK/AAB

**After setting environment variables:**

```bash
# Build Release APK
flutter build apk --release

# Build Android App Bundle (for Play Store - Recommended)
flutter build appbundle --release
```

**Output locations:**

- APK: `build/app/outputs/flutter-apk/app-release.apk`
- AAB: `build/app/outputs/bundle/release/app-release.aab`

---

## Step 5: Verify Signing

```bash
# Verify your APK is signed
jarsigner -verify -verbose build/app/outputs/flutter-apk/app-release.apk

# Get certificate details
keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk
```

---

## Alternative: Use android/local.properties

If you don't want to use environment variables, create `android/local.properties`:

```properties
# Android local.properties
sdk.dir=/path/to/android/sdk

# Keystore configuration (add these lines)
storeFile=C:\\Users\\YourUsername\\plant-release-key.jks
storePassword=your_secure_store_password
keyAlias=plant
keyPassword=your_secure_key_password
```

**Note:** Use double backslashes on Windows!

**However:** This file should **NOT** be committed to git. Add to `.gitignore`:

```text
android/local.properties
```

---

## Security Best Practices

⚠️ **IMPORTANT:**

1. **Never share your keystore file**
2. **Never commit to version control**
3. **Keep backup of your keystore in secure location**
4. **Don't share passwords via email/chat**
5. **Use strong passwords** (at least 6 characters)
6. **Keystore validity is 10,000 days** (~27 years)
   - Keep it safe; you need it for all future app updates!

---

## Troubleshooting

### "Keystore was tampered with, or password was incorrect"

```bash
# Solution: Verify keystore path and passwords are correct
keytool -list -keystore path/to/keystore.jks
```

### "Certificate not found in keystore"

```bash
# Solution: Verify the alias matches what you used during creation
keytool -list -v -keystore your-keystore.jks
```

### Environment variables not working

```bash
# Solution 1: Verify variables are set:
#   Windows: echo %KEYSTORE_PATH%
#   macOS/Linux: echo $KEYSTORE_PATH
#
# Solution 2: Restart terminal/IDE after setting permanent variables
#
# Solution 3: Use absolute paths, not relative paths
```

### Build fails with "Unknown option: --release"

```bash
# Solution: Make sure you have latest Flutter version
flutter upgrade
```

---

## Next Steps

After successfully building release APK/AAB:

1. **Test on Physical Device:**

   ```bash
   adb install -r build/app/outputs/flutter-apk/app-release.apk
   ```

2. **Upload to Play Store:**
   - Go to Google Play Console
   - Create new app or update existing
   - Upload AAB to Internal Testing track first
   - Test thoroughly before promoting to Production

3. **Sign Release for iOS:**
   - Open `ios/Runner.xcworkspace` in Xcode
   - Set signing certificate in Build Settings
   - Build and upload via App Store Connect

---

**Created:** March 5, 2026

For more details, see `extra/SETUP_GUIDE_COMPLETE.md`
