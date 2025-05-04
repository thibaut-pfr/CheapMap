buildscript {
    val kotlinVersion = "2.1.10"   // Mets à jour avec la dernière version, par exemple '1.9.0'

    repositories {
        google()  // Ajoute ce repository
        mavenCentral()
    }
    dependencies {
        classpath("com.android.tools.build:gradle:8.7.3")// Ta version d'AGP
        classpath("com.google.gms:google-services:4.4.2") // Plugin Firebase
    }
}

allprojects {
    repositories {
        google()  // Assure-toi qu'il est bien ici aussi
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
