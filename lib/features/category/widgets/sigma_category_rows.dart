import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/domain/models/category_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/medical_category_icons.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';

/// The category's icon in the website's circle: white, a light blue ring, the icon in primary.
class SigmaCategoryCircle extends StatelessWidget {
  final CategoryModel category;
  final double size;
  final bool selected;
  const SigmaCategoryCircle(
      {super.key, required this.category, this.size = 54, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final icon = category.medicalIcon == null
        ? null
        : medicalCategoryIcons[category.medicalIcon];
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: selected ? SigmaCare.primary : SigmaCare.surface,
        shape: BoxShape.circle,
        border: Border.all(
            color: selected ? SigmaCare.primary : SigmaCare.primaryLight,
            width: size >= 50 ? 4 : 3),
      ),
      alignment: Alignment.center,
      child: icon != null
          ? Icon(icon,
              size: size * .44,
              color: selected ? Colors.white : SigmaCare.primary)
          : ClipOval(
              child: CustomImageWidget(
                  image: '${category.imageFullUrl?.path}',
                  fit: BoxFit.contain,
                  width: size * .5,
                  height: size * .5)),
    );
  }
}

/// Home categories: two rows under each other that keep moving slowly, like the website's marquee.
/// Both rows scroll as one block, in the same direction and at the same speed,
/// so they stay lined up; touching them pauses both.
class SigmaCategoryRows extends StatelessWidget {
  final List<CategoryModel> categories;
  const SigmaCategoryRows({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    if (categories.length < 4) {
      return _CategoryRow(columns: [for (final c in categories) [c]]);
    }
    // Column i holds category 2i on top and 2i+1 under it. With an odd count
    // the list is used twice so the last column is never half empty.
    final list =
        categories.length.isOdd ? [...categories, ...categories] : categories;
    return _CategoryRow(columns: [
      for (var i = 0; i < list.length; i += 2) [list[i], list[i + 1]],
    ]);
  }
}

const double _itemExtent = 80;
const double _rowHeight = 96;

class _CategoryRow extends StatefulWidget {
  final List<List<CategoryModel>> columns;
  const _CategoryRow({required this.columns});

  @override
  State<_CategoryRow> createState() => _CategoryRowState();
}

class _CategoryRowState extends State<_CategoryRow>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  late final AnimationController _clock;
  Duration? _last;
  bool _paused = false;
  int _copies = 1;

  double get _cycle => widget.columns.length * _itemExtent;

  int get _rows => widget.columns.any((c) => c.length > 1) ? 2 : 1;

  @override
  void initState() {
    super.initState();
    _clock =
        AnimationController(vsync: this, duration: const Duration(hours: 1))
          ..addListener(_tick)
          ..repeat();
  }

  void _tick() {
    final now = _clock.lastElapsedDuration ?? Duration.zero;
    final elapsed =
        _last == null ? 0.0 : (now - _last!).inMicroseconds / 1000000;
    _last = now;
    if (_copies < 3 ||
        _paused ||
        !_scroll.hasClients ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    final step = elapsed.clamp(0.0, .1) * 14;
    var offset = _scroll.offset + step;
    // Stay inside the middle copies so the row never reaches an end.
    if (offset >= _cycle * 2) offset -= _cycle;
    if (offset < _cycle) offset += _cycle;
    _scroll.jumpTo(offset.clamp(0.0, _scroll.position.maxScrollExtent));
  }

  @override
  void dispose() {
    _clock.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final fits = _cycle <= box.maxWidth;
        // Enough copies to fill the width twice over, so the loop has room to wrap.
        _copies = fits ? 1 : (box.maxWidth / _cycle).ceil() + 3;
        if (_copies >= 3 && _scroll.hasClients == false) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _scroll.hasClients && _scroll.offset == 0) {
              _scroll.jumpTo(_cycle);
            }
          });
        }
        return Listener(
          onPointerDown: (_) => _paused = true,
          onPointerUp: (_) => _paused = false,
          onPointerCancel: (_) => _paused = false,
          child: MouseRegion(
            onEnter: (_) => _paused = true,
            onExit: (_) => _paused = false,
            child: SizedBox(
              height: _rowHeight * _rows + SigmaCare.space8 * (_rows - 1),
              child: ListView.builder(
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemExtent: _itemExtent,
                physics: fits ? const NeverScrollableScrollPhysics() : null,
                itemCount: widget.columns.length * _copies,
                itemBuilder: (context, index) {
                  final column = widget.columns[index % widget.columns.length];
                  final copy = index >= widget.columns.length;
                  return ExcludeSemantics(
                      excluding: copy,
                      child: Column(children: [
                        for (var r = 0; r < column.length; r++) ...[
                          if (r > 0) const SizedBox(height: SigmaCare.space8),
                          SizedBox(
                              height: _rowHeight,
                              child: _CategoryTile(category: column[r])),
                        ],
                      ]));
                },
              ),
            ),
          ),
        );
      });
}

class _CategoryTile extends StatelessWidget {
  final CategoryModel category;
  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
        onTap: () => RouterHelper.getBrandCategoryRoute(
            action: RouteAction.push,
            isBrand: false,
            id: category.id,
            name: category.name),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
          child: Column(children: [
            SigmaCategoryCircle(category: category),
            const SizedBox(height: 6),
            Text(category.name ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: SigmaCare.ink)),
          ]),
        ),
      );
}
