import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Handles real resident auth context
import '../../l10n/app_localizations.dart';
import '../../core/language_toggle.dart';

class RequestScreen extends StatefulWidget {
  const RequestScreen({super.key});

  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  String _selectedType = 'scheduled'; 
  final bool _submitted = false;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String? _selectedSlot;

  final List<DateTime> _unavailableDates = [
    DateTime.now().add(const Duration(days: 2)),
    DateTime.now().add(const Duration(days: 5)),
    DateTime.now().add(const Duration(days: 8)),
  ];

  final List<String> _morningSlots = ['8:00 AM', '9:00 AM', '10:00 AM'];
  final List<String> _afternoonSlots = ['2:00 PM', '3:00 PM', '4:00 PM'];

  bool _isUnavailable(DateTime day) {
    return _unavailableDates.any((d) =>
        d.year == day.year && d.month == day.month && d.day == day.day);
  }

  void _navigateToPayment() {
    if (_selectedDay == null || _selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a date and time slot')));
      return;
    }

    // Retrieve active logged-in resident info
    final User? currentUser = FirebaseAuth.instance.currentUser;

    double finalAmount = 0.0;
    String readableServiceType = '';

    if (_selectedType == 'scheduled') {
      finalAmount = 40.0;
      readableServiceType = 'Scheduled Waste Collection';
    } else if (_selectedType == 'ondemand') {
      finalAmount = 90.0;
      readableServiceType = 'On-Demand Express Collection';
    } else {
      finalAmount = 0.0;
      readableServiceType = 'Demo Request (Bypass Mode)';
    }

    if (!mounted) return;

    context.push(
      '/payment',
      extra: {
        'amount': finalAmount,
        'serviceType': readableServiceType,
        'isDemoMode': _selectedType == 'demo', 
        'targetCollection': 'pickup_requests', // Explicitly routes to your active Firestore collection
        'metaData': {
          // FIXED: Flattened layout to write root parameters directly matching your Firestore schema fields
          'residentId': currentUser?.uid ?? 'test_user_001',
          'type': _selectedType,
          'status': 'pending',
          'ward': 'Ward 5, Thrissur',
          'amount': finalAmount,
          'timeSlot': _selectedSlot,
          'createdAt': DateTime.now().toIso8601String(),
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isMl = Localizations.localeOf(context).languageCode == 'ml';

    if (l == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFF1565C0))),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.requestTitle ?? 'Waste Collection'),
        backgroundColor: const Color(0xFF1565C0),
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
        actions: const [
          Padding(padding: EdgeInsets.only(right: 12), child: LanguageToggle()),
        ],
      ),
      body: _submitted ? _successView(l) : _formView(l, isMl),
    );
  }

  Widget _successView(AppLocalizations l) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 80),
          const SizedBox(height: 20),
          Text(l.requestSuccess ?? 'Success!', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (_selectedDay != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFFF1F8E9), borderRadius: BorderRadius.circular(12)),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(l.selectedDate ?? 'Selected Date', style: const TextStyle(color: Colors.grey)),
                  Text('${_selectedDay!.day}/${_selectedDay!.month}/${_selectedDay!.year}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ]),
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Time', style: TextStyle(color: Colors.grey)),
                  Text(_selectedSlot ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                ]),
              ]),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            l.requestSuccessMsg ?? 'Your request has been filed successfully.', 
            textAlign: TextAlign.center, 
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
            child: Text(l.goBack ?? 'Go Back'),
          ),
        ]),
      ),
    );
  }

  Widget _formView(AppLocalizations l, bool isMl) {
    String scheduledLabel = 'Scheduled';
    try { if (l.scheduledTitle.trim().isNotEmpty) scheduledLabel = l.scheduledTitle.split(' ').first; } catch (_) {}

    String onDemandLabel = 'On-Demand';
    try { if (l.onDemandTitle.trim().isNotEmpty) onDemandLabel = l.onDemandTitle.split(' ').first; } catch (_) {}

    String confirmButtonText = 'Confirm Booking';
    if (l.confirmBooking.isNotEmpty) confirmButtonText = l.confirmBooking;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.selectType ?? 'Select Service Type', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: _TypeChip(
              label: scheduledLabel,
              price: '₹40',
              selected: _selectedType == 'scheduled',
              onTap: () => setState(() => _selectedType = 'scheduled'),
              color: const Color(0xFF1565C0),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TypeChip(
              label: onDemandLabel,
              price: '₹90',
              selected: _selectedType == 'ondemand',
              onTap: () => setState(() => _selectedType = 'ondemand'),
              color: const Color(0xFFE65100),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TypeChip(
              label: isMl ? 'ഡെമോ' : 'Demo Mode',
              price: '₹0 (Free)',
              selected: _selectedType == 'demo',
              onTap: () => setState(() => _selectedType = 'demo'),
              color: Colors.purple.shade700,
            ),
          ),
        ]),

        const SizedBox(height: 24),

        Text(l.pickDate ?? 'Pick a Date', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
          child: TableCalendar(
            firstDay: DateTime.now(),
            lastDay: DateTime.now().add(const Duration(days: 30)),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selected, focused) {
              if (!_isUnavailable(selected)) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                  _selectedSlot = null;
                });
              }
            },
            enabledDayPredicate: (day) => !_isUnavailable(day) && day.weekday != DateTime.sunday,
            calendarStyle: CalendarStyle(
              selectedDecoration: const BoxDecoration(color: Color(0xFF1565C0), shape: BoxShape.circle),
              todayDecoration: BoxDecoration(color: const Color(0xFF1565C0).withValues(alpha: 0.3), shape: BoxShape.circle),
              disabledTextStyle: const TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough),
              weekendTextStyle: const TextStyle(color: Colors.red),
            ),
            headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true, titleTextStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            locale: isMl ? 'ml_IN' : 'en_US',
          ),
        ),

        if (_selectedDay != null) ...[
          const SizedBox(height: 24),
          Text(l.availableSlots ?? 'Available Slots', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(l.morning ?? 'Morning', style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: _morningSlots.map((slot) => _SlotChip(slot: slot, selected: _selectedSlot == slot, onTap: () => setState(() => _selectedSlot = slot))).toList(),
          ),
          const SizedBox(height: 12),
          Text(l.afternoon ?? 'Afternoon', style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: _afternoonSlots.map((slot) => _SlotChip(slot: slot, selected: _selectedSlot == slot, onTap: () => setState(() => _selectedSlot = slot))).toList(),
          ),
        ],

        const SizedBox(height: 24),

        if (_selectedDay != null && _selectedSlot != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F8E9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF2E7D32).withValues(alpha: 0.3)),
            ),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(l.selectedDate ?? 'Selected Date', style: const TextStyle(color: Colors.grey)),
                Text('${_selectedDay!.day}/${_selectedDay!.month}/${_selectedDay!.year}', style: const TextStyle(fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(l.totalAmount ?? 'Total Amount', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  _selectedType == 'demo' ? '₹0.00' : '₹${_selectedType == 'scheduled' ? 40 : 90}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _selectedType == 'demo' ? Colors.purple : const Color(0xFF2E7D32)),
                ),
              ]),
            ]),
          ),

        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: (_selectedDay == null || _selectedSlot == null) ? null : _navigateToPayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: _selectedType == 'demo' ? Colors.purple.shade700 : const Color(0xFF1565C0),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              disabledBackgroundColor: Colors.grey.shade300,
            ),
            child: Text(
              _selectedType == 'demo' ? 'Confirm & Process Instant Demo' : '$confirmButtonText & Pay',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label, price;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  const _TypeChip({
    required this.label, 
    required this.price, 
    required this.selected, 
    required this.onTap, 
    required this.color
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? color : Colors.grey.shade300, width: 1.5),
        ),
        child: Column(children: [
          Text(
            label,
            textAlign: TextAlign.center, 
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              fontSize: 13, 
              color: selected ? Colors.white : Colors.black87
            ),
          ),
          const SizedBox(height: 4),
          Text(
            price, 
            style: TextStyle(color: selected ? Colors.white70 : Colors.grey, fontSize: 11)
          ),
        ]),
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  final String slot;
  final bool selected;
  final VoidCallback onTap;

  const _SlotChip({
    required this.slot, 
    required this.selected, 
    required this.onTap
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1565C0) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: selected ? const Color(0xFF1565C0) : Colors.grey.shade300),
        ),
        child: Text(
          slot, 
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87, 
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}