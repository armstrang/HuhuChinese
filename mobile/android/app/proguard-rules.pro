# Only what is reached by name and what no library keeps for itself. Flutter (@Keep on what libflutter.so calls, plus
# flutter_proguard_rules.pro), Play Billing, Play services and the manifest's components (aapt writes their rules) bring
# their own; never add `-keep class some.library.** { *; }` again: it stops R8 from shrinking and optimising (Play
# Console, 25 Dec 2026).

# Flutter's Android embedding references optional Play Core deferred-components classes
# (PlayStoreDeferredComponentManager / FlutterPlayStoreSplitApplication).
# XueCi does not use deferred components; suppress R8 missing-class errors without adding Play Core.
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**

# Keep @JavascriptInterface bridge class & method used by legacy v1.x WebView migration
# (assets/legacy.html -> XcLegacy.done). -keepclasseswithmembers keeps the anonymous object class
# itself under R8 fullMode; Signature/InnerClasses/EnclosingMethod prevent fullMode reflection stripping.
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
-keepclasseswithmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# Optional parts of Play services that the app does not carry
-dontwarn com.google.android.gms.**

# Keep sherpa-onnx JNI classes, constructors, fields, and native methods accessed by name from libsherpa-onnx-jni.so
-keep class com.k2fsa.sherpa.onnx.** { *; }
-keepclasseswithmembernames,includedescriptorclasses class * {
    native <methods>;
}

# v2.0.6 force-close fix: Play asset delivery brings in WorkManager, which starts with the app (androidx.startup) and
# makes its Room database by reflection (WorkDatabase_Impl). R8 full mode drops a constructor nothing calls directly,
# and Room 2.5's own keep rule names no constructor, so the app closed on every start. Keep the constructors that
# Room and WorkManager create by name.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class * extends androidx.work.InputMerger { <init>(); }
