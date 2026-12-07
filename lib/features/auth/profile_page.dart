import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import 'profile_api.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.onSignOut, this.client});

  final ApiClient? client;

  final Future<bool> Function() onSignOut;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isSigningOut = false;

  final _phone = TextEditingController();
  WorkerProfile? _profile;
  bool _loadingProfile = false;
  bool _saving = false;
  String? _loadError;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    if (widget.client != null) _loadProfile();
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loadingProfile = true;
      _loadError = null;
    });
    try {
      final profile = await ProfileApi(widget.client!).fetch();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _phone.text = profile.phone ?? '';
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _loadError = error.message);
    } finally {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  Future<void> _savePhone() async {
    if (_saving || _isSigningOut || _profile == null) return;
    final phone = _phone.text.trim();
    if (phone == (_profile!.phone ?? '')) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final profile = await ProfileApi(widget.client!).savePhone(phone);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _phone.text = profile.phone ?? '';
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('연락처를 저장했어요.')));
    } on ApiException catch (error) {
      if (mounted) setState(() => _saveError = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _signOut() async {
    if (_isSigningOut || _saving) return;
    setState(() => _isSigningOut = true);
    final signedOut = await widget.onSignOut();
    if (signedOut) return;
    if (!mounted) return;
    setState(() => _isSigningOut = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('로그아웃하지 못했습니다. 다시 시도해 주세요.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accountDetailStyle = AppTypography.regular.copyWith(
      letterSpacing: 0,
      color: theme.colorScheme.onSurfaceVariant,
      fontSize: 12,
    );
    final contactStyle = theme.textTheme.bodyMedium?.copyWith(
      color: const Color(0xFF333D4B),
    );
    final profile = _profile;
    final isDemo = widget.client == null;
    final affiliation = [
      if (profile?.team case final team? when team.isNotEmpty) team,
      if (profile?.site case final site? when site.isNotEmpty) site,
    ].join(' / ');
    final role = switch (profile?.role) {
      'worker' => '작업자',
      'manager' => '관리자',
      final String value => value,
      null => '',
    };
    const borderColor = Color(0xFFE6EAF0);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          '내 정보',
          style: AppTypography.bold.copyWith(
            fontSize: 27,
            height: 1,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '계정 정보를 확인하세요.',
          style: AppTypography.regular.copyWith(
            fontSize: 13,
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 20),
        if (_loadingProfile)
          const Center(child: CircularProgressIndicator())
        else if (_loadError case final error?) ...[
          Text(error, style: accountDetailStyle),
          TextButton(onPressed: _loadProfile, child: const Text('다시 시도')),
        ] else ...[
          Container(
            constraints: const BoxConstraints(minHeight: 98),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDemo ? '김현장' : profile?.name ?? '',
                  style: AppTypography.bold.copyWith(
                    letterSpacing: 0,
                    color: theme.colorScheme.onSurface,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                if (isDemo || affiliation.isNotEmpty)
                  Text(
                    isDemo ? '생산팀 / A 사업장' : affiliation,
                    style: accountDetailStyle,
                  ),
                Text(isDemo ? '작업자' : role, style: accountDetailStyle),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '연락처',
            style: AppTypography.bold.copyWith(
              fontSize: 13,
              color: const Color(0xFF333D4B),
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 6),
          if (isDemo)
            Container(
              alignment: Alignment.centerLeft,
              constraints: const BoxConstraints(minHeight: 39),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                border: Border.all(color: borderColor),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text('010-0000-0000', style: contactStyle),
            )
          else
            TextField(
              controller: _phone,
              enabled: !_saving && !_isSigningOut,
              keyboardType: TextInputType.phone,
              style: contactStyle,
              onChanged: (_) => setState(() => _saveError = null),
              decoration: InputDecoration(
                hintText: '연락처를 입력하세요',
                errorText: _saveError,
                isDense: true,
                filled: true,
                fillColor: const Color(0xFFF9FAFB),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: borderColor),
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          const SizedBox(height: 72),
          AppButton(
            label: '변경사항 저장',
            onPressed:
                profile != null &&
                    !_isSigningOut &&
                    _phone.text.trim() != (profile.phone ?? '')
                ? _savePhone
                : null,
            isLoading: _saving,
          ),
        ],
        const SizedBox(height: 12),
        AppButton(
          label: '로그아웃',
          onPressed: _saving ? null : _signOut,
          variant: AppButtonVariant.secondary,
          isLoading: _isSigningOut,
          style: const ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(AppTheme.paleBlue),
            foregroundColor: WidgetStatePropertyAll(Color(0xFF1B64DA)),
          ),
        ),
      ],
    );
  }
}
