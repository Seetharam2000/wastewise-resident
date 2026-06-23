plugins {
    id("com.android.application") version "9.0.1"
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("dev.flutter.flutter-gradle-plugin")
    // Explicitly apply the Kotlin Android plugin to fix the block resolving issues
    id("org.jetbrains.kotlin.android")
}

// AGP 9.0.1 Strict DSL Declaration
configure<com.android.build.api.dsl.ApplicationExtension> {
    namespace = "com.example.wastewise_resident"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.example.wastewise_resident"
        minSdk = flutter.minSdkVersion 
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = true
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

// FIXED: AGP 9.0.1 compliant syntax to enforce Java 17 / JVM 17 compile parameters
tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}

// Blocks Razorpay duplicate core namespace import conflicts automatically
configurations.all {
    exclude(group = "com.razorpay", module = "core")
}

// Forces backward-compatible AndroidX Lifecycle versions to stop SDK 35 build crashes
configurations.all {
    resolutionStrategy.eachDependency {
        if (requested.group.startsWith("androidx.")) {
            if (requested.name.startsWith("lifecycle-")) {
                useVersion("2.7.0")
            }
        }
    }
}
subprojects {
    afterEvaluate {
        extensions.findByType<com.android.build.gradle.BaseExtension>()?.apply {
            compileSdkVersion(36)
        }
    }
}