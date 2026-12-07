import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/worker_app_bar.dart';
import 'report_back_button.dart';
import 'report_follow_up_request.dart';

class ReportFollowUpPage extends StatefulWidget {
  const ReportFollowUpPage({
    super.key,
    required this.request,
    this.sendResponse,
  });

  final ReportFollowUpRequest request;
  final Future<ReportFollowUpResponse> Function(ReportFollowUpResponse)?
  sendResponse;

  @override
  State<ReportFollowUpPage> createState() => _ReportFollowUpPageState();
}

class _ReportFollowUpPageState extends State<ReportFollowUpPage> {
  final _description = TextEditingController();
  final _picker = ImagePicker();
  Uint8List? _photo;
  String? _error;
  bool _picking = false;
  bool _sending = false;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    if (_picking || _sending) return;
    FocusScope.of(context).unfocus();
    setState(() => _picking = true);
    try {
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('촬영하기'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('앨범에서 선택'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
      if (!mounted || source == null) return;
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        requestFullMetadata: false,
      );
      if (!mounted || file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.isEmpty) throw const FormatException();
      setState(() {
        _photo = bytes;
        _error = null;
      });
    } on Exception {
      if (mounted) setState(() => _error = '사진을 불러오지 못했어요. 다시 시도해 주세요.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _submit() async {
    if (_picking || _sending) return;
    final description = _description.text.trim();
    if (_photo == null && description.isEmpty) {
      setState(() => _error = '추가 사진이나 설명을 입력해 주세요.');
      return;
    }
    if (widget.sendResponse != null && description.runes.length > 2000) {
      setState(() => _error = '추가 설명은 2000자까지 입력할 수 있어요.');
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });
    final draft = ReportFollowUpResponse(
      submittedAt: DateTime.now(),
      description: description,
      photo: _photo,
    );
    try {
      final response = await widget.sendResponse?.call(draft) ?? draft;
      if (mounted) Navigator.of(context).pop(response);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = error.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final photo = _photo;
    final secondary = AppTypography.regular.copyWith(
      fontSize: 13,
      color: colors.onSurfaceVariant,
    );

    return PopScope(
      canPop: !_sending,
      child: Scaffold(
        appBar: const WorkerAppBar(),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: ReportBackButton(),
                ),
                Text(
                  '추가 정보 요청',
                  style: AppTypography.bold.copyWith(
                    fontSize: 27,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text('관리자가 제보 내용을 확인하고 있어요.', style: secondary),
                const SizedBox(height: 20),
                Container(
                  constraints: const BoxConstraints(minHeight: 102),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.paleBlue,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '관리자 요청',
                        style: AppTypography.bold.copyWith(
                          fontSize: 14,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.request.message,
                        style: secondary.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Material(
                  color: AppTheme.paleBlue,
                  borderRadius: BorderRadius.circular(15),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _picking || _sending ? null : _pickPhoto,
                    child: SizedBox(
                      height: 126,
                      child: photo == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 30,
                                  height: 23,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: colors.primary),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    '◇',
                                    style: AppTypography.bold.copyWith(
                                      fontSize: 15,
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '추가 사진 선택',
                                  style: AppTypography.bold.copyWith(
                                    fontSize: 12,
                                    color: const Color(0xFF1B64DA),
                                  ),
                                ),
                              ],
                            )
                          : Image.memory(
                              photo,
                              fit: BoxFit.contain,
                              semanticLabel: '추가 사진 미리보기',
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: '추가 설명',
                  labelAbove: true,
                  labelStyle: AppTypography.bold.copyWith(
                    fontSize: 13,
                    color: const Color(0xFF333D4B),
                  ),
                  compact: true,
                  hintText: '추가로 확인한 내용을 입력하세요',
                  controller: _description,
                ),
                if (_error case final error?) ...[
                  const SizedBox(height: 8),
                  Text(error, style: secondary.copyWith(color: colors.error)),
                ],
                const SizedBox(height: 20),
                AppButton(
                  label: '추가 정보 보내기',
                  onPressed: _picking ? null : _submit,
                  isLoading: _sending,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
