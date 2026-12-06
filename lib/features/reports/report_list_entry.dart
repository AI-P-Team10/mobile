import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

enum ReportListStatus {
  unreviewed('미확인', Color(0xFF1B64DA), AppTheme.paleBlue),
  reviewing('검토 중', Color(0xFFA65E17), Color(0xFFFFF4E6)),
  inProgress('처리 중', Color(0xFFA65E17), Color(0xFFFFF4E6)),
  completed('완료', Color(0xFF087E64), Color(0xFFE8F8F3));

  const ReportListStatus(this.label, this.foreground, this.background);

  static ReportListStatus? fromApi(String status) => switch (status) {
    'unreviewed' => unreviewed,
    'reviewing' => reviewing,
    'in_progress' => inProgress,
    'done' => completed,
    _ => null,
  };

  static const groups = [unreviewed, inProgress, completed];

  ReportListStatus get group => this == reviewing ? inProgress : this;

  final String label;
  final Color foreground;
  final Color background;
}

class ReportListEntry {
  const ReportListEntry({
    required this.number,
    required this.title,
    required this.location,
    required this.receivedAt,
    required this.status,
    this.hasPendingRequest = false,
  });

  final String number;
  final String title;
  final String location;
  final DateTime receivedAt;
  final ReportListStatus status;
  final bool hasPendingRequest;

  String get locationAndTime {
    final timestamp = formatReportTimestamp(receivedAt);
    return '$location · ${timestamp.date} ${timestamp.time}';
  }
}

({String date, String time}) formatReportTimestamp(DateTime receivedAt) {
  final received = receivedAt.toLocal();
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return (
    date: '${twoDigits(received.month)}.${twoDigits(received.day)}',
    time: '${twoDigits(received.hour)}:${twoDigits(received.minute)}',
  );
}
