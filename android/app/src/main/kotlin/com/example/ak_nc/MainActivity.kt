package com.example.ak_nc

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.yourdomain.install_permission"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "canInstallPackages" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        val canInstall = packageManager.canRequestPackageInstalls()
                        result.success(canInstall)
                    } else {
                        result.success(true)
                    }
                }

                "installApk" -> {
                    val filePath = call.argument<String>("filePath")
                    if (filePath != null) {
                        installApk(filePath)
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGUMENT", "filePath is required", null)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun installApk(filePath: String) {
        val apkFile = File(filePath)
        val apkUri: Uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            FileProvider.getUriForFile(this, "$packageName.fileprovider", apkFile)
        } else {
            Uri.fromFile(apkFile)
        }

        val intent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(apkUri, "application/vnd.android.package-archive")
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_GRANT_READ_URI_PERMISSION
        }

        startActivity(intent)
    }
}



// package com.example.ak_nc

// import io.flutter.embedding.android.FlutterActivity
// import android.content.pm.PackageManager
// import android.os.Build
// import android.os.Bundle
// import android.provider.Settings
// import io.flutter.plugin.common.MethodChannel

// class MainActivity : FlutterActivity() {
//     private val CHANNEL = "com.yourdomain.install_permission"

//     override fun configureFlutterEngine(flutterEngine: io.flutter.embedding.engine.FlutterEngine) {
//         super.configureFlutterEngine(flutterEngine)

//         MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
//             call, result ->
//             if (call.method == "canInstallPackages") {
//                 if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
//                     val canInstall = packageManager.canRequestPackageInstalls()
//                     result.success(canInstall)
//                 } else {
//                     result.success(true) // Before Android 8.0, permission not required
//                 }
//             } else {
//                 result.notImplemented()
//             }
//         }
//     }
// }
