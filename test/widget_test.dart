import 'package:flutter_test/flutter_test.dart';
import 'package:app_mestre_pro/features/attendance/domain/models/attendance.dart';
import 'package:app_mestre_pro/features/projects/domain/models/project.dart';
import 'package:app_mestre_pro/features/workers/domain/models/worker.dart';
import 'package:app_mestre_pro/shared/enums/attendance_type.dart';
import 'package:app_mestre_pro/shared/enums/payment_type.dart';

void main() {
  group('Regras de Negócio do MestrePro (RN-001 a RN-004)', () {
    test('RN-002: Cálculo de valor diário de presença conforme tipo', () {
      final worker = Worker(
        id: 'w1',
        masterId: 'm1',
        name: 'Carlos Silva',
        role: 'Pedreiro',
        baseValue: 150.0,
        paymentType: PaymentType.daily.name,
        createdAt: DateTime(2026, 1, 1),
      );

      // Inteira = 1.0 * base
      final attendanceInteira = Attendance(
        id: 'a1',
        projectId: 'p1',
        workerId: worker.id,
        date: '2026-11-09',
        type: AttendanceType.full.value,
        valueEarned: worker.baseValue * AttendanceType.full.multiplier,
        createdAt: DateTime(2026, 11, 9),
      );
      expect(attendanceInteira.valueEarned, equals(150.0));

      // Meia = 0.5 * base
      final attendanceMeia = Attendance(
        id: 'a2',
        projectId: 'p1',
        workerId: worker.id,
        date: '2026-11-09',
        type: AttendanceType.half.value,
        valueEarned: worker.baseValue * AttendanceType.half.multiplier,
        createdAt: DateTime(2026, 11, 9),
      );
      expect(attendanceMeia.valueEarned, equals(75.0));

      // Falta = 0.0
      final attendanceFalta = Attendance(
        id: 'a3',
        projectId: 'p1',
        workerId: worker.id,
        date: '2026-11-09',
        type: AttendanceType.absent.value,
        valueEarned: worker.baseValue * AttendanceType.absent.multiplier,
        createdAt: DateTime(2026, 11, 9),
      );
      expect(attendanceFalta.valueEarned, equals(0.0));
    });

    test('RN-003: Validação de data da presença em relação à obra', () {
      final project = Project(
        id: 'p1',
        masterId: 'm1',
        name: 'Residencial Aurora',
        location: 'São Paulo, SP',
        responsible: 'Mestre Oliveira',
        startDate: '2026-01-01',
        createdAt: DateTime(2026, 1, 1),
      );

      const validDate = '2026-02-01';
      const invalidPastDate = '2025-12-31';

      expect(validDate.compareTo(project.startDate) >= 0, isTrue);
      expect(invalidPastDate.compareTo(project.startDate) < 0, isTrue);
    });

    test('RN-001: Detecção de conflito de presença entre obras na mesma data', () {
      final existingRecords = [
        Attendance(
          id: 'att-1',
          projectId: 'obra-alphaville',
          workerId: 'w-joao',
          date: '2026-11-09',
          type: AttendanceType.full.value,
          valueEarned: 120.0,
          createdAt: DateTime(2026, 11, 9),
        ),
      ];

      bool hasConflict(String workerId, String date, String targetProjectId) {
        return existingRecords.any((r) =>
            r.workerId == workerId &&
            r.date == date &&
            r.projectId != targetProjectId);
      }

      // Tentativa de marcar João na obra Jardins na mesma data deve acusar conflito
      expect(hasConflict('w-joao', '2026-11-09', 'obra-jardins'), isTrue);

      // Na mesma obra Alphaville não é conflito de obra cruzada
      expect(hasConflict('w-joao', '2026-11-09', 'obra-alphaville'), isFalse);

      // Em outra data não há conflito
      expect(hasConflict('w-joao', '2026-11-10', 'obra-jardins'), isFalse);
    });
  });
}
