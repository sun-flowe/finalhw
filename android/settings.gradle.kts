pluginManagement {
    val flutterSdkPath = try {
        val properties = java.util.Properties()
        file("local.properties").inputStream().use { properties.load(it) }
        val flutterSdkPath = properties.getProperty("flutter.sdk")
        require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
        flutterSdkPath
    } catch (e: Exception) {
        throw GradleException("flutter.sdk not found. Define location with flutter.sdk in the local.properties file.")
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
    // ★★★ 關鍵修改：將 8.1.1 升級為 8.3.2 以支援 Java 21 ★★★
    id("com.android.application") version "8.3.2" apply false
    // ★★★ 同步升級 Kotlin 版本 ★★★
    id("org.jetbrains.kotlin.android") version "1.9.24" apply false
}

include(":app")