# Keep Flutter wrapper & ZegoCloud / Razorpay / Sentry native JNI classes
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

-keep class im.zego.** { *; }
-dontwarn im.zego.**
-keep class com.zego.** { *; }
-dontwarn com.zego.**

-keep class com.razorpay.** { *; }
-dontwarn com.razorpay.**

-dontwarn com.google.android.play.core.**

-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
