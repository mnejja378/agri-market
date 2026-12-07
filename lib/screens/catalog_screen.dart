import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../widgets/market_sidebar.dart';
import '../widgets/product_card.dart';
import 'add_product.dart';
import 'product_details.dart';

enum _ProductAction { edit, delete }

// État du catalogue. StatefulWidget permet de conserver la liste entre les reconstructions.
class CatalogScreen extends StatefulWidget {
  // Le constructeur crée l'écran. Son état contient les données du catalogue.
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  // Liste des produits du catalogue.
  final List<Product> _products = [
    Product(
      name: 'Tomatoes',
      price: 3.50,
      description: 'Tomates fraîches.',
      category: 'Légumes',
      imagePath: 'assets/images/tomatoes.jpg',
      isAvailable: true,
      location: 'Nabeul',
    ),
    Product(
      name: 'Olives',
      price: 8.00,
      description: 'Olives vertes.',
      category: 'Épicerie',
      imagePath: 'assets/images/olives.jpg',
      isAvailable: false,
      location: 'Sfax',
    ),
    Product(
      name: 'Oranges',
      price: 4.25,
      description: 'Oranges de saison.',
      category: 'Fruits',
      imagePath: 'assets/images/oranges.jpg',
      isAvailable: true,
      location: 'Béni Khalled',
    ),
  ];

  final Set<Product> _favorites = {};
  String _query = '';
  String _category = '';
  bool? _available;
  bool _showFavorites = false;

  Future<void> _addProduct() async {
    // Un formulaire sans produit permet de saisir un nouveau produit.
    final product = await Navigator.push<Product>(
      context,
      MaterialPageRoute<Product>(builder: (context) => const AddProduct()),
    );
    // Annuler renvoie null et laisse le catalogue intact.
    if (!mounted || product == null) return;
    setState(() => _products.add(product));
    _showMessage('Produit ajouté.');
  }

  Future<void> _openProduct(Product product) async {
    // Navigator.push ajoute la page de détails à la pile des écrans.
    // push ouvre une nouvelle page avec le produit sélectionné.
    final result = await Navigator.push<ProductDetailsResult>(
      context,
      // MaterialPageRoute construit la page avec une transition Material.
      MaterialPageRoute<ProductDetailsResult>(
        // On passe le même objet Product aux détails.
        builder: (context) => ProductDetails(
          product: product,
          isFavorite: _favorites.contains(product),
          onFavoriteChanged: (favorite) => _setFavorite(product, favorite),
        ),
      ),
    );
    // Un retour simple depuis les détails ne change rien.
    if (!mounted || result == null) return;
    _applyUpdate(product, result.updatedProduct);
  }

  void _setFavorite(Product product, bool favorite) {
    // Les cartes et les détails utilisent la même liste de favoris.
    setState(() {
      if (favorite) {
        _favorites.add(product);
      } else {
        _favorites.remove(product);
      }
    });
  }

  void _toggleCardFavorite(Product product) {
    final favorite = !_favorites.contains(product);
    _setFavorite(product, favorite);
    _showMessage(favorite ? 'Ajouté aux favoris.' : 'Retiré des favoris.');
  }

  Future<void> _showProductActions(Product product) async {
    // Le menu renvoie l'action choisie après s'être fermé.
    final action = await showModalBottomSheet<_ProductAction>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Modifier'),
              onTap: () => Navigator.pop(sheetContext, _ProductAction.edit),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Supprimer'),
              onTap: () => Navigator.pop(sheetContext, _ProductAction.delete),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;

    // Les actions réutilisent le formulaire et la confirmation existants.
    switch (action) {
      case _ProductAction.edit:
        await _editProduct(product);
      case _ProductAction.delete:
        await _deleteProduct(product);
    }
  }

  Future<void> _editProduct(Product product) async {
    final updated = await Navigator.push<Product>(
      context,
      MaterialPageRoute<Product>(
        builder: (context) => AddProduct(product: product),
      ),
    );
    if (!mounted || updated == null) return;
    _applyUpdate(product, updated);
  }

  Future<void> _deleteProduct(Product product) async {
    final confirmed = await confirmProductDeletion(context, product);
    if (!mounted || !confirmed) return;
    _applyUpdate(product, null);
  }

  void _applyUpdate(Product original, Product? updated) {
    // L'objet d'origine permet de retrouver le produit même si la grille est filtrée.
    final index = _products.indexOf(original);
    if (index == -1) return;
    // setState reconstruit la liste après remplacement ou suppression.
    setState(() {
      final wasFavorite = _favorites.remove(original);
      if (updated == null) {
        _products.removeAt(index);
      } else {
        _products[index] = updated;
        if (wasFavorite) _favorites.add(updated);
      }
    });
    _showMessage(updated == null ? 'Produit supprimé.' : 'Produit modifié.');
  }

  void _showMessage(String message) {
    // La SnackBar confirme la dernière opération réussie.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _sidebar(BuildContext context, {required bool inDrawer}) {
    void closeDrawer() {
      if (inDrawer) Navigator.pop(context);
    }

    return MarketSidebar(
      showFavorites: _showFavorites,
      onProducts: () {
        closeDrawer();
        setState(() => _showFavorites = false);
      },
      onAdd: () {
        closeDrawer();
        _addProduct();
      },
      onFavorites: () {
        closeDrawer();
        setState(() => _showFavorites = true);
      },
    );
  }

