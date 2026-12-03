class DateFormatter {
  static String toBR(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';
    final parts = isoDate.split('T').first.split('-');
    if (parts.length < 3) return isoDate;
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }

  static String toUS(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';
    final parts = isoDate.split('T').first.split('-');
    if (parts.length < 3) return isoDate;
    final m = int.tryParse(parts[1]) ?? parts[1];
    final d = int.tryParse(parts[2]) ?? parts[2];
    return '$m/$d/${parts[0]}';
  }

  static String todayISO() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
