# Flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Dart/Flutter obfuscation için gerekli
-keep class com.google.** { *; }
-dontwarn com.google.**

# shared_preferences
-keep class androidx.datastore.** { *; }

# flutter_local_notifications
-keep class com.dexterous.** { *; }

# timezone
-keep class com.ibm.icu.** { *; }
-dontwarn com.ibm.icu.**

# Genel kurallar
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-dontwarn kotlin.**
-dontwarn kotlinx.**
