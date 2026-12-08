import java.util.Properties
import java.io.FileInputStream
import java.util.zip.ZipFile
import com.android.build.api.dsl.ApplicationExtension
import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.jetbrains.kotlin.gradle.tasks.KotlinCompile

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

val localProperties = Properties()
val localPropertiesFile = rootProject.file("local.properties")
if (localPropertiesFile.exists()) {
    localProperties.load(FileInputStream(localPropertiesFile))
}

fun quotedBuildConfigValue(key: String): String =
    "\"" + (localProperties.getProperty(key).orEmpty()).replace("\\", "\\\\").replace("\"", "\\\"") + "\""

val tuyaSdkVersion = "7.11.0"
configurations.configureEach {
    exclude(group = "com.thingclips.smart", module = "thingsmart-modularCampAnno")
}

val tuyaCacheAar by configurations.creating {
    isCanBeConsumed = false
    isTransitive = false
}
val tuyaCacheJar = layout.buildDirectory.file("tuya/thingsmart-cache-business-$tuyaSdkVersion.jar")
val extractTuyaCacheJar by tasks.registering {
    inputs.files(tuyaCacheAar)
    outputs.file(tuyaCacheJar)
    doLast {
        ZipFile(tuyaCacheAar.singleFile).use { aar ->
            // This 7.11.0 AAR contains only bytecode and a conflicting library namespace.
            check(aar.entries().asSequence().map { it.name }.toSet() == setOf(
                "AndroidManifest.xml",
                "R.txt",
                "classes.jar",
                "META-INF/com/android/build/gradle/aar-metadata.properties",
            ) && aar.getInputStream(aar.getEntry("R.txt")).use { it.read() } == -1) {
                "Tuya cache AAR layout changed; review its Android contents before extracting the JAR."
            }
            val output = tuyaCacheJar.get().asFile
            output.parentFile.mkdirs()
            aar.getInputStream(aar.getEntry("classes.jar")).use { source ->
                output.outputStream().use { source.copyTo(it) }
            }
        }
    }
}

extensions.configure<ApplicationExtension> {
    namespace = "com.jesselicious.app"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion
    buildFeatures {
        buildConfig = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.jesselicious.app"
        minSdk = 24
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        buildConfigField("String", "TUYA_APP_KEY", quotedBuildConfigValue("tuya.appKey"))
        buildConfigField("String", "TUYA_APP_SECRET", quotedBuildConfigValue("tuya.appSecret"))
    }

    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }

    if (keystorePropertiesFile.exists()) {
        signingConfigs {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = keystoreProperties["storeFile"]?.let { file(it) }
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

tasks.withType<KotlinCompile>().configureEach {
    compilerOptions.jvmTarget.set(JvmTarget.JVM_17)
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    implementation(fileTree("libs") { include("*.aar") })
    implementation("com.facebook.soloader:soloader:0.10.4")
    implementation("com.alibaba:fastjson:1.1.67.android")
    implementation("com.squareup.okhttp3:okhttp-urlconnection:3.14.9")
    implementation("com.thingclips.smart:thingsmart:$tuyaSdkVersion") {
        exclude(group = "com.thingclips.smart", module = "thingsmart-cache-business")
    }
    tuyaCacheAar("com.thingclips.smart:thingsmart-cache-business:$tuyaSdkVersion@aar")
    implementation(files(tuyaCacheJar).builtBy(extractTuyaCacheJar))
    implementation("androidx.wear.tiles:tiles:1.4.1")
    implementation("androidx.wear.protolayout:protolayout:1.2.1")
    implementation("androidx.wear.watchface:watchface-complications-data-source:1.2.1")
    implementation("androidx.concurrent:concurrent-futures:1.2.0")
    implementation("com.google.guava:guava:33.3.1-android")
    testImplementation("junit:junit:4.13.2")
}

flutter {
    source = "../.."
}
