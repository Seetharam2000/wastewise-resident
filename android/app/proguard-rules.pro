# Custom configurations
# Razorpay Proguard Rules
-keep class com.razorpay.** { *; }
-dontwarn com.razorpay.**

# Prevent R8 from complaining about missing dependencies on the classpath
-dontwarn com.google.android.gms.wallet.**
-dontwarn com.appsflyer.**