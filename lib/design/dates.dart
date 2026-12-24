import 'package:intl/intl.dart';

/// The app's date formats, so every screen writes a date the same way.

/// 4 Dec 2026
final fmtDate = DateFormat('d MMM yyyy');

/// 4 Dec
final fmtDayMonth = DateFormat('d MMM');

/// Fri 4 Dec 2026
final fmtLongDate = DateFormat('EEE d MMM yyyy');

/// Dec 2026
final fmtMonthYear = DateFormat('MMM yyyy');
