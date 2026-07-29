import java.util.Properties
import java.io.FileInputStream

// 1. 플러그인 선언 (맨 위에 있어야 함)
plugins {
    id("com.google.gms.google-services") version "4.4.1" apply false
    // 기존에 다른 id(...) 선언이 있었다면 여기에 이어서 적으세요.
}

// 2. key.properties 로드 로직
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { input ->
        keystoreProperties.load(input)
    }
    extra["keystoreProperties"] = keystoreProperties
    println("✅ [Root Gradle] key.properties 로드 성공: ${keystorePropertiesFile.absolutePath}")
} else {
    println("⚠️ [Root Gradle] key.properties 파일을 찾을 수 없습니다. (릴리즈 빌드 시 에러 발생 가능)")
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// 빌드 디렉토리 설정
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// ====================================================================
// 💡 [여기서부터 하단까지가 징글징글한 버전 검사를 찢어발기는 최종 방어벽입니다]
// ====================================================================

subprojects {
    tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
        compilerOptions {
            // 외부 라이브러리들의 Java (11) vs Kotlin (21) 버전 불일치 검사를 강제로 무력화합니다!
            freeCompilerArgs.add("-Xjvm-target-validation-mode=warning")
        }
    }
}