  Widget _welcome(BuildContext context) {
    final theme = Theme.of(context);
    // Le dégradé garde le texte lisible devant la photo du paysage agricole.
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          const Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.72,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/field.jpg'),
                      fit: BoxFit.cover,
                      alignment: Alignment(0, 0.12),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 23),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFF8FAF5),
                  Color(0xFFF8FAF5),
                  Color(0x3DF8FAF5),
                ],
                stops: [0, 0.45, 1],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bienvenue sur AgriMarket',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 5),
                const Text('La marketplace des produits agricoles locaux'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _catalogue(BuildContext context, double width) {
    final theme = Theme.of(context);
    final columns = width >= 1000
        ? 3
        : width >= 590
        ? 2
        : 1;
    final categories = _products.map((product) => product.category).toSet();
    if (_category.isNotEmpty) categories.add(_category);
    final query = _query.trim().toLowerCase();

    // Les compteurs suivent la recherche, la catégorie et la vue des favoris.
    final matches = _products.where((product) {
      final text = '${product.name} ${product.description} ${product.location}'
          .toLowerCase();
      return (!_showFavorites || _favorites.contains(product)) &&
          (_category.isEmpty || product.category == _category) &&
          text.contains(query);
    }).toList();
    final availableCount = matches
        .where((product) => product.isAvailable)
        .length;
    final visible = matches
        .where(
          (product) => _available == null || product.isAvailable == _available,
        )
        .toList();

    return ListView(
      padding: EdgeInsets.fromLTRB(
        width >= 590 ? 24 : 16,
        16,
        width >= 590 ? 24 : 16,
        88,
      ),
      children: [
        _welcome(context),
        const SizedBox(height: 16),
        // Wrap laisse les filtres passer à la ligne sur un écran étroit.
        Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: width >= 590 ? 260 : double.infinity,
              child: SearchBar(
                hintText: 'Rechercher un produit…',
                leading: const Icon(Icons.search),
                onChanged: (value) => setState(() => _query = value),
                elevation: const WidgetStatePropertyAll(0),
                backgroundColor: const WidgetStatePropertyAll(Colors.white),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0xFFDDE6DA)),
                  ),
                ),
                constraints: const BoxConstraints(minHeight: 46),
              ),
            ),
            Container(
              constraints: const BoxConstraints(maxWidth: 240),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFDDE6DA)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _category,
                  isExpanded: true,
                  icon: const Icon(Icons.expand_more),
                  onChanged: (value) {
                    if (value != null) setState(() => _category = value);
                  },
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Row(
                        children: [
                          Icon(Icons.filter_alt_outlined, size: 18),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Toutes les catégories',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (final category in categories)
                      DropdownMenuItem(
                        value: category,
                        child: Text(category, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                ),
              ),
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _availabilityChip('Tous (${matches.length})', null),
                _availabilityChip('Disponibles ($availableCount)', true),
                _availabilityChip(
                  'Indisponibles (${matches.length - availableCount})',
                  false,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (_showFavorites) ...[
          Text('Favoris', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
        ],
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(
                _showFavorites && _favorites.isEmpty
                    ? 'Aucun produit favori.'
                    : 'Aucun produit ne correspond aux filtres.',
              ),
            ),
          )
        else
          // Construction dynamique des cartes de produits.
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              mainAxisExtent: 320,
            ),
            itemCount: visible.length,
            itemBuilder: (context, index) {
              // On lit le produit à cet index pour le transmettre à sa carte.
              final product = visible[index];
              return ProductCard(
                product: product,
                isFavorite: _favorites.contains(product),
                // La carte déclenche cette action quand on la touche.
                onTap: () => _openProduct(product),
                onDoubleTap: () => _toggleCardFavorite(product),
                onLongPress: () => _showProductActions(product),
                onEdit: () => _editProduct(product),
                onDelete: () => _deleteProduct(product),
              );
            },
          ),
      ],
    );
  }

  Widget _availabilityChip(String label, bool? value) {
    final colors = Theme.of(context).colorScheme;
    final selected = _available == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: colors.primary,
      backgroundColor: colors.surface,
      labelStyle: TextStyle(
        color: selected ? Colors.white : colors.secondary,
        fontWeight: FontWeight.w700,
      ),
      onSelected: (_) => setState(() => _available = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Structure principale de la page.
    return LayoutBuilder(
      builder: (context, constraints) {
        final showSidebar = constraints.maxWidth >= 960;
        return Scaffold(
          appBar: showSidebar ? null : AppBar(title: const Text('AgriMarket')),
          drawer: showSidebar
              ? null
              : Drawer(
                  width: MarketSidebar.width,
                  child: Builder(
                    builder: (context) => _sidebar(context, inDrawer: true),
                  ),
                ),
          // Le bouton flottant ouvre le formulaire d'ajout.
          floatingActionButton: FloatingActionButton(
            onPressed: _addProduct,
            tooltip: 'Ajouter un produit',
            child: const Icon(Icons.add),
          ),
          body: SafeArea(
            child: Row(
              children: [
                if (showSidebar) _sidebar(context, inDrawer: false),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, content) =>
                        _catalogue(context, content.maxWidth),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
