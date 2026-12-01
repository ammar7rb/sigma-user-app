import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';

/// A white Sigma Care card with an optional small title above it.
/// Account, settings and profile pages group their rows with it.
class SigmaSection extends StatelessWidget {
  final String? title;
  final List<Widget> children;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  const SigmaSection({
    super.key,
    this.title,
    required this.children,
    this.margin = const EdgeInsets.fromLTRB(
        SigmaCare.space16, 0, SigmaCare.space16, SigmaCare.space16),
    this.padding = const EdgeInsets.symmetric(vertical: SigmaCare.space4),
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: margin,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (title != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                  start: SigmaCare.space4, bottom: SigmaCare.space8),
              child: Text(title!,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: SigmaCare.muted)),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
              border: Border.all(color: SigmaCare.subtleBorder),
            ),
            child: Padding(
              padding: padding,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _divided(children)),
            ),
          ),
        ]),
      );

  static List<Widget> _divided(List<Widget> rows) => [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0 && rows[i] is SigmaMenuTile && rows[i - 1] is SigmaMenuTile)
            const Divider(
                height: 1,
                thickness: 1,
                indent: 60,
                endIndent: SigmaCare.space16,
                color: SigmaCare.subtleBorder),
          rows[i],
        ],
      ];
}

/// One row of an account/settings list: tinted icon square, title, optional
/// subtitle and a direction-aware chevron.
class SigmaMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool danger;
  final Widget? trailing;
  final Color? color;
  const SigmaMenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.danger = false,
    this.trailing,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tint = danger ? SigmaCare.danger : (color ?? SigmaCare.primary);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: SigmaCare.space12, vertical: SigmaCare.space8),
          child: Row(children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: .09),
                borderRadius: BorderRadius.circular(SigmaCare.radiusField),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 19, color: tint),
            ),
            const SizedBox(width: SigmaCare.space12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: danger ? SigmaCare.danger : SigmaCare.ink)),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(subtitle!,
                            style: const TextStyle(
                                fontSize: 12, color: SigmaCare.muted)),
                      ),
                  ]),
            ),
            trailing ??
                (onTap == null || danger
                    ? const SizedBox.shrink()
                    : Icon(Icons.chevron_right,
                        size: 20, color: SigmaCare.muted)),
          ]),
        ),
      ),
    );
  }
}
