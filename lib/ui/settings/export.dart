import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models.dart';

/// The whole log, one drink per line. Plain numbers and ISO dates, so any
/// spreadsheet reads it whatever its language.
String logToCsv(List<DayLog> history) {
  String two(int n) => n.toString().padLeft(2, '0');
  final out = StringBuffer('date,time,ml,day_goal_ml\r\n');
  for (final day in history) {
    for (final e in day.entries) {
      out.write(
        '${dayKey(day.date)},${two(e.time.hour)}:${two(e.time.minute)},'
        '${e.ml},${day.goalMl}\r\n',
      );
    }
  }
  return out.toString();
}

/// Hands the log to the share sheet as a file.
Future<void> shareLog(List<DayLog> history) async {
  final folder = await getTemporaryDirectory();
  final file = File('${folder.path}/water-log-${dayKey(appNow())}.csv');
  await file.writeAsString(logToCsv(history));
  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path, mimeType: 'text/csv')]),
  );
}
