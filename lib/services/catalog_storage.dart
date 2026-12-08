import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class CatalogData {
  const CatalogData(this.products, this.favorites);

  final List<Product> products;
  final Set<Product> favorites;
}

class CatalogStorage {
  static const key = 'agrimarket.catalogue.v1';

  Future<CatalogData?> load() async {
    final preferences = await SharedPreferences.getInstance();
    // On relit la plateforme pour repartir de la dernière sauvegarde réussie.
    await preferences.reload();
    final saved = preferences.getString(key);
    // Une clé absente indique un premier lancement. La liste vide reste valide.
    if (saved == null) return null;

    final products = <Product>[];
    final favorites = <Product>{};
    for (final entry in jsonDecode(saved) as List<dynamic>) {
      final json = entry as Map<String, dynamic>;
      final product = Product.fromJson(json);
      products.add(product);
      if (json['isFavorite'] as bool) favorites.add(product);
    }
    return CatalogData(products, favorites);
  }

  Future<void> save(CatalogData data) async {
    // Une seule valeur conserve ensemble les produits, leurs photos et leurs favoris.
    final encoded = jsonEncode([
      for (final product in data.products)
        {...product.toJson(), 'isFavorite': data.favorites.contains(product)},
    ]);
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(key, encoded);
    if (!saved) throw StateError('La sauvegarde locale a échoué.');
  }
}
