# AgriMarket

AgriMarket est une application Flutter de gestion d’un catalogue de produits agricoles. Elle permet de consulter les produits, de repérer ceux qui sont disponibles et de mettre à jour les fiches du catalogue. Le projet sert aussi de support pédagogique pour la navigation, les formulaires et la gestion de l’état dans Flutter. Le code contient des commentaires explicatifs en français.

Le catalogue démarre avec des produits de démonstration. Les modifications et les favoris sont conservés en mémoire pendant la session.

## Fonctionnalités

- Consulter les photos, descriptions, prix en dinars tunisiens (DT), catégories, lieux et disponibilités.
- Rechercher un produit par nom, description ou lieu, puis filtrer par catégorie, disponibilité ou favoris.
- Ajouter, modifier et supprimer des produits. Une confirmation est demandée avant la suppression.
- Choisir ou retirer une photo depuis la galerie lors de l’édition d’une fiche.
- Interagir avec les cartes du catalogue. Un appui simple ouvre la fiche, un double appui bascule le favori et un appui long ouvre le menu d’actions.
- Ouvrir une recherche Google Maps à partir du lieu indiqué sur la fiche.
- Consulter le catalogue et les fiches dans une mise en page qui s’adapte à la largeur de l’écran.

## Technologies

| Technologie | Rôle |
| --- | --- |
| Flutter et Dart | Interface multiplateforme et logique de l’application. Le projet déclare la contrainte Dart `^3.14.0`. |
| `material_ui` et `cupertino_icons` | Composants d’interface Material et bibliothèque d’icônes Cupertino. |
| `image_picker` | Sélection de photos dans la galerie. |
| `url_launcher` | Ouverture du lien de recherche Google Maps. |
| `flutter_test` et `flutter_lints` | Tests de widgets et règles d’analyse statique. |
| Gradle et SDK Android | Compilation et génération de l’APK. |

## Architecture et structure

Le modèle `Product` décrit les données d’une fiche. L’écran du catalogue gère la liste des produits, les favoris et les filtres. Le formulaire et l’écran de détails transmettent au catalogue les résultats des actions par la navigation Flutter. Les cartes, les images et la barre latérale sont des widgets réutilisables.

```text
lib/
├── main.dart                  Point d’entrée et thème de l’application
├── models/
│   └── product.dart           Modèle de produit
├── screens/
│   ├── catalog_screen.dart    Catalogue, filtres et favoris
│   ├── product_details.dart   Fiche, actions sur le produit et lien Maps
│   └── add_product.dart       Formulaire d’ajout et de modification
└── widgets/
    ├── market_sidebar.dart    Barre latérale
    ├── product_card.dart      Carte du catalogue et interactions
    └── product_image.dart     Affichage des images de produits
assets/images/                 Photos intégrées à l’application
test/widget_test.dart          Tests de widgets
android/                       Configuration de la compilation Android
pubspec.yaml                   Dépendances et déclaration des ressources
```

## Installation et exécution

Installez le SDK Flutter et ajoutez son dossier `bin` au `PATH`. Pour exécuter l’application sur Android, configurez aussi le SDK Android et un émulateur, ou connectez un appareil avec le débogage USB activé.

Depuis la racine du projet, vérifiez l’environnement, récupérez les dépendances et lancez l’application sur un appareil disponible.

```bash
flutter doctor
flutter pub get
flutter devices
flutter run
```

Si plusieurs appareils sont disponibles, utilisez `flutter run -d <identifiant>` avec un identifiant fourni par `flutter devices`.

## Génération de l’APK Android

Une fois l’environnement Android configuré, lancez la compilation de débogage depuis la racine du projet.

```bash
flutter build apk --debug
```

L’APK est généré dans `build/app/outputs/flutter-apk/app-debug.apk`. Pour l’installer sur un appareil Android connecté, exécutez `adb install -r build/app/outputs/flutter-apk/app-debug.apk`.

## Validation

Résultats de la dernière vérification du projet.

| Commande | Résultat |
| --- | --- |
| `flutter analyze` | Aucune anomalie détectée. |
| `flutter test` | Les 12 tests ont réussi. |
| `flutter build apk --debug` | APK de débogage généré avec succès. |

Les tests couvrent notamment les gestes sur les cartes, la recherche et les filtres, les favoris, la gestion des produits et de leurs photos, l’adaptation de la mise en page et l’ouverture de Google Maps.

## Crédits photographiques

- [Tomates](https://commons.wikimedia.org/wiki/File:Ripe_tomatoes.JPG) — Amtsga, CC0.
- [Olives](https://commons.wikimedia.org/wiki/File:NCI_2_green_olives.jpg) — Renee Comet / National Cancer Institute, domaine public aux États-Unis.
- [Oranges](https://commons.wikimedia.org/wiki/File:Orange-Fruit-Pieces.jpg) — Evan-Amos, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).
- [Paysage agricole de la bannière](https://commons.wikimedia.org/wiki/File:Green_field_in_valley_scenic_landscape.jpg) — Steve Hillebrand / U.S. Fish and Wildlife Service, domaine public.
