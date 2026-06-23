// lib/core/payment/razorpay_mobile_impl.dart
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'razorpay_stub.dart';

class SharedRazorpayMobile implements SharedRazorpay {
  late Razorpay _razorpay;

  @override
  void init({
    required Function(dynamic) onSuccess,
    required Function(dynamic) onError,
  }) {
    _razorpay = Razorpay();
    
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse response) {
      onSuccess(response);
    });
    
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse response) {
      onError(response);
    });
  }

  @override
  void open(Map<String, dynamic> options) {
    _razorpay.open(options);
  }

  @override
  void clear() {
    _razorpay.clear();
  }
}

// CRITICAL FIX: Implement the global factory method contract signature for Mobile.
// This is exactly what resolves the "getRazorpayInstance is undefined" red error!
SharedRazorpay getRazorpayInstance() => SharedRazorpayMobile();