import 'dart:typed_data';

class SubmittedReport {
  const SubmittedReport({
    required this.number,
    required this.receivedAt,
    required this.photo,
    required this.location,
    required this.equipment,
    required this.description,
  });

  final String number;
  final DateTime receivedAt;
  final Uint8List photo;
  final String location;
  final String equipment;
  final String description;

  String get locationAndEquipment =>
      equipment.isEmpty ? location : '$location / $equipment';
}
