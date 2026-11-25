import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/support/screens/support_ticket_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';

/// Same as the website: a suspended customer stays signed in, but can only
/// message the administration until the account is reactivated.
class CustomerSuspendedScreen extends StatelessWidget {
  const CustomerSuspendedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(color: Color(0xFFFDF1DC), shape: BoxShape.circle),
                    child: const Icon(Icons.pause_circle_outline_rounded, size: 38, color: Color(0xFF9A5B06)),
                  ),
                  const SizedBox(height: 18),
                  Text('حسابك موقوف مؤقتًا',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  Text('الإدارة وقفت الحساب مؤقتًا. تقدر تراسل الدعم وتعرف السبب، وأول ما الحساب يرجع هتقدر تستخدمه عادي.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant, height: 1.7)),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const SupportTicketScreen())),
                      icon: const Icon(Icons.support_agent_rounded),
                      label: const Text('راسل الإدارة'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () async {
                        final auth = Provider.of<AuthController>(context, listen: false);
                        await auth.logOut();
                        await auth.clearSharedData();
                        auth.setAccountSuspended(false);
                        RouterHelper.getLoginRoute(action: RouteAction.pushNamedAndRemoveUntil);
                      },
                      child: const Text('تسجيل الخروج'),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
