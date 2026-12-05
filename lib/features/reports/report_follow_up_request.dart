class ReportFollowUpRequest {
  const ReportFollowUpRequest({
    required this.message,
    required this.requestedAt,
  });

  final String message;
  final DateTime requestedAt;
}
