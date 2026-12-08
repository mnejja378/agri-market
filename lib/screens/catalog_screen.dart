import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../services/catalog_storage.dart';
import '../widgets/market_page.dart';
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
  // Ces produits servent uniquement lorsqu'aucune sauvegarde n'existe.
  List<Product> _defaultProducts() => [
    Product(
      name: 'Tomates',
      price: 3.50,
      description: 'Tomates fraîches.',
      category: 'Légumes',
      imagePath: 'assets/images/reference-tomatoes.jpg',
      isAvailable: true,
      location: 'Nabeul',
    ),
    Product(
      name: 'Olives',
      price: 8.00,
      description: 'Olives vertes.',
      category: 'Épicerie',
      imagePath: 'assets/images/reference-olives.jpg',
      isAvailable: false,
      location: 'Sfax',
    ),
    Product(
      name: 'Oranges',
      price: 4.25,
      description: 'Oranges de saison.',
      category: 'Fruits',
      imagePath: 'assets/images/reference-oranges.jpg',
      isAvailable: true,
      location: 'Béni Khalled',
    ),
    Product(
      name: 'Pommes de terre',
      price: 2.20,
      description: 'Pommes de terre de saison.',
      category: 'Légumes',
      imagePath: 'assets/images/reference-potatoes.jpg',
      isAvailable: true,
      location: 'Kairouan',
    ),
    Product(
      name: 'Carottes',
      price: 2.90,
      description: 'Carottes fraîches.',
      category: 'Légumes',
      imagePath: 'assets/images/reference-carrots.jpg',
      isAvailable: true,
      location: 'Menzel Bouzelfa',
    ),
    Product(
      name: 'Pommes',
      price: 5.00,
      description: 'Pommes rouges.',
      category: 'Fruits',
      imagePath: 'assets/images/reference-apples.jpg',
      isAvailable: true,
      location: 'Zaghouan',
    ),
    Product(
      name: 'Oignons',
      price: 1.80,
      description: 'Oignons rouges.',
      category: 'Légumes',
      imagePath: 'assets/images/reference-onions.jpg',
      isAvailable: false,
      location: 'Sfax',
    ),
    Product(
      name: 'Concombres',
      price: 3.00,
      description: 'Concombres frais.',
      category: 'Légumes',
      imagePath: 'assets/images/reference-cucumbers.jpg',
      isAvailable: true,
      location: 'Nabeul',
    ),
  ];

  final List<Product> _products = [];
  final Set<Product> _favorites = {};
  final _storage = CatalogStorage();
  late final Future<void> _initialLoad;
  Future<void> _pendingSave = Future<void>.value();
  bool _isLoaded = false;
  bool _canSave = false;
  final _search = TextEditingController();
  final _category = ValueNotifier<String>('');
  bool _listView = false;
  bool? _available;
  bool _showFavorites = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(_refreshFilters);
    _category.addListener(_refreshFilters);
    _initialLoad = _restoreCatalogue();
  }

  Future<void> _restoreCatalogue() async {
    try {
      final saved = await _storage.load();
      if (!mounted) return;
      setState(() {
        _products.addAll(saved?.products ?? _defaultProducts());
        _favorites.addAll(saved?.favorites ?? const <Product>{});
        _canSave = true;
        _isLoaded = true;
      });
      if (saved == null) _saveCatalogue();
    } catch (_) {
      if (!mounted) return;
      // Une lecture en échec ne permet pas de remplacer une sauvegarde existante.
      setState(() => _isLoaded = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showMessage('Impossible de lire la sauvegarde locale.');
        }
      });
    }
  }

  void _saveCatalogue() {
    if (!_canSave) {
      _showMessage('Enregistrement local indisponible.');
      return;
    }
    // Chaque écriture reçoit une copie et attend la fin de la précédente.
    final snapshot = CatalogData(List.of(_products), Set.of(_favorites));
    _pendingSave = _pendingSave.then((_) async {
      try {
        await _storage.save(snapshot);
      } catch (_) {
        if (mounted) _showMessage('Impossible d’enregistrer les changements.');
      }
    });
  }

  void _refreshFilters() => setState(() {});

  @override
  void dispose() {
    _search.dispose();
    _category.dispose();
    super.dispose();
  }

  MarketNavigation get _navigation => MarketNavigation(
    onProducts: () => _showCatalog(favorites: false),
    onAdd: () {
      Navigator.popUntil(context, (route) => route.isFirst);
      _addProduct();
    },
    onFavorites: () => _showCatalog(favorites: true),
    showFavorites: _showFavorites,
    toolbar: MarketToolbar(
      search: _search,
      category: _category,
      categories: _products.map((product) => product.category).toSet(),
    ),
  );

  void _showCatalog({required bool favorites}) {
    Navigator.popUntil(context, (route) => route.isFirst);
    setState(() => _showFavorites = favorites);
  }

  Future<void> _addProduct() async {
    await _initialLoad;
    if (!mounted) return;
    // Un formulaire sans produit permet de saisir un nouveau produit.
    final product = await Navigator.push<Product>(
      context,
      MaterialPageRoute<Product>(builder: (context) => AddProduct(navigation: _navigation)),
    );
    // Annuler renvoie null et laisse le catalogue intact.
    if (!mounted || product == null) return;
    setState(() => _products.add(product));
    _showMessage('Produit ajouté.');
    _saveCatalogue();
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
          navigation: _navigation,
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
    _saveCatalogue();
  }

  void _toggleCardFavorite(Product product) {
    final favorite = !_favorites.contains(product);
    _showMessage(favorite ? 'Ajouté aux favoris.' : 'Retiré des favoris.');
    _setFavorite(product, favorite);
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
        builder: (context) => AddProduct(product: product, navigation: _navigation),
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
    _saveCatalogue();
  }

  void _showMessage(String message) {
    // La SnackBar confirme la dernière opération réussie.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _catalogue(BuildContext context, double width) {
    if (!_isLoaded) return const SizedBox.shrink();
    // Le nombre de colonnes dépend de l'espace restant après le menu.
    final columns = _listView ? 1 : width >= 900 ? 4 : width >= 690 ? 2 : width >= 520 ? 2 : 1;
    final query = _search.text.trim().toLowerCase();
    final category = _category.value;

    // Les compteurs reflètent la recherche et les filtres du catalogue réel.
    final matches = _products.where((product) {
      final text = '${product.name} ${product.description} ${product.location}'
          .toLowerCase();
      return (!_showFavorites || _favorites.contains(product)) &&
          (category.isEmpty || product.category == category) &&
          text.contains(query);
    }).toList();
    final availableCount = matches.where((product) => product.isAvailable).length;
    final visible = matches.where(
      (product) => _available == null || product.isAvailable == _available,
    ).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 9),
        if (_showFavorites)
          Text('Produits favoris', style: Theme.of(context).textTheme.titleLarge),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 5,
          children: [
            Wrap(
              spacing: 7,
              runSpacing: 4,
              children: [
                _availabilityChip('Tous (${matches.length})', null),
                _availabilityChip('Disponibles ($availableCount)', true),
                _availabilityChip('Indisponibles (${matches.length - availableCount})', false),
              ],
            ),
            _viewControls(context),
          ],
        ),
        const SizedBox(height: 10),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 36),
            child: Center(
              child: Text(
                _showFavorites && _favorites.isEmpty
                    ? 'Aucun produit favori.'
                    : 'Aucun produit ne correspond aux filtres.',
              ),
            ),
          )
        else
          // La grille et la liste utilisent les mêmes actions et la même carte.
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 11,
              mainAxisSpacing: 10,
              mainAxisExtent: (_listView ? 114 : 164) + MediaQuery.textScalerOf(context).scale(17),
            ),
            itemCount: visible.length,
            itemBuilder: (context, index) {
              final product = visible[index];
              return ProductCard(
                product: product,
                listLayout: _listView,
                isFavorite: _favorites.contains(product),
                onTap: () => _openProduct(product),
                onDoubleTap: () => _toggleCardFavorite(product),
                onLongPress: () => _showProductActions(product),
                onFavorite: () => _toggleCardFavorite(product),
                onEdit: () => _editProduct(product),
                onDelete: () => _deleteProduct(product),
              );
            },
          ),
      ],
    );
  }

  Widget _viewControls(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      shape: const StadiumBorder(side: BorderSide(color: Color(0xFFE8ECE7))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final list in [false, true])
            IconButton(
              tooltip: list ? 'Vue liste' : 'Vue grille',
              isSelected: _listView == list,
              onPressed: () => setState(() => _listView = list),
              icon: Icon(list ? Icons.format_list_bulleted : Icons.grid_view_rounded),
              iconSize: 19,
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(
                shape: const StadiumBorder(),
                backgroundColor: _listView == list ? colors.primary : Colors.white,
                foregroundColor: _listView == list ? Colors.white : colors.onSurface,
              ),
            ),
        ],
      ),
    );
  }

  Widget _availabilityChip(String label, bool? value) {
    final colors = Theme.of(context).colorScheme;
    final selected = _available == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      shape: const StadiumBorder(),
      side: const BorderSide(color: Color(0xFFE8ECE7)),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      selectedColor: colors.primary,
      backgroundColor: colors.surface,
      labelStyle: TextStyle(
        color: selected ? Colors.white : colors.onSurface,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => setState(() => _available = value),
    );
  }

  @override
  Widget build(BuildContext context) => MarketPage(
    navigation: _navigation,
    floatingActionButton: FloatingActionButton.small(
      onPressed: _addProduct,
      tooltip: 'Ajouter un produit',
      child: const Icon(Icons.add),
    ),
    content: LayoutBuilder(
      builder: (context, bounds) => _catalogue(context, bounds.maxWidth),
    ),
  );
}
