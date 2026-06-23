# Preserve all internal Razorpay classes from being removed or renamed by R8
-keep class com.razorpay.** { *; }
-dontwarn com.razorpay.**

# Protect internal JavaScript interfaces required for checkout web views
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
-keepattributes JavascriptInterface