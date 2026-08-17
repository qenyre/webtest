# Flutter's own classes are kept by the engine's rules; these cover the
# plugins used here that reach code through reflection.
-keep class io.flutter.** { *; }
-keep class com.ryanheise.just_audio.** { *; }
-keep class com.ryanheise.audio_session.** { *; }
-dontwarn io.flutter.embedding.**
