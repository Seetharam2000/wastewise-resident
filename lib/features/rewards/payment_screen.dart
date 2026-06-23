import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

// Unified platform interface import
import '../../core/payment/razorpay_gateway.dart';

class PaymentScreen extends StatefulWidget {
  final Map<String, dynamic> paymentData;

  const PaymentScreen({super.key, required this.paymentData});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late SharedRazorpay _razorpay;
  bool _isProcessing = false;
  
  double _amount = 0.0;
  String _serviceType = 'Waste Collection Pickup';
  bool _isDemoMode = false;
  bool _isRedeemMode = false; 
  String _targetCollection = 'pickup_requests'; 
  Map<String, dynamic> _metaData = {}; 

  @override
  void initState() {
    super.initState();
    
    _amount = (widget.paymentData['amount'] as num? ?? 0.0).toDouble();
    _serviceType = widget.paymentData['serviceType'] as String? ?? 'Custom Request Pickup';
    _isDemoMode = widget.paymentData['isDemoMode'] as bool? ?? false;
    _isRedeemMode = widget.paymentData['isRedeemMode'] as bool? ?? false;
    _targetCollection = widget.paymentData['targetCollection'] as String? ?? 'pickup_requests';
    _metaData = widget.paymentData['metaData'] as Map<String, dynamic>? ?? {};

    // Get the platform-specific wrapper instance dynamically
    _razorpay = getRazorpayInstance();
    _razorpay.init(
      onSuccess: _handlePaymentSuccess,
      onError: _handlePaymentError,
    );
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _processTransaction() async {
    setState(() => _isProcessing = true);

    if (_isRedeemMode || _isDemoMode) {
      await Future.delayed(const Duration(milliseconds: 1000)); 
      if (!mounted) return;
      
      _handlePaymentSuccess({
        'razorpay_payment_id': 'claim_RCV${DateTime.now().millisecondsSinceEpoch}'
      });
      return;
    }

    try {
      final response = await http.post(
        // Change this line to:
Uri.parse('http://192.168.1.2:5001/wastewise-prod/us-central1/api/createRazorpayOrder'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          'amount': _amount,
          'serviceType': _serviceType,
        }),
      );

      if (!mounted) return;

      final responseData = jsonDecode(response.body);

      if (responseData['success'] != true) {
        throw Exception(responseData['message'] ?? "Backend rejected order generation request.");
      }

      final String razorpayOrderId = responseData['orderId'];

      var options = {
        'key': 'rzp_test_STQaRz7pOmN9OT', 
        'amount': responseData['amount'],  
        'name': 'WasteWise Kerala',
        'order_id': razorpayOrderId,       
        'description': _serviceType,
        'timeout': 300, 
        'prefill': {
          'contact': '9876543210', 
          'email': 'resident@wastewise.in'
        },
        'theme': {
          'color': '#2E7D32' 
        }
      };

      _razorpay.open(options);

    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connection Failed: ${e.toString()}'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _handlePaymentSuccess(dynamic response) async {
    if (!mounted) return;
    
    String? paymentId;
    
    // Safely parse properties out of the response regardless of incoming platform data type
    if (response is Map) {
      paymentId = response['razorpay_payment_id']?.toString() ?? response['paymentId']?.toString();
    } else {
      try {
        paymentId = (response as dynamic).paymentId?.toString();
      } catch (_) {
        paymentId = response.toString();
      }
    }
    
    final finalPaymentId = paymentId ?? 'demo_${DateTime.now().millisecondsSinceEpoch}';

    try {
      final Map<String, dynamic> firestorePayload = Map<String, dynamic>.from(_metaData);
      
      firestorePayload['paymentId'] = finalPaymentId;
      firestorePayload['status'] = 'unassigned'; 
      firestorePayload['workerId'] = ''; 
      firestorePayload['serviceType'] = _serviceType;
      
      if (firestorePayload['type'] == null) {
        firestorePayload['type'] = _isDemoMode ? 'demo' : 'scheduled';
      }
      
      if (firestorePayload['createdAt'] == null) {
        firestorePayload['createdAt'] = DateTime.now().toIso8601String();
      }

      await FirebaseFirestore.instance
          .collection(_targetCollection)
          .add(firestorePayload);

    } catch (dbError) {
      debugPrint("Error writing request record logs to Firestore: $dbError");
    }

    if (!mounted) return;
    setState(() => _isProcessing = false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: Icon(
          Icons.check_circle, 
          color: _isRedeemMode ? Colors.orange.shade700 : (_isDemoMode ? Colors.purple : const Color(0xFF2E7D32)), 
          size: 64
        ),
        title: Text(_isRedeemMode ? 'Redemption Successful!' : (_isDemoMode ? 'Demo Sandbox Success' : 'Payment Success')),
        content: Text(_isRedeemMode 
            ? 'Your reward voucher has been generated successfully!\nClaim ID: $finalPaymentId'
            : 'Your pickup order has been logged successfully!\nRef ID: $finalPaymentId'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/home'); 
            },
            child: Text(
              'OK', 
              style: TextStyle(
                color: _isRedeemMode ? Colors.orange.shade700 : (_isDemoMode ? Colors.purple : const Color(0xFF2E7D32)), 
                fontWeight: FontWeight.bold
              )
            ),
          )
        ],
      ),
    );
  }

  void _handlePaymentError(dynamic response) {
    if (!mounted) return;
    setState(() => _isProcessing = false);
    
    String? errorMessage;
    if (response is Map) {
      errorMessage = response['message']?.toString() ?? response['description']?.toString();
    } else {
      try {
        errorMessage = (response as dynamic).message?.toString();
      } catch (_) {
        errorMessage = response.toString();
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Action Cancelled: ${errorMessage ?? "Unknown Error"}'), 
        backgroundColor: Colors.redAccent
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMl = Localizations.localeOf(context).languageCode == 'ml';

    Color themeColor = const Color(0xFF2E7D32);
    String appBarTitle = isMl ? 'സുരക്ഷിത പേയ്മെന്റ്' : 'Secure Payment';
    
    if (_isRedeemMode) {
      themeColor = Colors.orange.shade700;
      appBarTitle = isMl ? 'റിവാർഡ് ക്ലെയിം ചെയ്യുക' : 'Claim Reward Voucher';
    } else if (_isDemoMode) {
      themeColor = Colors.purple.shade700;
      appBarTitle = isMl ? 'ഡെമോ പേയ്‌മെന്റ്' : 'Demo Sandbox Mode';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: Text(appBarTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(24.0),
            sliver: SliverList( 
              delegate: SliverChildListDelegate([
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_serviceType, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Text(
                        _isRedeemMode 
                            ? (isMl ? '0 പോയിന്റുകൾ (സൗജന്യം)' : '0 Points (Free Reward)')
                            : (_isDemoMode ? '₹0.00 (Free Demo)' : '₹${_amount.toStringAsFixed(2)}'),
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: themeColor)
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                    _isRedeemMode 
                        ? (isMl ? 'സ്ഥിരീകരണ അവലോകനം' : 'Confirmation Overview')
                        : (isMl ? 'പേയ്മെന്റ് രീതി തിരഞ്ഞെടുക്കുക' : 'Select Payment Method'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                
                if (_isRedeemMode)
                  _buildMethodTile('redeem_tokens', isMl ? ' പോയിന്റുകൾ കുറയ്ക്കുക' : ' Deduct points & claim voucher instantly', true, themeColor)
                else ...[
                  _buildMethodTile('demo_bypass', _isDemoMode ? ' Simulated Sandbox Flow' : ' UPI (GPay, PhonePe, Paytm)', true, themeColor),
                  if (!_isDemoMode) _buildMethodTile('card', ' Credit / Debit Card', false, themeColor),
                ]
              ]),
            ),
          ),
          
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent, 
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isProcessing ? null : _processTransaction,
                      child: _isProcessing
                          ? SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(color: themeColor, strokeWidth: 2.5),
                            )
                          : Text(
                              _isRedeemMode 
                                  ? (isMl ? 'ക്ലെയിം സ്ഥിരീകരിക്കുക' : 'Confirm & Redeem Reward')
                                  : (_isDemoMode ? 'Bypass & Success Pickup' : '${isMl ? 'പണമടയ്ക്കുക' : 'Pay Now'}   ₹${_amount.toStringAsFixed(2)}'),
                              style: TextStyle(
                                fontSize: 16, 
                                fontWeight: FontWeight.bold, 
                                color: themeColor, 
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodTile(String id, String label, bool isSelected, Color activeColor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isSelected ? activeColor : Colors.grey.shade200, width: isSelected ? 2 : 1),
      ),
      child: ListTile(
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: Icon(isSelected ? Icons.check_circle : Icons.radio_button_unchecked, color: activeColor),
        onTap: () {},
      ),
    );
  }
}