import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_section.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/more/widgets/logout_confirm_bottom_sheet_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/controllers/profile_contrroller.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/widgets/delete_account_bottom_sheet_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/setting/widgets/select_language_bottom_sheet_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ar = Directionality.of(context) == TextDirection.rtl;
    final signedIn = context.watch<AuthController>().isLoggedIn();
    final profile = context.watch<ProfileController>();

    Future<void> chooseLanguage() async {
      final splash = context.read<SplashController>();
      splash.setFromSetting(true);
      try {
        await showModalBottomSheet<void>(
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          context: context,
          builder: (_) => const SelectLanguageBottomSheetWidget(),
        );
      } finally {
        splash.setFromSetting(false);
      }
    }

    return Scaffold(
      appBar: CustomAppBar(title: ar ? 'الإعدادات' : 'Settings'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.only(top: SigmaCare.space16),
            children: [
              SigmaSection(title: ar ? 'التفضيلات' : 'Preferences', children: [
                SigmaMenuTile(
                  icon: SigmaIcons.translate,
                  title: ar ? 'اللغة' : 'Language',
                  subtitle: ar ? 'العربية' : 'English',
                  onTap: chooseLanguage,
                ),
              ]),
              if (signedIn) ...[
                SigmaSection(title: ar ? 'الأمان' : 'Security', children: [
                  SigmaMenuTile(
                    icon: SigmaIcons.lock,
                    title: ar ? 'تغيير كلمة المرور' : 'Change password',
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => const _ChangePasswordScreen(),
                    )),
                  ),
                ]),
                SigmaSection(title: ar ? 'الحساب' : 'Account', children: [
                  SigmaMenuTile(
                    icon: SigmaIcons.boxArrowLeft,
                    title: ar ? 'تسجيل الخروج' : 'Sign out',
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const LogoutCustomBottomSheetWidget(),
                    ),
                  ),
                  SigmaMenuTile(
                    icon: SigmaIcons.trash3,
                    danger: true,
                    title: ar ? 'حذف الحساب' : 'Delete account',
                    subtitle: ar
                        ? 'يتطلب كلمة المرور، ولا يتم مع وجود طلبات نشطة.'
                        : 'Needs your password; not possible with active orders.',
                    onTap: () async {
                      final id = profile.userInfoModel?.id?.toString()
                          ?? await profile.getUserInfo(context);
                      if (context.mounted && (int.tryParse(id) ?? 0) > 0) {
                        await showModalBottomSheet<void>(
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          context: context,
                          builder: (_) => DeleteAccountBottomSheet(customerId: id),
                        );
                      }
                    },
                  ),
                ]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ChangePasswordScreen extends StatefulWidget {
  const _ChangePasswordScreen();

  @override
  State<_ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<_ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _busy = false;
  String? _error;

  String _copy(String ar, String en) =>
      Directionality.of(context) == TextDirection.rtl ? ar : en;

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() { _busy = true; _error = null; });
    try {
      await di.sl<DioClient>().post('/api/v1/customer/account-settings/password', data: {
        'current_password': _current.text,
        'password': _password.text,
        'password_confirmation': _confirmation.text,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_copy('تم تغيير كلمة المرور.', 'Password changed.')),
      ));
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      final data = error is DioException ? error.response?.data : null;
      final errors = data is Map ? data['errors'] : null;
      setState(() => _error = errors is Map && errors.containsKey('current_password')
          ? _copy('كلمة المرور الحالية غير صحيحة.', 'The current password is incorrect.')
          : _copy('تعذّر تغيير كلمة المرور. حاول تاني.', 'Could not change your password. Try again.'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController controller, String label, String hint,
      String? Function(String?) validator) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      obscureText: true,
      enabled: !_busy,
      enableSuggestions: false,
      autocorrect: false,
      autofillHints: [hint],
      maxLength: 255,
      decoration: InputDecoration(labelText: label, counterText: ''),
      validator: validator,
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CustomAppBar(title: _copy('تغيير كلمة المرور', 'Change password')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Form(
          key: _form,
          child: AutofillGroup(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _field(_current, _copy('كلمة المرور الحالية', 'Current password'), AutofillHints.password,
                  (value) => value == null || value.isEmpty ? _copy('اكتب كلمة المرور الحالية', 'Enter the current password') : null),
                _field(_password, _copy('كلمة المرور الجديدة', 'New password'), AutofillHints.newPassword,
                  (value) => (value?.length ?? 0) < 8 ? _copy('اكتب ٨ حروف على الأقل', 'Enter at least 8 characters') : null),
                _field(_confirmation, _copy('تأكيد كلمة المرور', 'Confirm password'), AutofillHints.newPassword,
                  (value) => value != _password.text ? _copy('كلمتا المرور مختلفتان', 'The passwords do not match') : null),
                if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                FilledButton(onPressed: _busy ? null : _save, child: Text(_copy('حفظ', 'Save'))),
                if (_busy) const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
