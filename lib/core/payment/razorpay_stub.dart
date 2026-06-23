// lib/core/payment/razorpay_stub.dart

abstract class SharedRazorpay {
  // Abstract methods that both mobile and web implementations must fulfill
  void init({
    required Function(dynamic) onSuccess,
    required Function(dynamic) onError,
  });

  void open(Map<String, dynamic> options);

  void clear();
}

// CRITICAL FIX: Declare the global platform factory contract signature here.
// This allows payment_screen.dart to call it without throwing "undefined method" errors.
SharedRazorpay getRazorpayInstance() => throw UnsupportedError(
      'Cannot create a razorpay platform instance without conditional imports.',
    );