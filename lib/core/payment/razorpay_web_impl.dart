// lib/core/payment/razorpay_web_impl.dart
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:js' as js;
import 'dart:convert';
import 'razorpay_stub.dart';

class SharedRazorpayWeb implements SharedRazorpay {
  Function(dynamic)? _onSuccess;
  Function(dynamic)? _onError;

  @override
  void init({
    required Function(dynamic) onSuccess,
    required Function(dynamic) onError,
  }) {
    _onSuccess = onSuccess;
    _onError = onError;
  }

  @override
  void open(Map<String, dynamic> options) {
    // Add handlers into the options map
    final jsOptions = js.JsObject.jsify({
      ...options,
      'handler': js.JsFunction.withThis((_, response) {
        _onSuccess?.call({
          'razorpay_payment_id': response['razorpay_payment_id'],
          'razorpay_order_id':   response['razorpay_order_id'],
          'razorpay_signature':  response['razorpay_signature'],
        });
      }),
      'modal': {
        'ondismiss': js.JsFunction.withThis((_, ) {
          _onError?.call({'message': 'Payment popup was closed by user.'});
        }),
      },
    });

    try {
      final rzp = js.JsObject(js.context['Razorpay'], [jsOptions]);
      rzp.callMethod('open');
    } catch (e) {
      _onError?.call({'message': 'Razorpay JS SDK not loaded: $e'});
    }
  }

  @override
  void clear() {
    _onSuccess = null;
    _onError = null;
  }
}

SharedRazorpay getRazorpayInstance() => SharedRazorpayWeb();