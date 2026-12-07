import 'dart:typed_data';

import '../../core/network/api_client.dart';
import 'report_photo_api.dart';
import 'submitted_report.dart';

/// One submission draft. Retains an uploaded file across retries of that draft.
class ReportSubmitApi {
  ReportSubmitApi(this._client) : _photos = ReportPhotoApi(_client);

  final ApiClient _client;
  final ReportPhotoApi _photos;
  Uint8List? _uploadedPhoto;
  int? _uploadedFileId;

  Future<SubmittedReport> submit(SubmittedReport draft) async {
    if (!identical(_uploadedPhoto, draft.photo)) {
      _uploadedFileId = await _photos.upload(draft.photo);
      _uploadedPhoto = draft.photo;
    }

    final response = await _client.postJson(
      ['reports'],
      {
        'file_ids': [_uploadedFileId!],
        'location': draft.location,
        'equipment': draft.equipment.isEmpty ? null : draft.equipment,
        'description': draft.description,
      },
    );
    if (response case {'id': final String id, 'created_at': final String at}
        when id.trim().isNotEmpty) {
      final receivedAt = DateTime.tryParse(at);
      if (receivedAt != null) {
        return SubmittedReport(
          number: id,
          receivedAt: receivedAt,
          photo: draft.photo,
          location: draft.location,
          equipment: draft.equipment,
          description: draft.description,
        );
      }
    }
    throw const ApiException('서버에서 발급한 접수 정보를 확인할 수 없어요.');
  }
}
