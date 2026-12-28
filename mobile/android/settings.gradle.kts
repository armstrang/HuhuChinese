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

// Play bundles only (XC_PLAY=1): the offline speech model rides in an on-demand asset pack of its own (asr_pack/), the
// recorded voices in one that Play installs together with the app (voice_pack/). Every other build leaves the modules
// out, and the APK keeps both inside (app/build.gradle.kts). The pictures (art_pack/) are a plain folder, part of the
// app everywhere.
if (providers.environmentVariable("XC_PLAY").orNull == "1") {
    include(":asr_pack")
    include(":voice_pack")
}
