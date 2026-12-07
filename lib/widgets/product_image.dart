import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

// Le même widget affiche la photo dans le catalogue, les détails et le formulaire.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imagePath,
    this.imageBytes,
    required this.width,
    required this.height,
    this.fit = BoxFit.cover,
    this.framed = false,
  });

  final String imagePath;
  final Uint8List? imageBytes;
  final double width;
  final double height;
  final BoxFit fit;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    // L'icône remplace une photo absente ou impossible à charger.
    final colors = Theme.of(context).colorScheme;
    final icon = Icon(Icons.eco_outlined, size: 36, color: colors.primary);
    final fallback = Center(
      child: framed
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [icon, const Text('Aucune photo')],
            )
          : icon,
    );
    final bytes = imageBytes;
    Widget image = fallback;

    // Une photo choisie dans la galerie est prioritaire sur la photo locale.
    if (bytes != null) {
      image = Image.memory(
        bytes,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    } else if (imagePath.isNotEmpty) {
      image = Image.asset(
        imagePath,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }

    // Le cadre arrondi donne un fond discret à la photo et à son espace réservé.
    if (framed) {
      image = ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ColoredBox(color: colors.surfaceContainerLow, child: image),
      );
    }
    // Les dimensions restent stables pendant le chargement de la photo.
    return SizedBox(width: width, height: height, child: image);
  }
}
