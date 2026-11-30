import 'package:flutter/material.dart';

class CustomerCheckoutSteps extends StatelessWidget {
  final int current;
  const CustomerCheckoutSteps({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ar = Directionality.of(context) == TextDirection.rtl;
    final labels = ar ? ['السلة', 'العنوان والشحن', 'الدفع'] : ['Cart', 'Address & shipping', 'Payment'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: current == i,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: current >= i ? colors.primary : colors.surfaceContainerHighest,
                      foregroundColor: current >= i ? colors.onPrimary : colors.onSurfaceVariant,
                      child: current > i
                          ? const Icon(Icons.check, size: 15)
                          : Text((i + 1).toString(), style: const TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(height: 4),
                    Text(labels[i], textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
