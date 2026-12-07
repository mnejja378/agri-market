import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/product.dart';
import '../widgets/market_sidebar.dart';
import '../widgets/product_image.dart';
import 'add_product.dart';

// Les détails renvoient le produit modifié ou signalent sa suppression.
class ProductDetailsResult {
  const ProductDetailsResult.edited(Product product) : updatedProduct = product;
  const ProductDetailsResult.deleted() : updatedProduct = null;

  final Product? updatedProduct;
}

// Le catalogue et les détails partagent le même dialogue de suppression.
Future<bool> confirmProductDeletion(
  BuildContext context,
  Product product,
) async {
  // Le dialogue renvoie true uniquement si la suppression est confirmée.
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Supprimer le produit ?'),
      content: Text('Voulez-vous supprimer « ${product.name} » ?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Supprimer'),
        ),
      ],
    ),
  );
  return confirmed == true;
}

// StatefulWidget permet de rafraîchir le cœur sans quitter les détails.
class ProductDetails extends StatefulWidget {
  // Le constructeur reçoit le produit sélectionné. required rend ce paramètre obligatoire.
  const ProductDetails({
    super.key,
    required this.product,
    this.isFavorite = false,
    this.onFavoriteChanged,
  });

  final Product product;
  final bool isFavorite;
  final ValueChanged<bool>? onFavoriteChanged;

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  late bool _isFavorite = widget.isFavorite;

  Future<void> _editProduct() async {
    // push ouvre le formulaire et attend le produit renvoyé par Enregistrer.
    final updatedProduct = await Navigator.push<Product>(
      context,
      MaterialPageRoute<Product>(
        builder: (context) => AddProduct(product: widget.product),
      ),
    );
    // Annuler renvoie null. mounted vérifie que les détails sont encore ouverts.
    if (!mounted || updatedProduct == null) return;
    Navigator.pop(context, ProductDetailsResult.edited(updatedProduct));
  }

  Future<void> _deleteProduct() async {
    final confirmed = await confirmProductDeletion(context, widget.product);
    // On revient au catalogue avec le résultat seulement après confirmation.
    if (!mounted || !confirmed) return;
    Navigator.pop(context, const ProductDetailsResult.deleted());
  }

  void _toggleFavorite() {
    // Le cœur change immédiatement et le catalogue reçoit le nouvel état.
    setState(() => _isFavorite = !_isFavorite);
    widget.onFavoriteChanged?.call(_isFavorite);
  }

  Future<void> _openMap() async {
    final location = widget.product.location.trim();
    // Uri.https encode les espaces et les accents du lieu dans le lien Maps.
    final url = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': location,
    });

    bool opened;
    try {
      // Le clic lance directement le lien pour que Chrome autorise le nouvel onglet.
      opened =
          location.isNotEmpty &&
          await launchUrl(
            url,
            mode: LaunchMode.externalApplication,
            webOnlyWindowName: '_blank',
          );
    } on Exception {
      opened = false;
    }

    // On affiche le message uniquement si la page est encore ouverte.
    if (!mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Impossible d’ouvrir Google Maps.")),
    );
  }

  Widget _buildInformation(BuildContext context) {
    // Apparence. BuildContext situe la page dans l'application.
    // Theme.of utilise ce contexte pour reprendre le style du catalogue.
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final product = widget.product;
    // La condition ternaire choisit le texte selon la disponibilité du produit.
    final availability = product.isAvailable ? 'Disponible' : 'Indisponible';

    // Column présente les informations les unes sous les autres.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                product.name,
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: colors.secondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: _isFavorite
                  ? 'Retirer des favoris'
                  : 'Ajouter aux favoris',
              isSelected: _isFavorite,
              onPressed: _toggleFavorite,
              icon: const Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite, color: colors.error),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // L'interpolation insère le prix dans le texte.
        // toStringAsFixed(2) affiche deux décimales, par exemple 8.00 DT.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: colors.tertiary.withValues(alpha: 0.24),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${product.price.toStringAsFixed(2)} DT',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colors.secondary,
            ),
          ),
        ),
        // SizedBox ajoute un espace vertical pour aérer les détails.
        const SizedBox(height: 18),
        Text(product.description, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 20),
        Card(
          margin: EdgeInsets.zero,
          color: colors.surface,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            // Wrap répartit les informations sur plusieurs lignes si nécessaire.
            child: Wrap(
              spacing: 20,
              runSpacing: 14,
              children: [
                _fact(
                  context,
                  Icons.eco_outlined,
                  'Catégorie',
                  product.category,
                ),
                _fact(context, Icons.place_outlined, 'Lieu', product.location),
                _fact(
                  context,
                  Icons.inventory_2_outlined,
                  'Disponibilité',
                  availability,
                  valueColor: product.isAvailable
                      ? colors.primary
                      : colors.error,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Les boutons ouvrent le formulaire ou la demande de confirmation.
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: _editProduct,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Modifier'),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.error,
                side: BorderSide(color: colors.error),
              ),
              onPressed: _deleteProduct,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Supprimer'),
            ),
            OutlinedButton.icon(
              onPressed: _openMap,
              icon: const Icon(Icons.map_outlined),
              label: const Text('Voir sur Google Maps'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _fact(
    BuildContext context,
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 22),
        const SizedBox(width: 8),
        // Flexible laisse la valeur revenir à la ligne si elle est longue.
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              Text(
                value,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: valueColor ?? theme.colorScheme.secondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Structure principale de la page et retour au catalogue.
    return LayoutBuilder(
      builder: (context, constraints) {
        return Row(
          children: [
            if (constraints.maxWidth >= 1180)
              MarketSidebar(onProducts: () => Navigator.pop(context)),
            Expanded(
              child: Scaffold(
                appBar: AppBar(
                  // Navigator.pop retire la page de détails de la pile des écrans.
                  // pop ferme cette page et affiche à nouveau le catalogue.
                  leading: BackButton(onPressed: () => Navigator.pop(context)),
                  title: const Text('Détails du produit'),
                ),
                // SafeArea garde le contenu à distance des zones système, comme une encoche.
                body: SafeArea(
                  // SingleChildScrollView permet de lire une longue description sur un petit écran.
                  child: SingleChildScrollView(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1160),
                        // Padding laisse de l'espace autour du contenu.
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: LayoutBuilder(builder: _buildLayout),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLayout(BuildContext context, BoxConstraints constraints) {
    // LayoutBuilder mesure l'espace disponible, après la barre latérale.
    final product = widget.product;
    final photo = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: ProductImage(
            imagePath: product.imagePath,
            imageBytes: product.imageBytes,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.contain,
            framed: true,
          ),
        ),
      ),
    );
    final information = _buildInformation(context);

    // Sur écran large, Row place la photo à gauche des informations.
    if (constraints.maxWidth >= 640) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: photo),
          const SizedBox(width: 28),
          Expanded(child: information),
        ],
      );
    }

    // Sur mobile, Column place la photo au-dessus des informations.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [photo, const SizedBox(height: 20), information],
    );
  }
}
