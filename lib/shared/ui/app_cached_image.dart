import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons_pro/hugeicons.dart';

class AppCachedImage extends StatelessWidget {
  const AppCachedImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.shape,
    this.placeholder,
    this.errorWidget,
    this.aspectRatio,
    this.border,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final ShapeBorder? shape;
  final Widget? placeholder;
  final Widget? errorWidget;
  final double? aspectRatio;
  final bool? border;

  @override
  Widget build(BuildContext context) {
    final image = CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      placeholder: (_, _) => AspectRatio(
        aspectRatio: aspectRatio ?? 1,
        child: placeholder ?? const SizedBox.expand(),
      ),
      errorWidget: (_, _, _) => AspectRatio(
        aspectRatio: aspectRatio ?? 1,
        child:
            errorWidget ??
            const Center(child: Icon(HugeIconsStroke.imageNotFound02)),
      ),
    );

    if (shape == null) return image;

    return Material(clipBehavior: Clip.antiAlias, shape: shape!, child: image);
  }
}
