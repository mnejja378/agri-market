import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import 'product_image.dart';

// Carte réutilisable. StatelessWidget affiche le produit reçu sans état local.
class ProductCard extends StatelessWidget {
  // Le constructeur exige un Product avec required. L'action au toucher est facultative.
  const ProductCard({
    super.key,
    required this.product,
    this.isFavorite = false,
    this.onTap,
    this.onDoubleTap,
    this.onLongPress,
    this.onEdit,
    this.onDelete,
  });

  final Product product;
  final bool isFavorite;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    // Apparence. BuildContext situe la carte et permet de retrouver le thème.
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // Le texte indique la disponibilité même si les couleurs se ressemblent.
    // La condition ternaire choisit le texte selon la disponibilité.
    final availability = product.isAvailable ? 'Disponible' : 'Indisponible';
    final availabilityColor = product.isAvailable
        ? colors.primary
        : colors.error;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      shadowColor: colors.secondary.withValues(alpha: 0.20),
      color: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      // InkWell affiche un effet visuel quand on touche la carte.
      child: InkWell(
        // onTap appelle l'action fournie par le catalogue pour ouvrir les détails.
        onTap: onTap,
        // InkWell distingue le double toucher de l'appui prolongé.
        onDoubleTap: onDoubleTap,
        onLongPress: onLongPress,
        // Disposition. Padding laisse un espace entre le bord et le contenu.
        child: Padding(
          padding: const EdgeInsets.all(10),
          // Column empile les informations pour faciliter la lecture.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Stack superpose l'indication de disponibilité à la photo réelle.
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ProductImage(
                        imagePath: product.imagePath,
                        imageBytes: product.imageBytes,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                      // Le cœur apparaît dès que la carte devient un favori.
                      if (isFavorite)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: colors.surface,
                            child: Icon(
                              Icons.favorite,
                              size: 18,
                              color: colors.error,
                              semanticLabel: 'Produit favori',
                            ),
                          ),
                        ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: availabilityColor,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                product.isAvailable ? Icons.check : Icons.close,
                                color: Colors.white,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                availability,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.tertiary.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        product.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.secondary,
                      ),
                    ),
                    // L'interpolation insère le prix dans le texte. toStringAsFixed(2) garde deux décimales.
                    Text(
                      '${product.price.toStringAsFixed(2)} DT',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                    // Row place le lieu et les actions sur la dernière ligne.
                    Row(
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 18,
                          color: colors.secondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            product.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (onEdit != null)
                          IconButton.filledTonal(
                            tooltip: 'Modifier ${product.name}',
                            onPressed: onEdit,
                            icon: const Icon(Icons.edit_outlined, size: 18),
                          ),
                        if (onDelete != null)
                          IconButton.filledTonal(
                            tooltip: 'Supprimer ${product.name}',
                            onPressed: onDelete,
                            style: IconButton.styleFrom(
                              backgroundColor: colors.errorContainer,
                              foregroundColor: colors.onErrorContainer,
                            ),
                            icon: const Icon(Icons.delete_outline, size: 18),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
