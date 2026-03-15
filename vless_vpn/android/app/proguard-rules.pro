# ═══════════════════════════════════════════════════════════════════
#  ProGuard / R8 — максимальная обфускация
# ═══════════════════════════════════════════════════════════════════

# ── Агрессивная оптимизация ──────────────────────────────────────────
-optimizationpasses 5
-allowaccessmodification
-mergeinterfacesaggressively
-overloadaggressively
-repackageclasses ''          # всё переносим в безымянный пакет

# ── Обфускация строк в коде ──────────────────────────────────────────
-adaptclassstrings
-adaptresourcefilecontents **.properties,META-INF/MANIFEST.MF

# ── Flutter (обязательно сохранить) ──────────────────────────────────
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable

# ── Xray / V2Ray core ────────────────────────────────────────────────
-keep class com.v2ray.** { *; }
-keep class libv2ray.** { *; }
-dontwarn com.v2ray.**
-dontwarn libv2ray.**

# ── flutter_secure_storage ───────────────────────────────────────────
-keep class com.it_nomads.fluttersecurestorage.** { *; }

# ── flutter_v2ray ────────────────────────────────────────────────────
-keep class com.github.blueboytm.flutter_v2ray.** { *; }

# ── url_launcher ─────────────────────────────────────────────────────
-keep class io.flutter.plugins.urllauncher.** { *; }

# ── Наш пакет ────────────────────────────────────────────────────────
-keep class com.cloud.sync.pro.** { *; }

# ── Kotlin / JVM ─────────────────────────────────────────────────────
-keep class kotlin.** { *; }
-keep class kotlinx.** { *; }
-dontwarn kotlin.**

# ── Google Play Core (не нужен вне Play Store) ───────────────────────
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

# ── AndroidX ─────────────────────────────────────────────────────────
-dontwarn androidx.**
-keep class androidx.** { *; }

# ── Убираем логи в release ───────────────────────────────────────────
-assumenosideeffects class android.util.Log {
    public static boolean isLoggable(java.lang.String, int);
    public static int v(...);
    public static int d(...);
    public static int i(...);
    public static int w(...);
    public static int e(...);
}

# ── Убираем отладочные строки Flutter ────────────────────────────────
-assumenosideeffects class io.flutter.Log {
    public static void v(...);
    public static void d(...);
    public static void i(...);
    public static void w(...);
    public static void e(...);
}
