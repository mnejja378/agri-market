import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../widgets/market_page.dart';
import '../widgets/product_image.dart';

// Le même formulaire sert à ajouter un produit ou à modifier un produit existant.
class AddProduct extends StatefulWidget {
  const AddProduct({super.key, this.product, this.navigation});

  final Product? product;
  final MarketNavigation? navigation;

  @override
  State<AddProduct> createState() => _AddProductState();
}

class _AddProductState extends State<AddProduct> {
  static const _categories = ['Légumes', 'Épicerie', 'Fruits'];

  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;
  late String _category;
  late bool _isAvailable;
  late String _imagePath;
  Uint8List? _imageBytes;

  bool _isPickingPhoto = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    // Les contrôleurs préremplissent les champs si un produit est fourni.
    _nameController = TextEditingController(text: product?.name);
    _priceController = TextEditingController(text: product?.price.toString());
    _descriptionController = TextEditingController(text: product?.description);
    _locationController = TextEditingController(text: product?.location);
    // En création, on sélectionne la première catégorie et on coche la disponibilité.
    _category = product?.category ?? _categories.first;
    _isAvailable = product?.isAvailable ?? true;
    // Le formulaire commence avec la photo du produit en cours de modification.
    _imagePath = product?.imagePath ?? '';
    _imageBytes = product?.imageBytes;
  }

  @override
  void dispose() {
    // On libère les contrôleurs quand le formulaire quitte l'écran.
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    // setState affiche le message sous les champs.
    setState(() => _error = message);
  }

  Future<void> _pickImage() async {
    // On attend la fin de la sélection avant d'autoriser une autre action photo.
    setState(() => _isPickingPhoto = true);
    try {
      // ImageSource.gallery ouvre le sélecteur d'images de la plateforme.
      final XFile? file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
      );
      if (file == null || !mounted) return;

      // Les octets de XFile s'affichent avec Image.memory sur Chrome et Android.
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      // La nouvelle photo remplace celle qui se trouvait dans le formulaire.
      _imagePath = '';
      _imageBytes = bytes;
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Impossible de lire l'image sélectionnée."),
        ),
      );
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  void _removePhoto() {
    // Effacer les deux sources empêche l'ancienne photo de revenir à l'enregistrement.
    setState(() {
      _imagePath = '';
      _imageBytes = null;
    });
  }

  void _save() {
    // text lit la saisie et trim retire les espaces aux extrémités.
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    final location = _locationController.text.trim();
    if (name.isEmpty || description.isEmpty || location.isEmpty) {
      _showError('Renseignez le nom, la description et le lieu.');
      return;
    }

    // tryParse accepte un nombre sans lever d'erreur si la saisie est invalide.
    final price = double.tryParse(
      _priceController.text.trim().replaceAll(',', '.'),
    );
    if (price == null || !price.isFinite || price <= 0) {
      _showError('Saisissez un prix strictement positif.');
      return;
    }

    // On enregistre la photo du formulaire, qui peut être vide.
    final product = Product(
      name: name,
      price: price,
      description: description,
      category: _category,
      imagePath: _imagePath,
      imageBytes: _imageBytes,
      isAvailable: _isAvailable,
      location: location,
    );
    // pop renvoie le produit à l'écran qui a ouvert le formulaire.
    Navigator.pop(context, product);
  }

  Widget _buildPhoto() {
    final hasPhoto = _imagePath.isNotEmpty || _imageBytes != null;
    return Column(
      children: [
        // L'aperçu centré rétrécit sur mobile et contient la photo entière.
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: ProductImage(
                imagePath: _imagePath,
                imageBytes: _imageBytes,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.contain,
                framed: true,
              ),
            ),
          ),
        ),
        // Wrap place les boutons sur plusieurs lignes si l'espace est insuffisant.
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: _isPickingPhoto ? null : _pickImage,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Choisir une photo'),
            ),
            if (hasPhoto)
              TextButton(
                onPressed: _isPickingPhoto ? null : _removePhoto,
                child: const Text('Supprimer la photo'),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Une catégorie existante reste proposée même si elle ne figure pas dans la liste.
    final categories = {..._categories, ?widget.product?.category};
    final theme = Theme.of(context);

    // Le cadre commun garde la navigation disponible pendant la saisie.
    return MarketPage(
      title: widget.product == null
          ? 'Ajouter un produit'
          : 'Modifier le produit',
      navigation: widget.navigation,
      content: Center(
        // Le formulaire reste centré et ne s'étale pas sur les grands écrans.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Padding(
            padding: const EdgeInsets.all(16),
            // Une carte blanche regroupe les champs dans le formulaire centré.
            child: Card(
              margin: EdgeInsets.zero,
              color: theme.colorScheme.surface,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: LayoutBuilder(
                  builder: (context, bounds) {
                    // L’aperçu montre la photo qui sera affichée après l’enregistrement.
                    final photo = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Photo (facultative)',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        _buildPhoto(),
                      ],
                    );
                    final fields = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Chaque champ est relié au contrôleur qui fournit sa valeur.
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nom',
                            prefixIcon: Icon(Icons.eco_outlined),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _priceController,
                          decoration: const InputDecoration(
                            labelText: 'Prix (DT)',
                            prefixIcon: Icon(Icons.payments_outlined),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _descriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            prefixIcon: Icon(Icons.notes_outlined),
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _locationController,
                          decoration: const InputDecoration(
                            labelText: 'Lieu',
                            prefixIcon: Icon(Icons.place_outlined),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text('Catégorie', style: theme.textTheme.titleMedium),
                        // RadioGroup garde une seule catégorie sélectionnée.
                        RadioGroup<String>(
                          groupValue: _category,
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _category = value);
                            }
                          },
                          child: Column(
                            children: [
                              for (final category in categories)
                                RadioListTile<String>(
                                  value: category,
                                  title: Text(category),
                                ),
                            ],
                          ),
                        ),
                        // La case change la disponibilité dans l'état du formulaire.
                        CheckboxListTile(
                          title: const Text('Disponible'),
                          value: _isAvailable,
                          onChanged: (value) =>
                              setState(() => _isAvailable = value ?? false),
                        ),
                        if (_error != null)
                          Text(
                            _error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        const SizedBox(height: 16),
                        // Enregistrer valide la saisie. Annuler ferme sans renvoyer de produit.
                        FilledButton.icon(
                          onPressed: _isPickingPhoto ? null : _save,
                          icon: const Icon(Icons.check),
                          label: const Text('Enregistrer'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Annuler'),
                        ),
                      ],
                    );
                    // La photo reste à gauche sur grand écran et au-dessus sur mobile.
                    if (bounds.maxWidth >= 620) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: photo),
                          const SizedBox(width: 24),
                          Expanded(child: fields),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [photo, const SizedBox(height: 16), fields],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
