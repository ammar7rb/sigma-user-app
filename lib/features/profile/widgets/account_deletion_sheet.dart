import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/localization/controllers/localization_controller.dart';

/// Account deletion with the website's three steps (owner's rule, 2026-11-29):
/// 1. the current password, 2. the reason (150 letters at least), 3. the password again and the confirmation.
class DeleteAccountBottomSheet extends StatefulWidget {
  final String customerId;
  const DeleteAccountBottomSheet({super.key, required this.customerId});
  @override
  State<DeleteAccountBottomSheet> createState() =>
      _DeleteAccountBottomSheetState();
}

class _DeleteAccountBottomSheetState extends State<DeleteAccountBottomSheet> {
  static const _base = '/api/v1/customer/account-deletion';
  static const _minReason = 150;

  final _password = TextEditingController();
  final _reason = TextEditingController();
  int _stage = 1;
  String? _token;
  bool _confirmed = false;
  bool _busy = false;
  bool _hidden = true;
  String? _error;

  bool get _arabic =>
      Provider.of<LocalizationController>(context, listen: false)
          .locale
          .languageCode ==
      'ar';

  @override
  void dispose() {
    _password.dispose();
    _reason.dispose();
    super.dispose();
  }

  bool get _canContinue {
    if (_busy) return false;
    if (_stage == 2) return _reason.text.trim().length >= _minReason;
    if (_password.text.isEmpty) return false;
    return _stage == 1 || _confirmed;
  }

  Future<void> _submit() async {
    if (!_canContinue) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final dio = di.sl<DioClient>();
    try {
      if (_stage == 1) {
        final response =
            await dio.post('$_base/begin', data: {'password': _password.text});
        _token = '${response.data['flow_token']}';
        _password.clear();
        setState(() => _stage = 2);
      } else if (_stage == 2) {
        await dio.post('$_base/reason',
            data: {'flow_token': _token, 'reason': _reason.text.trim()});
        setState(() => _stage = 3);
      } else {
        final response = await dio.post('$_base/finish', data: {
          'flow_token': _token,
          'password': _password.text,
          'confirmation': true,
        });
        if (response.data is! Map || response.data['deleted'] != true) {
          throw StateError('Deletion was not confirmed');
        }
        if (!mounted) return;
        await Provider.of<AuthController>(context, listen: false)
            .clearSharedData();
        if (mounted) {
          RouterHelper.getLoginRoute(
              action: RouteAction.pushNamedAndRemoveUntil);
        }
      }
    } catch (e) {
      if (mounted) setState(() => _error = _message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _message(Object e) {
    final body = e is DioException ? e.response?.data : null;
    if (body is Map && body['errors'] is Map) {
      final errors = body['errors'] as Map;
      if (errors.isNotEmpty) {
        final first = errors.values.first;
        return first is List && first.isNotEmpty ? '${first.first}' : '$first';
      }
    }
    if (body is Map && body['message'] is String) return body['message'];
    return _arabic
        ? 'تعذر حذف الحساب. تحقق من الاتصال وأعد المحاولة.'
        : 'Could not delete your account. Check your connection and try again.';
  }

  @override
  Widget build(BuildContext context) {
    final ar =
        context.watch<LocalizationController>().locale.languageCode == 'ar';
    final error = Theme.of(context).colorScheme.error;
    final reasonLength = _reason.text.trim().length;
    return Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: SafeArea(
        child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          24, 24, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ar ? 'حذف الحساب' : 'Delete account',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(ar ? 'الخطوة $_stage من 3' : 'Step $_stage of 3',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            if (_stage == 2) ...[
              TextField(
                controller: _reason,
                minLines: 4,
                maxLines: 8,
                maxLength: 5000,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: ar
                      ? 'سبب حذف الحساب (150 حرفًا على الأقل)'
                      : 'Why are you deleting the account? (150 characters at least)',
                  alignLabelWithHint: true,
                  helperText: reasonLength < _minReason
                      ? (ar
                          ? 'باقي ${_minReason - reasonLength} حرف'
                          : '${_minReason - reasonLength} more characters')
                      : null,
                ),
              ),
            ] else ...[
              if (_stage == 3)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(ar
                      ? 'اكتب كلمة المرور تاني عشان تأكد حذف الحساب. بعدها هيتقفل الحساب ويتعمل تسجيل خروج.'
                      : 'Enter your password again to confirm. The account will close and you will be signed out.'),
                ),
              TextField(
                controller: _password,
                obscureText: _hidden,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: ar ? 'كلمة المرور الحالية' : 'Current password',
                  suffixIcon: IconButton(
                    tooltip: ar ? 'إظهار كلمة المرور' : 'Show password',
                    icon: Icon(_hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  ),
                ),
              ),
              if (_stage == 3)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _confirmed,
                  onChanged: (v) => setState(() => _confirmed = v ?? false),
                  title: Text(ar
                      ? 'أؤكد إغلاق حسابي وتسجيل الخروج.'
                      : 'I confirm closing my account and signing out.'),
                ),
            ],
            if (_error != null)
              Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Semantics(
                      liveRegion: true,
                      child: Text(_error!, style: TextStyle(color: error)))),
            const SizedBox(height: 20),
            FilledButton(
                onPressed: _canContinue ? _submit : null,
                style: _stage == 3
                    ? FilledButton.styleFrom(
                        backgroundColor: error,
                        foregroundColor: Theme.of(context).colorScheme.onError)
                    : null,
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(_stage == 3
                        ? (ar ? 'حذف الحساب' : 'Delete account')
                        : (ar ? 'متابعة' : 'Continue'))),
            TextButton(
                onPressed: _busy ? null : () => Navigator.pop(context),
                child: Text(ar ? 'إلغاء' : 'Cancel')),
          ]),
    )));
  }
}
