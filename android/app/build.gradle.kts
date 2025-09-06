plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.vibesync.moodplayer"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973" // <-- Updated NDK version as per plugin requirement

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.vibesync.moodplayer"
        // FIX: Firebase Auth requires minSdk >= 23
        minSdk = 23
        targetSdk = flutter.targetSdkVersion
        versionCode = 4
        versionName = "1.1.0"   // <-- Optional, for display in Play Store
    }

    signingConfigs {
        create("release") {
            storeFile = file("C:/Users/k/key.jks")
            storePassword = "114477"
            keyAlias = "vibekey"
            keyPassword = "114477"
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")

            // Disable resource shrinking to prevent build issues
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
