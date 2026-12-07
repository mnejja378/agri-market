import 'package:material_ui/material_ui.dart';

class MarketSidebar extends StatelessWidget {
  const MarketSidebar({
    super.key,
    required this.onProducts,
    this.onAdd,
    this.onFavorites,
    this.showFavorites = false,
  });

  static const double width = 218;

  final VoidCallback onProducts;
  final VoidCallback? onAdd;
  final VoidCallback? onFavorites;
  final bool showFavorites;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // Le même menu sert de barre latérale ou de tiroir sur un petit écran.
    return SizedBox(
      width: width,
      child: Material(
        color: colors.secondary,
        child: Stack(
          children: [
            Positioned(
              right: -32,
              bottom: -34,
              child: ExcludeSemantics(
                child: Icon(
                  Icons.eco,
                  size: 208,
                  color: colors.tertiary.withValues(alpha: 0.19),
                ),
              ),
            ),
            SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      children: [
                        Icon(Icons.eco, color: colors.tertiary, size: 36),
                        const SizedBox(width: 8),
                        const Flexible(
                          child: Text(
                            'AgriMarket',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: colors.tertiary.withValues(alpha: 0.4)),
                  const SizedBox(height: 8),
                  _item(
                    context,
                    'Produits',
                    Icons.grid_view_rounded,
                    onProducts,
                    selected: !showFavorites,
                  ),
                  if (onAdd case final action?)
                    _item(
                      context,
                      'Ajouter un produit',
                      Icons.add_circle_outline,
                      action,
                    ),
                  if (onFavorites case final action?)
                    _item(
                      context,
                      'Favoris',
                      Icons.favorite_border,
                      action,
                      selected: showFavorites,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onTap, {
    bool selected = false,
  }) {
    final colors = Theme.of(context).colorScheme;
    final foreground = selected ? colors.secondary : Colors.white;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      selected: selected,
      selectedTileColor: colors.tertiary,
      leading: Icon(icon, color: foreground),
      title: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      onTap: onTap,
    );
  }
}
