import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/worker_app_bar.dart';

class ReportRetryPage extends StatefulWidget {
  const ReportRetryPage({
    super.key,
    required this.photo,
    required this.location,
    required this.isSending,
    required this.onRetry,
    required this.failureMessage,
  });

  final Uint8List photo;
  final String location;
  final bool isSending;
  final String failureMessage;
  final void Function(Uint8List photo, String location) onRetry;

  @override
  State<ReportRetryPage> createState() => _ReportRetryPageState();
}

class _ReportRetryPageState extends State<ReportRetryPage> {
  final _form = GlobalKey<FormState>();
  late final _location = TextEditingController(text: widget.location);
  late Uint8List _photo = widget.photo;
  bool _picking = false;
  String? _photoError;

  @override
  void dispose() {
    _location.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    if (_picking || widget.isSending) return;
    FocusScope.of(context).unfocus();
    setState(() => _picking = true);
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        requestFullMetadata: false,
      );
      if (photo == null || !mounted) return;
      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      if (bytes.isEmpty) throw const FormatException();
      setState(() {
        _photo = bytes;
        _photoError = null;
      });
    } on Exception {
      if (mounted) setState(() => _photoError = '사진을 불러오지 못했어요. 다시 선택해 주세요.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _retry() {
    if (_picking || widget.isSending || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.onRetry(_photo, _location.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final secondary = AppTypography.regular.copyWith(
      fontSize: 13,
      color: colors.onSurfaceVariant,
    );
    return Scaffold(
      appBar: const WorkerAppBar(),
      body: SafeArea(
        top: false,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '사진을 다시 확인해주세요',
                  style: AppTypography.bold.copyWith(
                    fontSize: 27,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text('제보 사진 또는 입력 내용을 확인해주세요.', style: secondary),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: ColoredBox(
                    color: AppTheme.paleBlue,
                    child: Image.memory(
                      _photo,
                      height: 127,
                      fit: BoxFit.contain,
                      semanticLabel: '다시 전송할 첨부 사진',
                      errorBuilder: (_, _, _) => const SizedBox(
                        height: 127,
                        child: Center(child: Text('사진을 표시할 수 없어요.')),
                      ),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _picking || widget.isSending ? null : _choosePhoto,
                  child: const Text('사진 다시 선택'),
                ),
                if (_photoError case final error?)
                  Text(error, style: secondary.copyWith(color: colors.error)),
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(minHeight: 86),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '제보 전송 실패',
                        style: AppTypography.bold.copyWith(
                          fontSize: 14,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.failureMessage,
                        style: secondary.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: '위치 *',
                  labelAbove: true,
                  labelStyle: AppTypography.bold.copyWith(
                    fontSize: 13,
                    color: const Color(0xFF333D4B),
                  ),
                  compact: true,
                  controller: _location,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? '위치를 입력해야 제출할 수 있습니다.'
                      : null,
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: '사진 다시 올리기',
                  onPressed: _picking ? null : _retry,
                  isLoading: widget.isSending,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
