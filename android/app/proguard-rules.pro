# Flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }

# Supabase / PostgREST / Gotrue / Storage
-keep class io.supabase.** { *; }
-keep class io.github.jan.supabase.** { *; }
-keep class kotlinx.serialization.** { *; }
-keepattributes *Annotation*, InnerClasses
-dontnote kotlinx.serialization.AnnotationsKt

# Riverpod
-keep class dev.fluttercommunity.plus.** { *; }

# Share Plus / Path Provider / Image Picker
-keep class dev.fluttercommunity.plus.shareplus.** { *; }
-keep class io.flutter.plugins.pathprovider.** { *; }
-keep class io.flutter.plugins.imagepicker.** { *; }

# Local Notifications
-keep class com.dexterous.** { *; }

# General
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn sun.misc.**
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# Play Core (untuk Flutter split install)
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**