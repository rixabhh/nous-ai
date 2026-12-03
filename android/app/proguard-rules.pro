# JNI entry points are resolved by symbol name rather than Dart references.
-keepclasseswithmembernames class * {
    native <methods>;
}

# llama_flutter_android registers JNI classes dynamically.
-keep class com.write4me.** { *; }
-keepclassmembers class com.write4me.** { *; }

-dontwarn java.lang.invoke.**
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**
