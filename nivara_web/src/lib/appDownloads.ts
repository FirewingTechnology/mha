export const APP_DOWNLOAD_CONFIG = {
  androidApkUrl:
    process.env.NEXT_PUBLIC_ANDROID_APK_URL || "/downloads/nivara-android.apk",
  androidFileName: "NIVARA-v1.0.0.apk",
  androidVersion: "1.0.0",
  androidSizeLabel: "69 MB",
  iosStatus: "coming_soon" as const,
};
