// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'WasteWise';

  @override
  String get homeTitle => 'Waste Collection';

  @override
  String get nextCollection => 'Next Collection';

  @override
  String get requestCollection => 'Request\nCollection';

  @override
  String get reportIssue => 'Report\nIssue';

  @override
  String get requestTitle => 'Request Collection';

  @override
  String get selectType => 'Select collection type';

  @override
  String get scheduledTitle => 'Scheduled Collection';

  @override
  String get scheduledSubtitle => 'Weekly schedule — ₹40';

  @override
  String get onDemandTitle => 'On-demand Collection';

  @override
  String get onDemandSubtitle => 'Today / tomorrow — ₹90';

  @override
  String get totalAmount => 'Total amount';

  @override
  String get submitRequest => 'Submit Request';

  @override
  String get requestSuccess => 'Request received!';

  @override
  String get requestSuccessMsg => 'Your collection request has been registered.';

  @override
  String get reportTitle => 'Report Issue';

  @override
  String get selectIssue => 'Select issue';

  @override
  String get missedPickup => 'Missed pickup';

  @override
  String get latePickup => 'Late pickup';

  @override
  String get workerIssue => 'Worker issue';

  @override
  String get other => 'Other';

  @override
  String get description => 'Description';

  @override
  String get descHint => 'Describe what happened...';

  @override
  String get submitReport => 'Submit Report';

  @override
  String get reportSuccess => 'Complaint filed!';

  @override
  String get reportSuccessMsg => 'Your complaint has been registered. We will contact you.';

  @override
  String get goBack => 'Go back';

  @override
  String get language => 'Language';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get availableSlots => 'Available slots';

  @override
  String get selectedDate => 'Selected date';

  @override
  String get confirmBooking => 'Confirm Booking';

  @override
  String get noSlotsAvailable => 'No slots available';

  @override
  String get morning => 'Morning';

  @override
  String get afternoon => 'Afternoon';
}
