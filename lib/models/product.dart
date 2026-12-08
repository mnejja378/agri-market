import 'dart:convert';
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
  // Les photos de la galerie sont représentées par leurs octets.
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

  // JSON conserve le chemin des images locales et la photo importée en Base64.
  Map<String, Object?> toJson() {
    final bytes = imageBytes;
    return {
      'name': name,
      'price': price,
      'description': description,
      'category': category,
      'imagePath': imagePath,
      'imageBytes': bytes == null ? null : base64Encode(bytes),
      'isAvailable': isAvailable,
      'location': location,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final photo = json['imageBytes'] as String?;
    return Product(
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String,
      category: json['category'] as String,
      imagePath: json['imagePath'] as String,
      imageBytes: photo == null ? null : base64Decode(photo),
      isAvailable: json['isAvailable'] as bool,
      location: json['location'] as String,
    );
  }
}
