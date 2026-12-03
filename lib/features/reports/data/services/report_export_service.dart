import 'dart:io';
import 'package:excel/excel.dart' as xl;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import 'package:app_mestre_pro/core/utils/currency_formatter.dart';
import 'package:app_mestre_pro/core/utils/date_formatter.dart';
import 'package:app_mestre_pro/shared/enums/attendance_type.dart';
import 'package:app_mestre_pro/features/attendance/domain/models/attendance.dart';
import 'package:app_mestre_pro/features/projects/domain/models/project.dart';
import 'package:app_mestre_pro/features/settings/domain/models/custom_field_definition.dart';
import 'package:app_mestre_pro/features/settings/domain/models/custom_field_value.dart';
import 'package:app_mestre_pro/features/workers/domain/models/worker.dart';

class ReportExportService {
  static bool _inProjectRange(Project project, String dateStr) {
    if (project.startDate.isNotEmpty && dateStr.compareTo(project.startDate) < 0) {
      return false;
    }
    if (project.endDate != null &&
        project.endDate!.isNotEmpty &&
        dateStr.compareTo(project.endDate!) > 0) {
      return false;
    }
    return true;
  }

  /// Gera e compartilha o Relatório Financeiro em PDF
  static Future<void> exportFinancialPDF({
    required Project project,
    required List<Worker> workers,
    required List<Attendance> attendance,
    required List<CustomFieldDefinition> definitions,
    required List<CustomFieldValue> fieldValues,
    required List<String> selectedFieldIds,
  }) async {
    final pdf = pw.Document();

    final selectedDefs = definitions
        .where((d) => selectedFieldIds.contains(d.id))
        .toList();

    final headers = [
      'Nome',
      'Cargo',
      'Diária',
      'Int.',
      'Meia',
      'Falta',
      'Total',
      ...selectedDefs.map((d) => d.label),
    ];

    double grandTotal = 0;

    final rows = workers.map((w) {
      final workerAtt = attendance
          .where((a) =>
              a.workerId == w.id &&
              a.projectId == project.id &&
              _inProjectRange(project, a.date))
          .toList();

      final fullDays = workerAtt.where((a) => a.type == AttendanceType.full.value).length;
      final halfDays = workerAtt.where((a) => a.type == AttendanceType.half.value).length;
      final absences = workerAtt.where((a) => a.type == AttendanceType.absent.value).length;
      final totalValue = workerAtt.fold<double>(0, (sum, a) => sum + a.valueEarned);

      grandTotal += totalValue;

      final customCols = selectedDefs.map((def) {
        final val = fieldValues.firstWhere(
          (v) => v.entityId == w.id && v.fieldId == def.id,
          orElse: () => CustomFieldValue(
            id: '',
            fieldId: def.id,
            entityId: w.id,
            value: '-',
            createdAt: DateTime.now(),
          ),
        );
        return val.value.isNotEmpty ? val.value : '-';
      }).toList();

      return [
        w.name,
        w.role,
        CurrencyFormatter.formatCompact(w.baseValue),
        fullDays.toString(),
        halfDays.toString(),
        absences.toString(),
        CurrencyFormatter.formatCompact(totalValue),
        ...customCols,
      ];
    }).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Text(
            'MestrePro - Relatório de Obra',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          pw.Text('Obra: ${project.name}', style: const pw.TextStyle(fontSize: 10)),
          pw.Text('Local: ${project.location}', style: const pw.TextStyle(fontSize: 10)),
          pw.Text('Data: ${DateFormatter.toBR(DateFormatter.todayISO())}',
              style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: headers,
            data: rows,
            headerStyle: pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF1E293B)),
            cellStyle: const pw.TextStyle(fontSize: 7),
            cellAlignment: pw.Alignment.centerLeft,
            headerAlignment: pw.Alignment.centerLeft,
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          ),
          pw.SizedBox(height: 16),
          pw.Container(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'TOTAL GERAL: ${CurrencyFormatter.format(grandTotal)}',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    final bytes = await pdf.save();
    final tempDir = await getTemporaryDirectory();
    final fileName =
        'Relatorio_Financeiro_${_sanitize(project.name)}_${DateFormatter.todayISO()}.pdf';
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(bytes);

    await Share.shareXFiles([XFile(file.path)], text: 'Relatório Financeiro — ${project.name}');
  }

