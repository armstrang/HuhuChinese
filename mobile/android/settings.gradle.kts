pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.1.1" apply false
    id("org.jetbrains.kotlin.android") version "2.4.0" apply false
}

include(":app")

// Play bundles only (XC_PLAY=1): the offline speech model rides in an on-demand asset pack of its own (asr_pack/). Every
// other build leaves the module out, and the APK keeps the model inside (app/build.gradle.kts). The pictures
// (art_pack/, a plain folder) are part of the app everywhere.
if (providers.environmentVariable("XC_PLAY").orNull == "1") {
    include(":asr_pack")
}

// v2.1: the recorded voices (chapter dialogues and Latihan bicara lines) ride in their own on-demand pack (voice_pack/),
// only when CI fetched the clips (release assets voice-pack-v8.zip + shadow-pack-v2.zip, mobile/tool/fetch_voice_pack.sh);
// without them the app speaks those lines with the phone's TTS.
if (providers.environmentVariable("XC_PLAY").orNull == "1" && file("voice_pack/src/main/assets/voice/index.json").exists()) {
    include(":voice_pack")
}
