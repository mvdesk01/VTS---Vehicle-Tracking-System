-keep class io.flutter.** { *; }
-dontwarn io.flutter.embedding.**


# General Flutter & Dart rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.FlutterInjector
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.embedding.engine.** { *; }
-keep class io.flutter.embedding.engine.plugins.** { *; }
-keep class io.flutter.plugin.common.MethodChannel$IncomingMethodCallHandler { *; }
-keep class io.flutter.plugin.common.EventChannel$IncomingStreamRequestHandler { *; }

# For Http package
-keepattributes Signature, InnerClasses, Exceptions, *Annotation*, EnclosingMethod
-keepnames class okhttp3.internal.publicsuffix.PublicSuffixDatabase
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn retrofit2.PlatformTypes
-keep class retrofit2.** { *; }
-dontwarn retrofit2.Platform$Java8
-dontwarn retrofit2.Platform

# For SharedPreferences package
-keep class androidx.preference.** { *; }
-keep class androidx.fragment.app.** { *; }

# For Google Maps & related plugins
-keep class com.google.android.gms.maps.** { *; }
-keep interface com.google.android.gms.maps.** { *; }
-keep class com.google.maps.api.android.lib6.** { *; }
-keep class com.google.android.gms.maps.model.** { *; }
-keepclassmembers class * {
  @com.google.android.gms.maps.internal.** <fields>;
}
-dontwarn com.google.android.gms.maps.**
-keep class com.google.android.gms.location.** { *; }

# For Google Maps Webservice package
-keep class com.google.maps.** { *; }
-keep interface com.google.maps.** { *; }
-dontwarn com.google.maps.**

# For File Picker package
-keep class com.mr.flutter.plugin.filepicker.** { *; }

# For Geolocator package
-keep class com.baseflow.geolocator.** { *; }

# For Geocoding package
-keep class com.baseflow.geocoding.** { *; }

# For Permission Handler package
-keep class com.baseflow.permissionhandler.** { *; }
-keep class com.baseflow.permissionhandler.** { *; }

# For URL Launcher
-keep class io.flutter.plugins.urllauncher.** { *; }

# For PDF package
-keep class com.itextpdf.** { *; }
-keep class com.itextpdf.kernel.** { *; }

# For Connectivity Plus package
-keep class dev.fluttercommunity.plus.connectivity.** { *; }

# For Root Tester
-keep class com.ahmedbahaa.root_tester.** { *; }

# For Encrypt package
-keep class javax.crypto.** { *; }
-keep class javax.crypto.spec.** { *; }
-dontwarn sun.security.**

# For Open File
-keep class com.mr.flutter.plugin.** { *; }

# For RFlutter Alert
-keep class com.codefoe.** { *; }

# For Jiffy
-keep class com.jakewharton.threetenabp.** { *; }
-dontwarn org.threeten.**

# For Internet Connection Checker Plus
-keep class com.github.pwittchen.reactivenetwork.** { *; }

# For Path Provider
-keep class io.flutter.plugins.pathprovider.** { *; }

# For Connectivity Plus
-keep class dev.fluttercommunity.plus.connectivity.** { *; }
