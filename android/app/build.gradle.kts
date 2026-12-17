plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Firebase config per flavor: src/dev and src/prod hold the google-services.json (spec 008).
    id("com.google.gms.google-services")
}

// Kotlin 2.3 (spec 009: firebase_auth's Android SDK carries Kotlin 2.4 metadata) no longer
// accepts `kotlinOptions.jvmTarget`; the compilerOptions DSL sets the same JVM 11 target.
kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11)
    }
}

// Release signing (spec 010, research R4). The upload keystore comes from the environment so
// no secret is written to disk or to the repo. Only the prod release variant uses it: it
// refuses to build without it (see the task graph check below). The dev flavor's release
// build keeps the debug key so local release builds keep working.
val releaseKeystoreVariables =
    listOf(
        "ANDROID_KEYSTORE_PATH",
        "ANDROID_KEYSTORE_PASSWORD",
        "ANDROID_KEY_ALIAS",
        "ANDROID_KEY_PASSWORD",
    )
val missingReleaseKeystoreVariables =
    releaseKeystoreVariables.filter { System.getenv(it).isNullOrBlank() }

android {
    namespace = "com.abeereducation.applyuni"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications 20.x needs core-library desugaring (java.time on older Android).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    defaultConfig {
        applicationId = "com.abeereducation.applyuni"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "ApplyUni Dev")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "ApplyUni")
        }
    }

    signingConfigs {
        // Always declared, filled only when every variable is set. Which variant uses it is
        // decided in `androidComponents` below, not here, so that the build type never
        // gives the dev flavor this key.
        create("release") {
            if (missingReleaseKeystoreVariables.isEmpty()) {
                storeFile = file(System.getenv("ANDROID_KEYSTORE_PATH"))
                storePassword = System.getenv("ANDROID_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("ANDROID_KEY_ALIAS")
                keyPassword = System.getenv("ANDROID_KEY_PASSWORD")
            }
        }
    }
}

androidComponents {
    onVariants(selector().withBuildType("release")) { variant ->
        if (variant is com.android.build.api.variant.ApplicationVariant) {
            if (variant.flavorName == "prod") {
                // With the variables missing, no config is set and the task graph check
                // below stops the build: prod never falls back to the debug key.
                if (missingReleaseKeystoreVariables.isEmpty()) {
                    variant.signingConfig.setConfig(android.signingConfigs.getByName("release"))
                }
            } else {
                variant.signingConfig.setConfig(android.signingConfigs.getByName("debug"))
            }
        }
    }
}

// Fails a build that would produce the prod release APK or bundle without the upload keystore.
// It runs when the task graph is known, so debug builds and the dev flavor are not affected.
val prodReleaseSigningTask = Regex("^(assemble|bundle|package|validateSigning|sign)ProdRelease.*")
gradle.taskGraph.whenReady {
    val buildsProdRelease = allTasks.any { prodReleaseSigningTask.matches(it.name) }
    if (buildsProdRelease && missingReleaseKeystoreVariables.isNotEmpty()) {
        throw GradleException(
            "The prod release build must be signed with the upload keystore, but these " +
                "environment variables are missing or empty: " +
                missingReleaseKeystoreVariables.joinToString(", ") +
                ". Set all of " + releaseKeystoreVariables.joinToString(", ") +
                ". Prod never falls back to the debug key.",
        )
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Required by isCoreLibraryDesugaringEnabled above.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
