import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:agri_market/main.dart';
import 'package:agri_market/models/product.dart';
import 'package:agri_market/screens/add_product.dart';
import 'package:agri_market/screens/product_details.dart';
import 'package:agri_market/widgets/product_card.dart';

Future<void> _tapCard(WidgetTester tester, Finder card) async {
  // On laisse passer le délai qui distingue le toucher simple du double toucher.
  await tester.tap(card);
  await tester.pump(kDoubleTapTimeout);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Le catalogue affiche les trois produits', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());

    // Le catalogue est visible dès le démarrage.
    expect(find.text('AgriMarket'), findsOneWidget);
    expect(find.byType(ProductCard), findsNWidgets(3));
    expect(find.text('Tomatoes'), findsOneWidget);
    expect(find.text('Olives'), findsOneWidget);
    expect(find.text('Oranges'), findsOneWidget);
    expect(find.text('3.50 DT'), findsOneWidget);
    expect(find.text('Légumes'), findsOneWidget);
    expect(find.text('Disponible'), findsNWidgets(2));
    expect(find.text('Indisponible'), findsOneWidget);
    // Les trois produits du catalogue ont chacun une photo locale.
    final images = tester.widgetList<Image>(find.byType(Image));
    expect(images.map((image) => (image.image as AssetImage).assetName), [
      'assets/images/tomatoes.jpg',
      'assets/images/olives.jpg',
      'assets/images/oranges.jpg',
    ]);
  });

  testWidgets(
    'Le double toucher ajoute et retire un favori sans ouvrir la carte',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const MyApp());
      final olives = find.text('Olives');
      final heart = find.byIcon(Icons.favorite);

      // Deux touchers rapprochés changent uniquement le favori.
      await tester.tap(olives);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(olives);
      await tester.pumpAndSettle();
      expect(find.byType(ProductDetails), findsNothing);
      expect(heart, findsOneWidget);
      expect(find.text('Ajouté aux favoris.'), findsOneWidget);

      await tester.tap(olives);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(olives);
      await tester.pumpAndSettle();
      expect(find.byType(ProductDetails), findsNothing);
      expect(heart, findsNothing);
      expect(find.text('Retiré des favoris.'), findsOneWidget);
    },
  );

  testWidgets('Un appui prolongé ouvre le menu et conserve la confirmation', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());
    final olives = find.text('Olives');

    await tester.longPress(olives);
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetails), findsNothing);
    expect(find.text('Supprimer'), findsOneWidget);
    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();
    expect(find.byType(AddProduct), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    // Supprimer ouvre le dialogue avant tout changement du catalogue.
    await tester.longPress(olives);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(olives, findsOneWidget);

    await tester.longPress(olives);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(olives, findsNothing);
  });

  testWidgets('Google Maps reçoit le lieu et un échec affiche un message', (
    tester,
  ) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    MethodCall? launch;
    var willOpen = true;
    // On simule la réponse du lanceur pour éviter d'ouvrir un site pendant le test.
    messenger.setMockMethodCallHandler(channel, (call) async {
      launch = call;
      return willOpen;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());
    await _tapCard(tester, find.text('Oranges'));

    final maps = find.text('Voir sur Google Maps');
    await tester.tap(maps);
    await tester.pumpAndSettle();
    expect(launch?.method, 'launch');
    final url = Uri.parse(launch!.arguments['url'] as String);
    expect(url.host, 'www.google.com');
    expect(url.path, '/maps/search/');
    expect(url.queryParameters, {'api': '1', 'query': 'Béni Khalled'});
    expect(find.byType(SnackBar), findsNothing);

    willOpen = false;
    await tester.tap(maps);
    await tester.pumpAndSettle();
    expect(find.text('Impossible d’ouvrir Google Maps.'), findsOneWidget);
  }, skip: kIsWeb);

  testWidgets('La grille et les filtres suivent la largeur et la recherche', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    await tester.pumpWidget(const MyApp());
    final grid = find.byType(GridView);
    int columns() =>
        (tester.widget<GridView>(grid).gridDelegate
                as SliverGridDelegateWithFixedCrossAxisCount)
            .crossAxisCount;
    expect(columns(), 3);

    // La catégorie et la disponibilité recalculent les compteurs.
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fruits').last);
    await tester.pumpAndSettle();
    expect(find.text('Tous (1)'), findsOneWidget);
    expect(find.byType(ProductCard), findsOneWidget);
    await tester.tap(find.text('Indisponibles (0)'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsNothing);
    await tester.tap(find.text('Tous (1)'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'sfax');
    await tester.pumpAndSettle();
    expect(find.text('Tous (0)'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'oranges');
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(800, 900));
    await tester.pumpAndSettle();
    expect(columns(), 2);
    await tester.binding.setSurfaceSize(const Size(390, 900));
    await tester.pumpAndSettle();
    expect(columns(), 1);
  });

  testWidgets('Un favori reste associé au produit après modification', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());

    await _tapCard(tester, find.text('Olives'));
    await tester.tap(find.byTooltip('Ajouter aux favoris'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favoris'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsOneWidget);
    await _tapCard(tester, find.byTooltip('Modifier Olives'));
    expect(find.byType(AddProduct), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Olives vertes');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.byType(AddProduct), findsNothing);
    expect(find.byType(ProductCard), findsOneWidget);
    expect(find.text('Olives vertes'), findsOneWidget);

    await _tapCard(tester, find.byTooltip('Supprimer Olives vertes'));
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Supprimer'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Aucun produit favori.'), findsOneWidget);
  });

  testWidgets('Modifier un produit conserve sa photo locale', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());

    await _tapCard(tester, find.text('Olives'));
    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();

    // L'aperçu du formulaire reprend la photo des olives.
    final preview = tester.widget<Image>(find.byType(Image));
    expect((preview.image as AssetImage).assetName, 'assets/images/olives.jpg');
    await tester.enterText(find.byType(TextField).first, 'Olives vertes');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.byType(AddProduct), findsNothing);
    await _tapCard(tester, find.text('Olives vertes'));
    final detailsImage = tester.widget<Image>(find.byType(Image));
    expect(
      (detailsImage.image as AssetImage).assetName,
      'assets/images/olives.jpg',
    );
  });

  testWidgets(
    'Une photo locale supprimée ne revient pas après enregistrement',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const MyApp());
      await _tapCard(tester, find.text('Olives'));
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();

      // On retire la photo locale puis on enregistre le produit tel quel.
      await tester.tap(find.text('Supprimer la photo'));
      await tester.pumpAndSettle();
      expect(find.text('Aucune photo'), findsOneWidget);
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();

      await _tapCard(tester, find.text('Olives'));
      final product = tester
          .widget<ProductDetails>(find.byType(ProductDetails))
          .product;
      expect(product.imagePath, isEmpty);
      expect(product.imageBytes, isNull);
      expect(find.text('Aucune photo'), findsOneWidget);
    },
  );

  testWidgets('Retirer une photo de galerie efface les octets du produit', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // On utilise les octets d'une vraie image pour représenter une photo de galerie.
    final photo = await tester.runAsync(
      () => rootBundle.load('assets/images/olives.jpg'),
    );
    final product = Product(
      name: 'Olives',
      price: 8,
      description: 'Olives vertes.',
      category: 'Épicerie',
      imagePath: 'assets/images/olives.jpg',
      imageBytes: photo!.buffer.asUint8List(
        photo.offsetInBytes,
        photo.lengthInBytes,
      ),
      isAvailable: true,
      location: 'Sfax',
    );
    Product? savedProduct;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              savedProduct = await Navigator.push<Product>(
                context,
                MaterialPageRoute<Product>(
                  builder: (context) => AddProduct(product: product),
                ),
              );
            },
            child: const Text('Ouvrir le formulaire'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ouvrir le formulaire'));
    await tester.pumpAndSettle();
    expect(tester.widget<Image>(find.byType(Image)).image, isA<MemoryImage>());
    await tester.tap(find.text('Supprimer la photo'));
    await tester.pumpAndSettle();
    expect(find.text('Aucune photo'), findsOneWidget);
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(savedProduct!.imageBytes, isNull);
    expect(savedProduct!.imagePath, isEmpty);
  });

  testWidgets('Les détails placent la photo selon la largeur disponible', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 800));
    await tester.pumpWidget(const MyApp());
    await tester.ensureVisible(find.text('Olives'));
    await tester.pumpAndSettle();
    await _tapCard(tester, find.text('Olives'));

    final image = find.byType(Image);
    final name = find.text('Olives');
    expect(
      tester.getBottomLeft(image).dy,
      lessThan(tester.getTopLeft(name).dy),
    );

    await tester.binding.setSurfaceSize(const Size(1100, 800));
    await tester.pumpAndSettle();
    expect(tester.getTopRight(image).dx, lessThan(tester.getTopLeft(name).dx));
    expect(tester.getSize(image).width, lessThanOrEqualTo(460));
    expect(tester.widget<Image>(image).fit, BoxFit.contain);
  });

  testWidgets('Une carte ouvre ses détails puis revient au catalogue', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());

    // Touchez les olives et attendez la fin de la transition.
    await _tapCard(tester, find.text('Olives'));

    expect(find.byType(ProductDetails), findsOneWidget);
    expect(find.text('Olives'), findsOneWidget);
    expect(find.text('8.00 DT'), findsOneWidget);
    expect(find.text('Olives vertes.'), findsOneWidget);
    expect(find.text('Épicerie'), findsOneWidget);
    expect(find.text('Sfax'), findsOneWidget);
    expect(find.text('Indisponible'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(ProductDetails), findsNothing);
    expect(find.byType(ProductCard), findsNWidgets(3));
  });

  testWidgets(
    'Le catalogue permet de créer, modifier et supprimer un produit',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const MyApp());

      // Annuler un ajout ne modifie pas le catalogue.
      await tester.tap(find.byTooltip('Ajouter un produit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsNWidgets(3));

      await tester.tap(find.byTooltip('Ajouter un produit'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextField);
      final save = find.text('Enregistrer');

      // Les champs requis et les prix invalides empêchent l'enregistrement.
      await tester.tap(save);
      await tester.pump();
      expect(
        find.text('Renseignez le nom, la description et le lieu.'),
        findsOneWidget,
      );
      await tester.enterText(fields.at(0), 'Dattes');
      await tester.enterText(fields.at(1), '0');
      await tester.enterText(fields.at(2), 'Dattes fraîches.');
      await tester.enterText(fields.at(3), 'Tozeur');
      await tester.tap(save);
      await tester.pump();
      expect(
        find.text('Saisissez un prix strictement positif.'),
        findsOneWidget,
      );

      await tester.enterText(fields.at(1), '7,50');
      await tester.tap(find.text('Fruits'));
      await tester.tap(find.text('Disponible'));
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('Produit ajouté.'), findsOneWidget);
      expect(find.byType(ProductCard), findsNWidgets(4));

      // La modification retrouve les valeurs saisies à la création.
      await _tapCard(tester, find.text('Dattes'));
      // Le produit créé sans photo affiche l'espace réservé dans ses détails.
      expect(find.text('Aucune photo'), findsOneWidget);
      final product = tester
          .widget<ProductDetails>(find.byType(ProductDetails))
          .product;
      expect(product.imagePath, isEmpty);
      expect(product.imageBytes, isNull);
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(fields.at(0)).controller!.text, 'Dattes');
      expect(tester.widget<TextField>(fields.at(1)).controller!.text, '7.5');
      expect(
        tester.widget<TextField>(fields.at(2)).controller!.text,
        'Dattes fraîches.',
      );
      expect(tester.widget<TextField>(fields.at(3)).controller!.text, 'Tozeur');
      expect(
        tester
            .widget<RadioGroup<String>>(find.byType(RadioGroup<String>))
            .groupValue,
        'Fruits',
      );
      expect(
        tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isFalse,
      );
      await tester.enterText(fields.at(0), 'Dattes Deglet Nour');
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('Produit modifié.'), findsOneWidget);
      expect(find.text('Dattes'), findsNothing);
      expect(find.byType(ProductCard), findsNWidgets(4));

      // La suppression attend la confirmation avant de retirer le produit.
      await _tapCard(tester, find.text('Dattes Deglet Nour'));
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.byType(ProductDetails), findsOneWidget);

      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Supprimer'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Produit supprimé.'), findsOneWidget);
      expect(find.text('Dattes Deglet Nour'), findsNothing);
      expect(find.byType(ProductCard), findsNWidgets(3));
    },
  );
}
