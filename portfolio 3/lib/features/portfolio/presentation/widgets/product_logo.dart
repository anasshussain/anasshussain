import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities.dart';

class ProductLogo extends StatelessWidget {
  const ProductLogo(this.product, {super.key, this.size = 56});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: const Color(0x12FFFFFF),
      borderRadius: BorderRadius.circular(size * 0.27),
      border: Border.all(color: AppColors.nightLine),
    ),
    child: product.logo == null
        ? Icon(
            Icons.apps_rounded,
            size: size * 0.42,
            color: const Color(0x59FFFFFF),
          )
        : Image.asset(product.logo!, fit: BoxFit.cover),
  );
}