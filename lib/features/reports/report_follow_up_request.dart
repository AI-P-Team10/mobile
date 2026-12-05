import 'dart:typed_data';

class ReportFollowUpRequest {
  const ReportFollowUpRequest({
    required this.message,
    required this.requestedAt,
  });

  final String message;
  final DateTime requestedAt;
}

class ReportFollowUpResponse {
  const ReportFollowUpResponse({
    required this.submittedAt,
    required this.description,
    this.photo,
  });

  final DateTime submittedAt;
  final String description;
  final Uint8List? photo;
}
