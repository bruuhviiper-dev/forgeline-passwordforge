import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

// Redirect build output to E: to avoid filling C: drive
// Must be set BEFORE android{} and flutter{} so the Flutter plugin
// registers jniLibs at the correct path for mergeReleaseNativeLibs
layout.buildDirectory.set(file("E:/forgeline-builds/passwordforge"))

val keyPropertiesFile = rootProject.file("key.properties")
val keyProperties = Properties()
if (keyPropertiesFile.exists()) {
    keyPropertiesFile.inputStream().use { keyProperties.load(it) }
}

android {
    namespace = "com.forgelinelabs.passwordforge"
    compileSdk = 36
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    signingConfigs {
        create("release") {
            keyAlias      = keyProperties["keyAlias"] as String?
            keyPassword   = keyProperties["keyPassword"] as String?
            storeFile     = keyProperties["storeFile"]?.let { file(it as String) }
            storePassword = keyProperties["storePassword"] as String?
        }
    }

    defaultConfig {
        applicationId = "com.forgelinelabs.passwordforge"
        minSdk = 26
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = if (keyPropertiesFile.exists())
                signingConfigs.getByName("release")
            else
                signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    packaging {
        jniLibs {
            useLegacyPackaging = false
        }
    }

    // Workaround: Flutter Gradle plugin doesn't properly register its jniLibs
    // directory with AGP 8.11.1 mergeReleaseNativeLibs task.
    // Explicitly include libapp.so from Flutter's intermediates output.
    sourceSets {
        getByName("main") {
            jniLibs.srcDir(layout.buildDirectory.dir("intermediates/flutter/release/jniLibs"))
        }
    }

    lint {
        checkReleaseBuilds = false
        abortOnError = false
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

// Ensure mergeReleaseNativeLibs runs after Flutter compiles libapp.so
afterEvaluate {
    tasks.matching { it.name == "mergeReleaseNativeLibs" }.configureEach {
        dependsOn(tasks.matching { it.name.startsWith("compileFlutterBuildRelease") })
    }
    tasks.matching { it.name == "bundleRelease" }.configureEach {
        dependsOn(tasks.matching { it.name.startsWith("compileFlutterBuildRelease") })
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
