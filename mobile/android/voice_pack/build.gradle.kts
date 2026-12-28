// The recorded voices as a Google Play asset pack delivered at install time: Play installs them together with the app,
// one download, nothing to fetch later, and the app reads them like its own assets (VoicePack.kt). They stand apart from
// the base module only because Play limits its size. Only Play bundles use this module (XC_PLAY=1, see
// settings.gradle.kts and app/build.gradle.kts); the APK shared outside Play takes the same folder into its own assets.
// The files come from mobile/tool/fetch_voice_pack.sh (gitignored).
plugins {
    id("com.android.asset-pack")
}

assetPack {
    packName.set("voice_pack")
    dynamicDelivery {
        deliveryType.set("install-time")
    }
}
