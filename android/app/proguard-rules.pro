# Tesseract's native code looks these up by name.
-keep class com.googlecode.tesseract.android.** { *; }
-keep class com.googlecode.leptonica.android.** { *; }
# So does ONNX Runtime's.
-keep class ai.onnxruntime.** { *; }
