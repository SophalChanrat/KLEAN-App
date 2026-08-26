allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
// These plugins compile their Android sources against Java 8, which javac
// reports as obsolete and a future AGP will reject. geolocator_android declares
// 1.8 explicitly; flutter_facebook_auth declares nothing and inherits AGP's
// Java 8 default. Raise both to 17 to match the app. Modules already on 11 or
// 17 are left alone. Named explicitly because AGP fails with "targetCompatibility
// is not yet finalized" if the current level is read during configuration -- if
// another plugin regresses, javac will name it and it can be added here.
//
// Set on the `android` extension, not the JavaCompile task: AGP drives javac
// from the extension's compileOptions, and the task's own sourceCompatibility
// properties are an unrelated Gradle default that has no effect on the emitted
// bytecode. withGroovyBuilder keeps AGP types off the root buildscript
// classpath. Must sit above the evaluationDependsOn block, which forces
// evaluation and would make afterEvaluate throw.
val javaEightOffenders = setOf("geolocator_android", "flutter_facebook_auth")

subprojects {
    if (name in javaEightOffenders) {
        afterEvaluate {
            extensions.findByName("android")?.withGroovyBuilder {
                getProperty("compileOptions")!!.withGroovyBuilder {
                    setProperty("sourceCompatibility", JavaVersion.VERSION_17)
                    setProperty("targetCompatibility", JavaVersion.VERSION_17)
                }
            }
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
