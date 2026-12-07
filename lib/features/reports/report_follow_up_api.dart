import 'dart:typed_data';

import '../../core/network/api_client.dart';
import 'report_follow_up_request.dart';
import 'report_photo_api.dart';

class ReportFollowUpApi {
  ReportFollowUpApi(this._client, this.requestId)
    : _photos = ReportPhotoApi(_client);

  final ApiClient _client;
  final ReportPhotoApi _photos;
  final int requestId;
  Uint8List? _uploadedPhoto;
  int? _fileId;

  List<String> get _path => ['info-requests', '$requestId'];

  Future<ReportFollowUpRequest> fetchOpenRequest(String reportId) async {
    final response = await _client.getJson(_path);
    if (response
        case {
          'id': final int id,
          'report_id': final String report,
          'status': final String status,
          'message': final String message,
          'created_at': final String at,
        }
        when id == requestId && report == reportId) {
      if (status == 'answered') {
        throw const ApiException('이미 답변한 요청이에요.', statusCode: 409);
      }
      final date = DateTime.tryParse(at);
      if (status == 'open' && date != null) {
        return ReportFollowUpRequest(message: message, requestedAt: date);
      }
    }
    throw const ApiException('추가 정보 요청을 읽을 수 없어요.');
  }

  Future<ReportFollowUpResponse> submit(ReportFollowUpResponse draft) async {
    final photo = draft.photo;
    if (photo != null && !identical(photo, _uploadedPhoto)) {
      _fileId = await _photos.upload(photo);
      _uploadedPhoto = photo;
    }

    final response = await _client.postJson(
      [..._path, 'responses'],
      {
        if (photo != null) 'file_ids': [_fileId!],
        if (draft.description.isNotEmpty) 'description': draft.description,
      },
    );
    if (response
        case {'info_request_id': final int id, 'created_at': final String at}
        when id == requestId) {
      final date = DateTime.tryParse(at);
      if (date != null) {
        return ReportFollowUpResponse(
          submittedAt: date,
          description: draft.description,
          photo: photo,
        );
      }
    }
    throw const ApiException('추가 정보 제출 결과를 읽을 수 없어요.');
  }
}
