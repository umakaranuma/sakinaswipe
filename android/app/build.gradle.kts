import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Where the Play upload key is, and its password. Git ignores the file; create
// it with `python tool/create_upload_key.py`.
val uploadKey: Properties? =
    rootProject.file("key.properties").takeIf { it.exists() }?.let { file ->
        Properties().apply { file.reader().use(::load) }
    }

fun Properties.required(name: String): String =
    requireNotNull(getProperty(name)?.takeIf { it.isNotBlank() }) {
        "android/key.properties has no value for '$name'."
    }

android {
    namespace = "com.fynux.sakina"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Required by flutter_local_notifications for scheduled reminders.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.fynux.sakina"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        uploadKey?.let { key ->
            create("release") {
                storeFile = rootProject.file(key.required("storeFile"))
                storePassword = key.required("storePassword")
                keyAlias = key.required("keyAlias")
                keyPassword = key.required("keyPassword")
            }
        }
    }

    buildTypes {
        debug {
            // Google Play only sells to a build signed with the key it knows
            // (error "not configured for billing"), so a debug build uses the
            // upload key too when there is one.
            uploadKey?.let { signingConfig = signingConfigs.getByName("release") }
        }
        release {
            // Without the upload key, the debug key keeps `flutter run --release`
            // working. App bundles are refused below.
            signingConfig =
                signingConfigs.getByName(if (uploadKey == null) "debug" else "release")
        }
    }
}

// An app bundle exists only to be uploaded, so never build one with the debug key.
if (uploadKey == null) {
    gradle.taskGraph.whenReady {
        if (hasTask("${project.path}:bundleRelease")) {
            throw GradleException(
                "No upload key: android/key.properties is missing. " +
                    "Run `python tool/create_upload_key.py` first.",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
