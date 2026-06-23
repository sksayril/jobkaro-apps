import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Load keystore properties
val keystorePropertiesFile = file("../key.properties")
val keystoreProperties = Properties()
var keystorePropertiesLoaded = false
if (keystorePropertiesFile.exists()) {
    try {
        FileInputStream(keystorePropertiesFile).use {
            keystoreProperties.load(it)
            keystorePropertiesLoaded = true
            println("✓ Keystore properties loaded successfully")
        }
    } catch (e: Exception) {
        println("✗ Error loading keystore properties: ${e.message}")
    }
} else {
    println("✗ Keystore properties file not found at: ${keystorePropertiesFile.absolutePath}")
}

android {
    namespace = "com.jobkaro.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.jobkaro.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keystorePropertiesLoaded) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                val storeFilePath = keystoreProperties["storeFile"] as String
                val keystoreFile = file("../$storeFilePath")
                if (keystoreFile.exists()) {
                    storeFile = keystoreFile
                    storePassword = keystoreProperties["storePassword"] as String
                    println("✓ Release signing config created with keystore: $storeFilePath")
                } else {
                    println("✗ Keystore file not found at: ${keystoreFile.absolutePath}")
                }
            }
        } else {
            println("✗ Release signing config not created - keystore properties not loaded")
        }
    }

    buildTypes {
        release {
            if (keystorePropertiesLoaded) {
                signingConfig = signingConfigs.getByName("release")
            }
            // Enable ProGuard/R8 for release builds
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

flutter {
    source = "../.."
}
