# Flutter-specific ProGuard rules
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# Firebase
-keepclassmembers,allowobfuscation class * {
  @com.google.firebase.database.Exclude <fields>;
}
-keepclassmembers,allowobfuscation class * implements com.google.firebase.database.Serializable {
  static final java.io.ObjectStreamField[] serialPersistentFields;
  private static final java.io.ObjectStreamField[] serialPersistentFields;
  !static !transient <fields>;
  !private !transient <fields>;
  !transient <fields> final;
  static <fields>;
  private static <fields>;
  static <methods>;
  private static <methods>;
}

# Firestore
-keep class com.google.firebase.firestore.** {*;}
-dontwarn com.google.firebase.firestore.**

-keep class com.google.api.client.** {*;}
-dontwarn com.google.api.client.**

# Google Play Services
-keep class com.google.android.gms.** {*;}
-dontwarn com.google.android.gms.**

# Dio (HTTP client)
-keep class io.flutter.plugins.** {*;}
-dontwarn io.flutter.plugins.**

# Image picker and camera
-keep class io.flutter.plugins.camera.** {*;}
-keep class io.flutter.plugins.imagepicker.** {*;}
-dontwarn io.flutter.plugins.camera.**
-dontwarn io.flutter.plugins.imagepicker.**

# General configuration
-verbose
-renamesourcefileattribute SourceFile
-keepattributes SourceFile,LineNumberTable
-keep public class * {
    public protected *;
}

# Keep view constructors for inflation
-keepclasseswithmembers class * {
    public <init>(android.content.Context, android.util.AttributeSet);
}
