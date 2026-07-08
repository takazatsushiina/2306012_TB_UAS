import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _fullFormat =
      DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
  static final DateFormat _dateOnly = DateFormat('dd MMM yyyy', 'id_ID');
  static final DateFormat _relative = DateFormat('dd/MM/yyyy', 'id_ID');

  /// Format ISO 8601 UTC ke format Indonesia lengkap (dd MMM yyyy, HH:mm)
  static String formatFull(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '-';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      return _fullFormat.format(dt);
    } catch (_) {
      return isoDate;
    }
  }

  /// Format tanggal saja (dd MMM yyyy)
  static String formatDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '-';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      return _dateOnly.format(dt);
    } catch (_) {
      return isoDate;
    }
  }

  /// Format singkat (dd/MM/yyyy)
  static String formatShort(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '-';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      return _relative.format(dt);
    } catch (_) {
      return isoDate;
    }
  }

  /// Time ago dari ISO date
  static String timeAgo(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '-';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);

      if (diff.inDays > 30) return formatDate(isoDate);
      if (diff.inDays > 0) return '${diff.inDays} hari lalu';
      if (diff.inHours > 0) return '${diff.inHours} jam lalu';
      if (diff.inMinutes > 0) return '${diff.inMinutes} menit lalu';
      return 'Baru saja';
    } catch (_) {
      return isoDate;
    }
  }
}
