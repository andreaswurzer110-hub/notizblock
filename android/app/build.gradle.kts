import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release-Signierung aus android/key.properties laden (nicht in Git!).
// Fehlt die Datei, wird auf Debug-Keys zurückgefallen, damit lokale Builds laufen.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseSigning = keystorePropertiesFile.exists()
if (hasReleaseSigning) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.example.notizblock"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // Endgültige App-Identität (Play Store). Interner Kotlin-Namespace bleibt
        // bewusst com.example.notizblock – für OAuth/Store zählt nur applicationId.
        applicationId = "at.aw.notizblock"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // libhunspell.so für die Rechtschreibprüfung; C++-Laufzeit fest
        // eingebaut, damit keine libc++_shared.so mit muss.
        externalNativeBuild {
            cmake {
                arguments += "-DANDROID_STL=c++_static"
            }
        }
    }

    // Rechtschreibprüfung (seit 1.40.1): Hunspell aus src/main/cpp/hunspell.
    externalNativeBuild {
        cmake {
            path = file("src/main/cpp/CMakeLists.txt")
            version = "3.22.1"
        }
    }

    signingConfigs {
        create("release") {
            if (hasReleaseSigning) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Mit eigenem Upload-Key signieren, sobald key.properties existiert –
            // sonst Debug-Keys (damit `flutter run --release` weiter funktioniert).
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Autopool-Scanner „Foto“/„Galerie“ (CodeFinder): dieselbe gebündelte ML-Kit-Fassung,
    // die mobile_scanner schon mitbringt – kostet also keinen Platz.
    implementation("com.google.mlkit:barcode-scanning:17.3.0")
}
