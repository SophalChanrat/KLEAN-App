# R8 is enabled for release builds (isMinifyEnabled). Flutter's own rules are
# contributed by the Gradle plugin; these cover the plugins in this app that
# rely on reflection and would otherwise be stripped or renamed.

# Firebase / Google Play Services
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# Facebook Login
-keep class com.facebook.** { *; }
-dontwarn com.facebook.**

# Keep source file and line numbers so Crashlytics stack traces stay readable,
# then hide the original file name.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Annotations used by the Firebase and Play Services SDKs at runtime.
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
