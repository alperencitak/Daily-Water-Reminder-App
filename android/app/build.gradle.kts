import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: android/key.properties (not committed). See README.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

// AdMob IDs come from gradle properties (-PADMOB_APP_ID=... or ~/.gradle/gradle.properties)
// or from key.properties. Debug builds always use Google's official test IDs.
fun prop(name: String): String =
    (project.findProperty(name) as String? ?: keystoreProperties.getProperty(name)).orEmpty().trim()
val admobTestAppId = "ca-app-pub-3940256099942544~3347511713"
val admobTestBannerId = "ca-app-pub-3940256099942544/6300978111"

android {
    namespace = "com.alperencitak.remindertodrinkwaterapp"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        buildConfig = true
    }

    defaultConfig {
        applicationId = "com.alperencitak.remindertodrinkwaterapp"
        minSdk = 24
        targetSdk = 36
        // versionCode/versionName come from pubspec.yaml (version: x.y.z+code).
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystoreProperties.isNotEmpty()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        debug {
            // Always test ads while developing: real impressions/clicks from
            // dev devices can get the AdMob account flagged.
            manifestPlaceholders["ADMOB_APP_ID"] = admobTestAppId
            buildConfigField("String", "ADMOB_AD_UNIT_ID", "\"$admobTestBannerId\"")
        }
        // For measuring (flutter run --profile): test ads as well.
        getByName("profile") {
            manifestPlaceholders["ADMOB_APP_ID"] = admobTestAppId
            buildConfigField("String", "ADMOB_AD_UNIT_ID", "\"$admobTestBannerId\"")
        }
        release {
            signingConfig = if (keystoreProperties.isNotEmpty()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            // The Ads SDK needs a valid app id in the manifest or it crashes on start;
            // without a real one we keep the test app id and simply show no banner.
            manifestPlaceholders["ADMOB_APP_ID"] = prop("ADMOB_APP_ID").ifEmpty { admobTestAppId }
            buildConfigField("String", "ADMOB_AD_UNIT_ID", "\"${prop("ADMOB_AD_UNIT_ID")}\"")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // Reads the settings stored by the native (pre-Flutter) app once, for migration.
    implementation("androidx.datastore:datastore-preferences:1.1.7")
    // Counts steps on the phone (Recording API), see StepRecorder.kt.
    implementation("com.google.android.gms:play-services-fitness:21.3.0")
}

flutter {
    source = "../.."
}
