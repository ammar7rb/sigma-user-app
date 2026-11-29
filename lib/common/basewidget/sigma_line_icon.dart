import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The website's own line icons (`theme_sigma_care/theme-views/partials/_care-icon.blade.php`):
/// 24px view box, 1.8 stroke, round caps, drawn in the current color.
enum SigmaLine {
  search,
  user,
  wishlist,
  category,
  home,
  cart,
  vendor,
  support,
  lock,
  delivery,
  orderPlaced,
  chat,
  stethoscope
}

class SigmaLineIcon extends StatelessWidget {
  final SigmaLine icon;
  final double size;
  final Color? color;
  const SigmaLineIcon(this.icon, {super.key, this.size = 22, this.color});

  static const Map<SigmaLine, String> _paths = {
    SigmaLine.search:
        '<circle cx="10.5" cy="10.5" r="6.5"/><path d="m16 16 5 5"/>',
    SigmaLine.user:
        '<circle cx="12" cy="8" r="4"/><path d="M4 21v-2a8 8 0 0 1 16 0v2"/>',
    SigmaLine.wishlist:
        '<path d="M20.5 4.5a5.5 5.5 0 0 0-8.5 1 5.5 5.5 0 0 0-8.5 7L12 21l8.5-8.5a5.5 5.5 0 0 0 0-8z"/>',
    SigmaLine.category:
        '<rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/>',
    SigmaLine.home: '<path d="m3 10 9-7 9 7v10H3zM9 20v-7h6v7"/>',
    SigmaLine.cart:
        '<path d="M2 3h3l3 12h11l3-9H6"/><circle cx="9" cy="20" r="1"/><circle cx="19" cy="20" r="1"/>',
    SigmaLine.vendor: '<path d="M3 10h18l-2-7H5zM4 10v11h16V10M8 21v-7h5v7"/>',
    SigmaLine.support:
        '<path d="M4 13v-1a8 8 0 0 1 16 0v6a3 3 0 0 1-3 3h-4"/><rect x="2" y="11" width="4" height="7" rx="2"/><rect x="18" y="11" width="4" height="7" rx="2"/>',
    SigmaLine.lock:
        '<rect x="5" y="10" width="14" height="11" rx="2"/><path d="M8 10V7a4 4 0 0 1 8 0v3M12 14v3"/>',
    SigmaLine.delivery:
        '<path d="M2 5h12v12H2zM14 9h4l4 5v3h-8"/><circle cx="6" cy="18" r="2"/><circle cx="18" cy="18" r="2"/>',
    SigmaLine.orderPlaced:
        '<path d="m3 7 9-4 9 4v11l-9 4-9-4zM3 7l9 4 9-4M12 11v11"/>',
    // Not on the website set: same stroke style, for the app's messages tab.
    SigmaLine.chat: '<path d="M4 5h16v11H9l-5 4z"/><path d="M8 9h8M8 12h5"/>',
    // Not on the website set either: the medical devices tab, same stroke style.
    SigmaLine.stethoscope:
        '<path d="M5 3H4a2 2 0 0 0-2 2v4a6 6 0 0 0 12 0V5a2 2 0 0 0-2-2h-1"/><path d="M8 15a6 6 0 0 0 12 0v-3"/><circle cx="20" cy="10" r="2"/>',
  };

  @override
  Widget build(BuildContext context) {
    final stroke = color ?? IconTheme.of(context).color ?? Colors.black;
    final hex =
        '#${(stroke.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="$hex" '
      'stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">${_paths[icon]}</svg>',
      width: size,
      height: size,
    );
  }
}
