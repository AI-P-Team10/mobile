import 'dart:typed_data';

import '../../core/theme/app_typography.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';

class ReportCreatePage extends StatefulWidget {
  const ReportCreatePage({super.key});

  @override
  State<ReportCreatePage> createState() => _ReportCreatePageState();
}

class _ReportCreatePageState extends State<ReportCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  Uint8List? _photo;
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

  void _checkDraft() {
    if (_isPicking) return;
    FocusScope.of(context).unfocus();
    final hasPhoto = _photo != null;
    setState(() => _photoError = hasPhoto ? null : '사진을 첨부해 주세요.');
    final fieldsValid = _formKey.currentState!.validate();
    if (!hasPhoto || !fieldsValid) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('작성 내용을 확인했어요. 제출 확인 화면은 준비 중입니다.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const blue = Color(0xFF1B64DA);
    const paleBlue = AppTheme.paleBlue;
    final photo = _photo;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 62,
        centerTitle: false,
        titleSpacing: 20,
        backgroundColor: Colors.white,
        title: Image.asset(
          'assets/images/safelog_wordmark.png',
          width: 120,
          semanticLabel: '세이프로그',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: Text(
                '작업자',
                style: AppTypography.regular.copyWith(
                  fontSize: 13,
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
        ],
      ),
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
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: SvgPicture.asset(
                      'assets/images/report_back.svg',
                      width: 22,
                      height: 22,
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
                  labelAbove: true,
                  compact: true,
                  hintText: 'A동 / 생산 1구역',
                  validator: (value) => value == null || value.trim().isEmpty
                      ? '위치를 입력해 주세요.'
                      : null,
                ),
                const SizedBox(height: 16),
                const AppTextField(
                  label: '설비명 · 선택',
                  labelAbove: true,
                  compact: true,
                  hintText: '펌프 P-02',
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: '상황 설명 *',
                  labelAbove: true,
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
