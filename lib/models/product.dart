import 'dart:typed_data';

/// Représente un produit proposé sur AgriMarket.
class Product {
  // Les attributs décrivent le produit, son prix et sa disponibilité.
  // Avec final, chaque attribut reçoit sa valeur une seule fois.
  final String name;
  final double price;
  final String description;
  final String category;
  final String imagePath;
  // Les octets de la galerie restent en mémoire pendant l'utilisation de l'application.
  final Uint8List? imageBytes;
  final bool isAvailable;
  final String location;

  // Le constructeur crée un produit avec les valeurs fournies.
  // required rend chaque paramètre obligatoire.
  // this désigne le produit créé. this.name place la valeur reçue dans son attribut name.
  Product({
    required this.name,
    required this.price,
    required this.description,
    required this.category,
    required this.imagePath,
    this.imageBytes,
    required this.isAvailable,
    required this.location,
  });
}
