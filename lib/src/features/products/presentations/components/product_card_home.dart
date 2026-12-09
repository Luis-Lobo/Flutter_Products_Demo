import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_products_demo/src/core/theme/application_colors.dart';
import 'package:flutter_products_demo/src/core/theme/application_styles_constants.dart';
import 'package:flutter_products_demo/src/features/products/domain/models/product_model.dart';
import 'package:flutter_products_demo/src/core/l10n/app_localizations.dart';

class ProductCardHome extends StatelessWidget {
  final ProductModel productModel;
  final GestureTapCallback? onTap;
  final GestureTapCallback? addToPurchaseList;

  const ProductCardHome({
    super.key,
    required this.productModel,
    required this.onTap,
    required this.addToPurchaseList,
  });

Widget buildProductImage(String imageStr) {
    if (imageStr.isEmpty) {
      return const Icon(Icons.image_not_supported, size: 48);
    }

    if (imageStr.startsWith('http')) {
      return Image.network(
        imageStr,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 48),
      );
    }

    try {
      final cleanBase64 = (imageStr.contains(',')
              ? imageStr.split(',').last
              : imageStr)
          .replaceAll(RegExp(r'\s+'), '');

      return Image.memory(
        base64Decode(cleanBase64),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 48),
      );
    } catch (_) {
      return const Icon(Icons.broken_image, size: 48);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Card(
        color: ApplicationColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ApplicationStylesConstants.spacing8Sp),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(ApplicationStylesConstants.spacing8Sp),
                  topRight: Radius.circular(ApplicationStylesConstants.spacing8Sp),
                ),
                child: buildProductImage(productModel.image,),
              ),
            ),
            Padding(
                padding: const EdgeInsets.all(ApplicationStylesConstants.spacing4Sp),
                child: Text(
                  productModel.name,
                  textAlign: TextAlign.start,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: ApplicationColors.black,
                  ),
                )),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Center(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: l10n.priceSymbol,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w400,
                            color: ApplicationColors.black,
                          ),
                        ),  
                        const WidgetSpan(child: SizedBox(width: ApplicationStylesConstants.spacing4Sp)),
                        TextSpan(
                          //text: productModel.price.toStringAsFixed(2),
                          text: productModel.price,
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, fontSize: 24, color: ApplicationColors.red),
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: addToPurchaseList,
                  child: Container(
                    width: 36,
                    height: 28,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                      border: Border.all(
                        color: ApplicationColors.black36,
                        width: 2.0,
                      ),
                      
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.add_shopping_cart,
                        color: ApplicationColors.black36,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}
