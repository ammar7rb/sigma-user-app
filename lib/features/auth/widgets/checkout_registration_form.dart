import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/screens/registration_policy_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/egypt_phone_helper.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';

/// Short sign-up used when a guest checks out: logo, a one-line hook, three
/// fields and one button. The terms sentence is a link to the policy pages.
class CheckoutRegistrationForm extends StatefulWidget {
  final Future<void> Function(String name, String phone, String password) onSubmit;
  final VoidCallback onLogin;
  final String? error;
  final bool busy;

  /// Required policies (title, content, version). The terms link opens them.
  final List<Map<String, dynamic>> policies;
  const CheckoutRegistrationForm(
      {super.key,
      required this.onSubmit,
      required this.onLogin,
      this.error,
      this.busy = false,
      this.policies = const []});

  @override
  State<CheckoutRegistrationForm> createState() => _CheckoutRegistrationFormState();
}

class _CheckoutRegistrationFormState extends State<CheckoutRegistrationForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _termsTap = TapGestureRecognizer();
  final _loginTap = TapGestureRecognizer();
  bool _consent = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _termsTap.onTap = _openPolicies;
    _loginTap.onTap = () {
      if (!widget.busy) widget.onLogin();
    };
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    _termsTap.dispose();
    _loginTap.dispose();
    super.dispose();
  }

  void _showPolicy(Map<String, dynamic> policy) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => RegistrationPolicyScreen(
          title: '${policy['title'] ?? ''}'.trim(),
          content: '${policy['content'] ?? ''}',
          version: '${policy['version'] ?? ''}'.trim(),
        ),
      ));

  Future<void> _openPolicies() async {
    final policies = widget.policies;
    if (policies.isEmpty) return;
    if (policies.length == 1) {
      _showPolicy(policies.first);
      return;
    }
    final chosen = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final policy in policies)
            ListTile(
              leading: const Icon(SigmaIcons.shieldCheck, color: SigmaCare.primary),
              title: Text('${policy['title'] ?? ''}'),
              trailing: const Icon(Icons.chevron_right, color: SigmaCare.muted),
              onTap: () => Navigator.pop(ctx, policy),
            ),
        ]),
      ),
    );
    if (chosen != null && mounted) _showPolicy(chosen);
  }

  InputDecoration _decoration(String label, IconData icon, {Widget? suffix}) =>
      InputDecoration(
        labelText: label,
        counterText: '',
        filled: true,
        fillColor: SigmaCare.surface,
        prefixIcon: Icon(icon, size: 19, color: SigmaCare.muted),
        suffixIcon: suffix,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        labelStyle: const TextStyle(color: SigmaCare.placeholder),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
            borderSide: const BorderSide(color: SigmaCare.border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
            borderSide: const BorderSide(color: SigmaCare.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
            borderSide: const BorderSide(color: SigmaCare.primary, width: 1.5)),
      );

  @override
  Widget build(BuildContext context) {
    final ar = Directionality.of(context) == TextDirection.rtl;
    String t(String arabic, String english) => ar ? arabic : english;
    final linkStyle = const TextStyle(
        color: SigmaCare.primary,
        fontWeight: FontWeight.w700,
        decoration: TextDecoration.underline,
        decorationColor: SigmaCare.primary);
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Image.asset(Images.sigmaPrimaryLogo,
              height: 38, semanticLabel: 'SIGMA'),
        ),
        const SizedBox(height: 28),
        Text(t('سلتك جاهزة، سجّل وأكمل طلبك', 'Your cart is ready. Sign up to finish'),
            style: const TextStyle(
                fontSize: 24,
                height: 1.35,
                fontWeight: FontWeight.w800,
                color: SigmaCare.ink)),
        const SizedBox(height: 8),
        Text(t('أنشئ حسابك في ثوانٍ وسنحفظ منتجاتك.', 'Create your account in seconds. Your items stay saved.'),
            style: const TextStyle(fontSize: 14, height: 1.6, color: SigmaCare.muted)),
        const SizedBox(height: 24),
        if (widget.error != null)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
                color: const Color(0xFFFFF6F5),
                borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
                border: Border.all(color: const Color(0xFFF1D5D2))),
            child: Semantics(
              liveRegion: true,
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(SigmaIcons.exclamationCircle, size: 18, color: SigmaCare.danger),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(widget.error!,
                      style: const TextStyle(color: SigmaCare.danger, fontSize: 13, height: 1.55, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
          ),
        TextFormField(
          controller: _name,
          autofillHints: const [AutofillHints.name],
          textInputAction: TextInputAction.next,
          decoration: _decoration(t('الاسم', 'Name'), SigmaIcons.person),
          validator: (value) => value == null || value.trim().isEmpty || value.length > 100
              ? t('أدخل اسمك، بحد أقصى 100 حرف', 'Enter your name (100 characters at most)')
              : null,
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          inputFormatters: EgyptPhoneHelper.inputFormatters,
          textDirection: TextDirection.ltr,
          autofillHints: const [AutofillHints.telephoneNumber],
          textInputAction: TextInputAction.next,
          decoration: _decoration(t('رقم الموبايل', 'Mobile number'), SigmaIcons.telephone),
          validator: (value) => EgyptPhoneHelper.isValidLocal(value ?? '')
              ? null
              : t('أدخل رقم موبايل مصري صحيح من 11 رقمًا', 'Enter a valid 11-digit Egyptian mobile number'),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _password,
          obscureText: _obscure,
          maxLength: 128,
          autofillHints: const [AutofillHints.newPassword],
          decoration: _decoration(
            t('كلمة المرور', 'Password'),
            SigmaIcons.lock,
            suffix: IconButton(
              tooltip: _obscure ? t('إظهار كلمة المرور', 'Show password') : t('إخفاء كلمة المرور', 'Hide password'),
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(_obscure ? SigmaIcons.eye : SigmaIcons.eyeSlash, size: 18, color: SigmaCare.muted),
            ),
          ),
          validator: (value) => value == null || value.length < 6
              ? t('كلمة المرور 6 أحرف على الأقل', 'Use at least 6 characters')
              : null,
        ),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 28,
            height: 28,
            child: Checkbox(
              value: _consent,
              visualDensity: VisualDensity.compact,
              activeColor: SigmaCare.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
              onChanged: widget.busy ? null : (value) => setState(() => _consent = value ?? false),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(fontSize: 13, height: 1.6, color: SigmaCare.muted),
                  children: [
                    TextSpan(text: t('أوافق على ', 'I agree to the ')),
                    TextSpan(
                        text: t('الشروط والأحكام وسياسة الخصوصية', 'Terms, Conditions and Privacy Policy'),
                        style: linkStyle,
                        recognizer: _termsTap),
                  ],
                ),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: widget.busy || !_consent
              ? null
              : () async {
                  if (_form.currentState!.validate()) {
                    await widget.onSubmit(_name.text.trim(), EgyptPhoneHelper.normalizeLocal(_phone.text), _password.text);
                  }
                },
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SigmaCare.radiusControl)),
            textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          child: widget.busy
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
              : Text(t('إنشاء حساب وإكمال الطلب', 'Create account and continue')),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text.rich(
            TextSpan(
              style: const TextStyle(fontSize: 13.5, color: SigmaCare.muted),
              children: [
                TextSpan(text: t('لديك حساب؟ ', 'Already have an account? ')),
                TextSpan(text: t('سجّل الدخول', 'Sign in'), style: linkStyle, recognizer: _loginTap),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
