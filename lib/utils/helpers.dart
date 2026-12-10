import '../services/api_client.dart';

class Helpers {
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// "12 Des 2026"
  static String formatDate(DateTime? date) {
    if (date == null) return '-';
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  /// Relative for recent dates ("Hari ini", "3 hari lalu"), absolute after that.
  static String timeAgo(DateTime? date, {DateTime? now}) {
    if (date == null) return '';
    final diff = (now ?? DateTime.now()).difference(date);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours < 1) return '${diff.inMinutes} menit lalu';
    if (diff.inDays < 1) return '${diff.inHours} jam lalu';
    if (diff.inDays == 1) return 'Kemarin';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return formatDate(date);
  }

  static bool isValidEmail(String email) => RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  ).hasMatch(email);

  /// User-facing text for any thrown error.
  static String errorText(Object error) {
    if (error is ApiException) return error.displayMessage;
    return 'Terjadi kesalahan. Coba lagi.';
  }
}
