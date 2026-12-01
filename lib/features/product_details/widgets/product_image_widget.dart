import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/discount_tag_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/controllers/product_details_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/product_details_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/enums/preview_type.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/screens/product_image_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/audio_preview.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/download_preview_file.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/favourite_button_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/image_preview.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/pdf_preview_flutter.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/video_preview.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

/// Product gallery: a square white stage with the photo, wishlist/share
/// circles, a small "2 / 5" counter and dots, then a thumbnail strip.
/// Counter, dots and thumbnails only appear when there is more than one photo.
class ProductImageWidget extends StatefulWidget {
  final ProductDetailsModel? productModel;
  final bool fromFlashDeals;
  const ProductImageWidget(
      {super.key, required this.productModel, required this.fromFlashDeals});

  @override
  State<ProductImageWidget> createState() => _ProductImageWidgetState();
}

class _ProductImageWidgetState extends State<ProductImageWidget> {
  final PageController _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openViewer(List images) {
    if (images.isEmpty) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ProductImageScreen(
        title: getTranslated('product_image', context),
        imageList: widget.productModel!.imagesFullUrl,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.productModel;
    if (product == null) return const SizedBox();
    final images = (product.imagesFullUrl ?? [])
        .where((image) => (image.path ?? '').isNotEmpty)
        .toList();
    final many = images.length > 1;
    final width = MediaQuery.sizeOf(context).width;
    final stageHeight = (width - 32).clamp(240.0, 420.0);

    return Consumer<ProductDetailsController>(builder: (context, controller, _) {
      final selected = (controller.imageSliderIndex ?? 0)
          .clamp(0, images.isEmpty ? 0 : images.length - 1);
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            height: stageHeight,
            decoration: BoxDecoration(
              color: SigmaCare.surface,
              borderRadius: BorderRadius.circular(SigmaCare.radiusShelf),
              border: Border.all(color: SigmaCare.subtleBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(children: [
              Positioned.fill(
                child: images.isEmpty
                    ? const _NoPhoto()
                    : GestureDetector(
                        onTap: () => _openViewer(images),
                        child: PageView.builder(
                          controller: _controller,
                          itemCount: images.length,
                          onPageChanged: controller.setImageSliderSelectedIndex,
                          itemBuilder: (context, index) => Padding(
                            padding: const EdgeInsets.all(24),
                            child: CustomImageWidget(
                                image: '${images[index].path}',
                                fit: BoxFit.contain),
                          ),
                        ),
                      ),
              ),
              PositionedDirectional(
                top: 12,
                end: 12,
                child: Column(children: [
                  FavouriteButtonWidget(
                      productId: product.id, sigmaCircle: true),
                  const SizedBox(height: SigmaCare.space8),
                  _RoundAction(
                    icon: SigmaIcons.share,
                    label: Directionality.of(context) == TextDirection.rtl
                        ? 'مشاركة المنتج'
                        : 'Share product',
                    onTap: controller.sharableLink == null
                        ? null
                        : () => SharePlus.instance.share(
                            ShareParams(text: controller.sharableLink!)),
                  ),
                ]),
              ),
              if (many) ...[
                PositionedDirectional(
                  bottom: 12,
                  start: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: SigmaCare.ink.withValues(alpha: .65),
                      borderRadius: BorderRadius.circular(SigmaCare.radiusPill),
                    ),
                    child: Text('\u2066${selected + 1} / ${images.length}\u2069',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 18,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < images.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          width: i == selected ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: i == selected
                                ? SigmaCare.primary
                                : SigmaCare.border,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (product.productType == 'digital' &&
                  (product.previewFileFullUrl?.path ?? '').isNotEmpty)
                PositionedDirectional(
                  bottom: 12,
                  end: 12,
                  child: ActionChip(
                    avatar: Image.asset(Images.previewEyeIcon, width: 15),
                    label: Text('${getTranslated('preview', context)}'),
                    onPressed: () => _showPreview(
                        product.previewFileFullUrl?.path ?? '',
                        product.name ?? '',
                        product.previewFileFullUrl?.key ?? ''),
                  ),
                ),
              if (widget.fromFlashDeals)
                PositionedDirectional(
                  top: 16,
                  start: 16,
                  child: Image.asset(Images.flashDeal, scale: 2),
                ),
              if ((product.discount ?? 0) > 0 || product.clearanceSale != null)
                DiscountTagDetailsWidget(
                    productModel: product,
                    positionedTop: 0,
                    topLeftBorderRadius: Dimensions.radiusDefault,
                    bottomRightBorderRadius: Dimensions.radiusDefault),
            ]),
          ),
          if (many)
            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(top: 12),
                itemCount: images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final active = index == selected;
                  return InkWell(
                    borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
                    onTap: () {
                      controller.setImageSliderSelectedIndex(index);
                      _controller.animateToPage(index,
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 60,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: SigmaCare.surface,
                        borderRadius:
                            BorderRadius.circular(SigmaCare.radiusControl),
                        border: Border.all(
                            color: active
                                ? SigmaCare.primary
                                : SigmaCare.subtleBorder,
                            width: active ? 2 : 1),
                      ),
                      child: Opacity(
                        opacity: active ? 1 : .7,
                        child: CustomImageWidget(
                            image: '${images[index].path}',
                            fit: BoxFit.contain),
                      ),
                    ),
                  );
                },
              ),
            ),
        ]),
      );
    });
  }

  void _showPreview(String url, String productName, String fileName) {
    final type = Provider.of<ProductDetailsController>(context, listen: false)
        .getFileType(url);
    showDialog(
        context: context,
        builder: (BuildContext context) => Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(Dimensions.radiusDefault)),
              insetPadding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              child: switch (type) {
                PreviewType.pdf => PdfPreview(url: url, fileName: productName),
                PreviewType.image =>
                  ImagePreview(url: url, fileName: productName),
                PreviewType.video =>
                  VideoPreview(url: url, fileName: productName),
                PreviewType.audio =>
                  AudioPreview(url: url, fileName: productName),
                PreviewType.others =>
                  DownloadPreview(url: url, fileName: fileName),
              },
            ));
  }
}

class _NoPhoto extends StatelessWidget {
  const _NoPhoto();

  @override
  Widget build(BuildContext context) => Container(
        color: SigmaCare.productSurface,
        alignment: Alignment.center,
        child: const Icon(SigmaIcons.capsule, size: 56, color: SigmaCare.border),
      );
}

class _RoundAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _RoundAction({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: SigmaCare.surface,
          shape: const CircleBorder(
              side: BorderSide(color: SigmaCare.subtleBorder, width: .8)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
                width: 32,
                height: 32,
                child: Icon(icon, size: 14, color: SigmaCare.primary)),
          ),
        ),
      );
}
