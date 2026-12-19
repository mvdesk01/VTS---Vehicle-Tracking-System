package com.vts.flutter_vts

import io.flutter.embedding.android.FlutterActivity
import android.content.Context
import android.content.Intent
import android.provider.Settings
import android.app.ActivityManager
import android.os.Build
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.os.Bundle

import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.content.pm.Signature
import android.util.Base64
import java.security.MessageDigest

import androidx.annotation.NonNull;
import io.flutter.plugin.common.MethodCall;
import com.google.android.gms.safetynet.SafetyNet;
import com.google.android.gms.safetynet.SafetyNetApi;
import com.google.android.gms.tasks.OnSuccessListener;
import com.google.android.gms.tasks.Task;
import com.scottyab.rootbeer.RootBeer

class MainActivity: FlutterActivity() {

    private val CHANNEL = "com.vts.gps/battery_optimization"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {

                    "isBackgroundRestricted" -> {
                        val isRestricted = isBackgroundRestricted()
                        result.success(isRestricted)
                    }

                    "openBatteryUsageSettings" -> {
                        openBatteryUsageSettings()
                        result.success(null)
                    }

                    "verifySignature" -> {
                        val isValid = verifyAppSignature()
                        result.success(isValid)
                    }

                    "AppSignature" -> {
                        val  app_Signature = AppSignature()
                        result.success(app_Signature)
                    }

                    "checkAppIntegrity" -> {
                        checkAppIntegrity(result)
//                        result.success(null)
                    }

                    "isJailbroken" -> {
                        val isRooted = RootBeer(applicationContext).isRooted
                        result.success(isRooted)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun isBackgroundRestricted(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            activityManager.isBackgroundRestricted
        } else {
            false // Background restriction is not enforced on versions below Android Q
        }
    }
     private fun openBatteryUsageSettings() {

        val intent = Intent()
        intent.action = Settings.ACTION_BATTERY_SAVER_SETTINGS
        startActivity(intent)
    }

//    private fun verifyAppSignature(): Boolean {
//        return try {
//            val packageInfo: PackageInfo = packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
//            for (signature: Signature in packageInfo.signingInfo.apkContentsSigners) {
//                val md: MessageDigest = MessageDigest.getInstance("SHA-256")
//                md.update(signature.toByteArray())
//                val currentSignature: String = Base64.encodeToString(md.digest(), Base64.NO_WRAP)
//                println("current app signature: "+currentSignature) // Changed from print to println for better visibility
////                var Sign: String = currentSignature.toString()
//
//                if (currentSignature.toString() == "H7yjlQqxtps0Lqp02TloPU1CzfEaJAsXjeYNx1zSdfk=") {
//                    return true
//                }
////            1oHQUCFBo9aIU/VVw7yNknFOKTEisv2UipRFd3wClh0=
////            +ZctpyJb8Hm8hcbOgP+/2aDZvhE=
//
//                //H7yjlQqxtps0Lqp02TloPU1CzfEaJAsXjeYNx1zSdfk=
////               SHA-256:- 1F:BC:A3:95:0A:B1:B6:9B:34:2E:AA:74:D9:39:68:3D:4D:42:CD:F1:1A:24:0B:17:8D:E6:0D:C7:5C:D2:75:F9
//            }
//            false
//        } catch (e: Exception) {
//            e.printStackTrace()
//            false
//        }
//    }

    private fun verifyAppSignature(): Boolean {
        return try {
            val packageInfo: PackageInfo = packageManager.getPackageInfo(
                packageName,
                PackageManager.GET_SIGNING_CERTIFICATES
            )

            val signatures = packageInfo.signingInfo?.apkContentsSigners
                ?: return false

            for (signature: Signature in signatures) {
                val md: MessageDigest = MessageDigest.getInstance("SHA-256")
                md.update(signature.toByteArray())

                val currentSignature: String =
                    Base64.encodeToString(md.digest(), Base64.NO_WRAP)

                println("current app signature: $currentSignature")

                if (currentSignature == "H7yjlQqxtps0Lqp02TloPU1CzfEaJAsXjeYNx1zSdfk=") {
                    return true
                }
            }

            false
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }



//    private fun AppSignature(): String {
//        return try {
//            val packageInfo: PackageInfo = packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
//            for (signature: Signature in packageInfo.signingInfo.apkContentsSigners) {
//                val md: MessageDigest = MessageDigest.getInstance("SHA")
//                md.update(signature.toByteArray())
//                val currentSignature: String = Base64.encodeToString(md.digest(), Base64.DEFAULT)
//
//                return currentSignature.toString()
//            }
//            ""
//        } catch (e: Exception) {
//            e.printStackTrace()
//            ""
//        }
//    }

    private fun AppSignature(): String {
        return try {
            val packageInfo: PackageInfo = packageManager.getPackageInfo(
                packageName,
                PackageManager.GET_SIGNING_CERTIFICATES
            )

            val signatures = packageInfo.signingInfo?.apkContentsSigners
                ?: return ""

            for (signature: Signature in signatures) {
                val md: MessageDigest = MessageDigest.getInstance("SHA")
                md.update(signature.toByteArray())

                val currentSignature: String =
                    Base64.encodeToString(md.digest(), Base64.DEFAULT)

                return currentSignature
            }

            ""
        } catch (e: Exception) {
            e.printStackTrace()
            ""
        }
    }


    private fun checkAppIntegrity(result: MethodChannel.Result) {
        SafetyNet.getClient(this).attest(ByteArray(0), "AIzaSyDMYM9mI3si6uKJcgBRb4-7FuLSSXWv7Tg")  //API Key
            .addOnSuccessListener { response ->
                var integrityToken = response.jwsResult
                if (integrityToken != null) {
                    result.success(integrityToken)
                } else {
                    result.error("ERROR", "Integrity token is null", null)
                }
            }
            .addOnFailureListener  { e ->
                result.error("ERROR", "SafetyNet request failed", null)
            }
        helloWorld()
    }

      private fun helloWorld(){
          print("demo method for checking the app tempering")
      }

}
