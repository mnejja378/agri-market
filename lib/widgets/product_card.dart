import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import 'product_image.dart';

// La carte reçoit les actions du catalogue et les réutilise dans les deux vues.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.listLayout = false,
    this.isFavorite = false,
    this.onTap,
    this.onDoubleTap,
    this.onLongPress,
    this.onFavorite,
    this.onEdit,
    this.onDelete,
  });

  final Product product;
  final bool listLayout;
  final bool isFavorite;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onFavorite;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  Widget _badge(String label, Color foreground, Color background, {IconData? icon}) {
    return DecoratedBox(
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: foreground, size: 13),
              const SizedBox(width: 3),
            ],
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, height: 1.15, color: foreground)),
          ],
        ),
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback? action, Color foreground, Color background) {
    return IconButton(
      tooltip: label,
      onPressed: action,
      icon: Icon(icon, size: 17),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      style: IconButton.styleFrom(
        foregroundColor: foreground,
        backgroundColor: background,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  Widget _availability() => product.isAvailable
      ? _badge('Disponible', const Color(0xFF075718), const Color(0xFFDEF6CB), icon: Icons.check)
      : _badge('Indisponible', const Color(0xFFC40C1C), const Color(0xFFFBE4E5), icon: Icons.close);

  Widget _favorite() => _action(
    isFavorite ? Icons.favorite : Icons.favorite_border,
    isFavorite ? 'Retirer ce favori' : 'Mettre en favori',
    onFavorite,
    isFavorite ? const Color(0xFFD31827) : Colors.black87,
    Colors.transparent,
  );

  Widget _photo() => ProductImage(
    imagePath: product.imagePath,
    imageBytes: product.imageBytes,
    width: double.infinity,
    height: double.infinity,
    fit: BoxFit.contain,
  );

  Widget _information(BuildContext context) {
    final green = Theme.of(context).colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _badge(product.category, const Color(0xFF164428), const Color(0xFFEDF6E8)),
        const SizedBox(height: 2),
        Text(
          product.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.14),
        ),
        const SizedBox(height: 2),
        Text(
          '${product.price.toStringAsFixed(2)} DT',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, height: 1.06, color: green),
        ),
        Row(
          children: [
            Icon(Icons.place_outlined, size: 15, color: green),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                product.location,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
              ),
            ),
            if (onEdit != null)
              _action(Icons.edit_outlined, 'Modifier ${product.name}', onEdit, const Color(0xFF078522), const Color(0xFFE5F7DC)),
            if (onEdit != null && onDelete != null) const SizedBox(width: 5),
            if (onDelete != null)
              _action(Icons.delete_outline, 'Supprimer ${product.name}', onDelete, const Color(0xFFD61722), const Color(0xFFFDE8E9)),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(11, 6, 10, 7),
          child: listLayout
              ? Row(
                  children: [
                    SizedBox(width: 70, child: _photo()),
                    const SizedBox(width: 10),
                    Expanded(child: _information(context)),
                    const SizedBox(width: 3),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [_availability(), _favorite()],
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Align(
                              alignment: const Alignment(0.17, 0),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 138),
                                child: _photo(),
                              ),
                            ),
                          ),
                          Positioned(top: 4, left: 0, child: _availability()),
                          Positioned(top: 0, right: 0, child: _favorite()),
                        ],
                      ),
                    ),
                    _information(context),
                  ],
                ),
        ),
      ),
    );
  }
}