  /// Gera e compartilha a Planilha Financeira em Excel
  static Future<void> exportFinancialExcel({
    required Project project,
    required List<Worker> workers,
    required List<Attendance> attendance,
    required List<CustomFieldDefinition> definitions,
    required List<CustomFieldValue> fieldValues,
    required List<String> selectedFieldIds,
  }) async {
    final excel = xl.Excel.createExcel();
    const sheetName = 'Relatório de Pagamentos';
    excel.rename('Sheet1', sheetName);
    final sheet = excel[sheetName];

    final selectedDefs = definitions
        .where((d) => selectedFieldIds.contains(d.id))
        .toList();

    final headers = [
      'Nome',
      'Cargo',
      'Valor Diária',
      'Dias Inteiros',
      'Meias Diárias',
      'Faltas',
      'Total a Receber',
      ...selectedDefs.map((d) => d.label),
    ];

    sheet.appendRow(headers.map((h) => xl.TextCellValue(h)).toList());

    for (final w in workers) {
      final workerAtt = attendance
          .where((a) =>
              a.workerId == w.id &&
              a.projectId == project.id &&
              _inProjectRange(project, a.date))
          .toList();

      final fullDays = workerAtt.where((a) => a.type == AttendanceType.full.value).length;
      final halfDays = workerAtt.where((a) => a.type == AttendanceType.half.value).length;
      final absences = workerAtt.where((a) => a.type == AttendanceType.absent.value).length;
      final totalValue = workerAtt.fold<double>(0, (sum, a) => sum + a.valueEarned);

      final customCols = selectedDefs.map((def) {
        final val = fieldValues.firstWhere(
          (v) => v.entityId == w.id && v.fieldId == def.id,
          orElse: () => CustomFieldValue(
            id: '',
            fieldId: def.id,
            entityId: w.id,
            value: '-',
            createdAt: DateTime.now(),
          ),
        );
        return val.value.isNotEmpty ? val.value : '-';
      }).toList();

      final row = <xl.CellValue>[
        xl.TextCellValue(w.name),
        xl.TextCellValue(w.role),
        xl.DoubleCellValue(w.baseValue),
        xl.IntCellValue(fullDays),
        xl.IntCellValue(halfDays),
        xl.IntCellValue(absences),
        xl.DoubleCellValue(totalValue),
        ...customCols.map((c) => xl.TextCellValue(c)),
      ];

      sheet.appendRow(row);
    }

    final bytes = excel.save();
    if (bytes != null) {
      final tempDir = await getTemporaryDirectory();
      final fileName =
          'Pagamentos_${_sanitize(project.name)}_${DateFormatter.todayISO()}.xlsx';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(bytes);

      await Share.shareXFiles([XFile(file.path)], text: 'Pagamentos — ${project.name}');
    }
  }

  /// Gera e compartilha a Lista de Frequência em PDF Landscape A4
  static Future<void> exportFrequencyPDF({
    required Project project,
    required List<Worker> workers,
    required List<Attendance> attendance,
    required int month, // 0..11
    required int year,
    required bool isFilled,
  }) async {
    final pdf = pw.Document();

    final daysInMonth = DateTime(year, month + 2, 0).day;
    final monthNames = [
      'JANEIRO',
      'FEVEREIRO',
      'MARÇO',
      'ABRIL',
      'MAIO',
      'JUNHO',
      'JULHO',
      'AGOSTO',
      'SETEMBRO',
      'OUTUBRO',
      'NOVEMBRO',
      'DEZEMBRO',
    ];
    final monthLabel = monthNames[month.clamp(0, 11)];

    final columns = ['Nº', 'Nome do Trabalhador', 'Cargo', 'Valor'];
    for (int i = 1; i <= daysInMonth; i++) {
      columns.add(i.toString());
    }

    // Agrupar operários por cargo
    final roleGroups = <String, List<Worker>>{};
    for (final w in workers) {
      final key = w.role.isNotEmpty ? w.role : 'SEM CARGO';
      roleGroups.putIfAbsent(key, () => []).add(w);
    }

    final sortedRoles = roleGroups.keys.toList()..sort();

    final tableRows = <List<String>>[];
    int globalIndex = 1;

    for (final role in sortedRoles) {
      final groupWorkers = roleGroups[role]!
        ..sort((a, b) => a.name.compareTo(b.name));

      // Linha de cabeçalho do grupo/cargo
      tableRows.add([role.toUpperCase(), ...List.filled(columns.length - 1, '')]);

      for (final w in groupWorkers) {
        final row = <String>[
          globalIndex.toString(),
          w.name,
          w.role,
          CurrencyFormatter.formatCompact(w.baseValue),
        ];
        globalIndex++;

        for (int day = 1; day <= daysInMonth; day++) {
          if (!isFilled) {
            row.add('');
            continue;
          }
          final dateStr =
              '$year-${(month + 1).toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
          final record = attendance.firstWhere(
            (a) =>
                a.workerId == w.id &&
                a.projectId == project.id &&
                a.date == dateStr,
            orElse: () => Attendance(
              id: '',
              workerId: '',
              projectId: '',
              date: '',
              type: '',
              valueEarned: 0,
              createdAt: DateTime.now(),
            ),
          );

          if (record.type == AttendanceType.full.value) {
            row.add('X');
          } else if (record.type == AttendanceType.half.value) {
            row.add('½');
          } else {
            row.add('');
          }
        }
        tableRows.add(row);
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Center(
            child: pw.Text(
              project.name.toUpperCase(),
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Center(
            child: pw.Text(
              'LISTA DE FREQUÊNCIA DOS TRABALHADORES',
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Center(
            child: pw.Text(
              'MÊS DE REFERÊNCIA: $monthLabel / $year',
              style: const pw.TextStyle(fontSize: 9),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Divider(thickness: 0.5),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: columns,
            data: tableRows,
            headerStyle: pw.TextStyle(
              fontSize: 6,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF1E293B)),
            cellStyle: const pw.TextStyle(fontSize: 5.5),
            cellAlignment: pw.Alignment.center,
            cellAlignments: {
              0: pw.Alignment.center,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.centerLeft,
              3: pw.Alignment.center,
            },
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          ),
        ],
      ),
    );

    final bytes = await pdf.save();
    final tempDir = await getTemporaryDirectory();
    final fileName =
        'Frequencia_${_sanitize(project.name)}_${monthLabel}_$year.pdf';
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(bytes);

    await Share.shareXFiles([XFile(file.path)], text: 'Lista de Frequência — ${project.name}');
  }

  static String _sanitize(String name) {
    return name.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_').toLowerCase();
  }
}
