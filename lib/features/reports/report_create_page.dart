import 'dart:typed_data';

import '../../core/theme/app_typography.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/widgets/worker_app_bar.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';

import 'report_review_page.dart';
import 'submitted_report.dart';

class ReportCreatePage extends StatefulWidget {
  const ReportCreatePage({
    super.key,
    required this.onSubmitted,
    this.sendReport,
  });

  final ValueChanged<SubmittedReport> onSubmitted;
  final Future<SubmittedReport> Function(SubmittedReport)? sendReport;

  @override
  State<ReportCreatePage> createState() => _ReportCreatePageState();
}

class _ReportCreatePageState extends State<ReportCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _location = TextEditingController();
  final _equipment = TextEditingController();
  final _description = TextEditingController();
  Uint8List? _photo;
  bool _isReviewing = false;
  bool _isPicking = false;
  String? _photoError;

  Future<void> _pickPhoto(ImageSource source) async {
    if (_isPicking) return;
    FocusScope.of(context).unfocus();
    setState(() => _isPicking = true);

    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        requestFullMetadata: false,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.isEmpty) throw const FormatException();
      setState(() {
        _photo = bytes;
        _photoError = null;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _photoError = source == ImageSource.camera
            ? '카메라를 사용할 수 없어요. 권한을 확인하거나 사진을 선택해 주세요.'
            : '사진을 불러오지 못했어요. 다시 선택해 주세요.';
      });
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  Future<void> _checkDraft() async {
    if (_isPicking || _isReviewing) return;
    FocusScope.of(context).unfocus();
    final photo = _photo;
    setState(() => _photoError = photo == null ? '사진을 첨부해 주세요.' : null);
    final fieldsValid = _formKey.currentState!.validate();
    if (photo == null || !fieldsValid) return;

    _isReviewing = true;
    final destination = await Navigator.of(context).push<ReportDestination>(
      MaterialPageRoute(
        builder: (_) => ReportReviewPage(
          photo: photo,
          location: _location.text.trim(),
          equipment: _equipment.text.trim(),
          description: _description.text.trim(),
          onSubmitted: widget.onSubmitted,
          sendReport: widget.sendReport,
        ),
      ),
    );
    if (!mounted) return;
    _isReviewing = false;
    if (destination != null) Navigator.of(context).pop(destination);
  }

  @override
  void dispose() {
    _location.dispose();
    _equipment.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const blue = Color(0xFF1B64DA);
    const paleBlue = AppTheme.paleBlue;
    final photo = _photo;
    final labelStyle = AppTypography.bold.copyWith(fontSize: 13);
    return Scaffold(
      appBar: const WorkerAppBar(),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 3),
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: SvgPicture.asset(
                      'assets/images/report_back.svg',
                      width: 7,
                      height: 12,
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
                Text(
                  '이상 상황 제보',
                  style: AppTypography.bold.copyWith(
                    fontSize: 27,
                    height: 1,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  '사진과 상황을 함께 알려주세요.',
                  style: AppTypography.regular.copyWith(
                    fontSize: 13,
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 128,
                    child: ColoredBox(
                      color: paleBlue,
                      child: photo == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.image_outlined, color: blue),
                                SizedBox(height: 8),
                                Text(
                                  '사진 촬영 또는 파일 선택',
                                  style: AppTypography.bold.copyWith(
                                    color: blue,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            )
                          : Image.memory(
                              photo,
                              fit: BoxFit.contain,
                              semanticLabel: '첨부 사진',
                            ),
                    ),
                  ),
                ),
                if (_photoError case final error?)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      error,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                const SizedBox(height: 11),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: '촬영하기',
                        onPressed: _isPicking
                            ? null
                            : () => _pickPhoto(ImageSource.camera),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AppButton(
                        label: '사진 선택',
                        onPressed: _isPicking
                            ? null
                            : () => _pickPhoto(ImageSource.gallery),
                        variant: AppButtonVariant.secondary,
                        style: const ButtonStyle(
                          backgroundColor: WidgetStatePropertyAll(paleBlue),
                          foregroundColor: WidgetStatePropertyAll(blue),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: '위치 *',
                  controller: _location,
                  labelAbove: true,
                  labelStyle: labelStyle,
                  compact: true,
                  hintText: 'A동 / 생산 1구역',
                  validator: (value) => value == null || value.trim().isEmpty
                      ? '위치를 입력해 주세요.'
                      : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: '설비명 · 선택',
                  controller: _equipment,
                  labelAbove: true,
                  labelStyle: labelStyle,
                  compact: true,
                  hintText: '펌프 P-02',
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: '상황 설명 *',
                  controller: _description,
                  labelAbove: true,
                  labelStyle: labelStyle,
                  compact: true,
                  hintText: '배관 연결부 아래에 액체가 고여요.',
                  validator: (value) => value == null || value.trim().isEmpty
                      ? '상황 설명을 입력해 주세요.'
                      : null,
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: '작성 내용 확인',
                  onPressed: _isPicking ? null : _checkDraft,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
