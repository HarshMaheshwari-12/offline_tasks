// This 'plugins' block is mandatory in the root build.gradle.kts
// to declare the version for plugins used in subprojects (like 'app').
plugins {
    // 👇 FIX: Declare the google-services plugin ID and its version here.
    // 'apply false' means the plugin is defined here but only applied
    // in the module's build file (android/app/build.gradle.kts).
    id("com.google.gms.google-services") version "4.4.4" apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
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
