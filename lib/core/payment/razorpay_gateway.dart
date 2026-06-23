// lib/core/payment/razorpay_gateway.dart

// 1. Export the common interfaces, but HIDE the fallback implementation function stub
export 'razorpay_stub.dart' hide getRazorpayInstance;

// 2. Dynamically swap the actual working implementations based on target platform conditions
export 'razorpay_stub.dart'
    if (dart.library.io) 'razorpay_mobile_impl.dart'
    if (dart.library.html) 'razorpay_web_impl.dart';