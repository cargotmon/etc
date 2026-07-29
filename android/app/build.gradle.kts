plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "kr.lsj.etc.etc"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    // 1. 내 프로젝트 자바 컴파일러를 21로 세팅
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21

        // 💡 이 한 줄을 추가하여 자바 호환성 검사를 통과시킵니다.
        isCoreLibraryDesugaringEnabled = true
    }

    // 2. 내 프로젝트 코틀린 jvmTarget을 21로 세팅
    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_21.toString()
    }

    defaultConfig {
        applicationId = "kr.lsj.etc.etc"
        minSdk = flutter.minSdkVersion
        targetSdk = 37
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        val props = rootProject.extra["keystoreProperties"] as? java.util.Properties

        create("release") {
            if (props != null) {
                keyAlias = props.getProperty("keyAlias")
                keyPassword = props.getProperty("keyPassword")
                storePassword = props.getProperty("storePassword")
                storeFile = file(props.getProperty("storeFile"))
            }
        }
    }

    buildTypes {
        getByName("debug") {
            signingConfig = signingConfigs.getByName("debug")
        }
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:33.1.2"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("androidx.activity:activity:1.8.0")
    implementation("androidx.activity:activity-ktx:1.8.0")

    // 💡 이 한 줄을 추가하여 실제 구동 엔진을 그레이들에 꽂아 넣습니다.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

// ====================================================================
// 💡 [여기서부터 하단까지가 모든 억까 에러들을 완벽하게 차단하는 구간입니다]
// ====================================================================

// [처방 1] AGP 9.1.0 요구하는 glance 최신 알파 라이브러리를 안정 버전으로 강제 고정
configurations.all {
    resolutionStrategy {
        force("androidx.glance:glance-appwidget:1.1.0")
        force("androidx.glance:glance:1.1.0")
    }
}

// [처방 2] 모든 외부 플러그인(file_picker, home_widget 등)의 자바/코틀린을 21로 강제 통일
rootProject.subprojects {
    tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
        kotlinOptions {
            jvmTarget = "21"
        }
    }
    tasks.withType<JavaCompile>().configureEach {
        sourceCompatibility = "21"
        targetCompatibility = "21"
    }
}

// [처방 3] 툴체인을 안스 내장 자바인 21로 고정하여 없는 자바(17) 다운로드 에러를 원천 차단
kotlin {
    jvmToolchain(21)
}

// 파일 맨~ 밑에 아래 코드를 그대로 이어서 붙여넣으세요!
tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
    compilerOptions {
        // 코틀린과 자바의 JVM 타겟 버전이 다르더라도 에러를 내지 말고 무조건 빌드를 통과시키라는 옵션입니다.
        freeCompilerArgs.add("-Xjvm-target-validation-mode=warning")
    }
}

