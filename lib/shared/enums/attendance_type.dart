enum AttendanceType {
  full('INTEIRA'),
  half('MEIA'),
  absent('FALTA');

  const AttendanceType(this.value);
  final String value;

  static AttendanceType fromString(String value) {
    return AttendanceType.values.firstWhere(
      (t) => t.value.toUpperCase() == value.toUpperCase(),
      orElse: () => AttendanceType.absent,
    );
  }

  double get multiplier {
    switch (this) {
      case AttendanceType.full:
        return 1.0;
      case AttendanceType.half:
        return 0.5;
      case AttendanceType.absent:
        return 0.0;
    }
  }

  String get label {
    switch (this) {
      case AttendanceType.full:
        return 'Inteira';
      case AttendanceType.half:
        return 'Meia';
      case AttendanceType.absent:
        return 'Falta';
    }
  }
}
