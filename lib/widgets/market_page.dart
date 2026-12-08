import 'package:material_ui/material_ui.dart';

import 'market_sidebar.dart';

// Le catalogue fournit les mêmes raccourcis aux écrans qu'il ouvre.
class MarketNavigation {
  const MarketNavigation({
    required this.onProducts,
    required this.onAdd,
    required this.onFavorites,
    required this.toolbar,
    this.showFavorites = false,
  });

  final VoidCallback onProducts;
  final VoidCallback onAdd;
  final VoidCallback onFavorites;
  final Widget toolbar;
  final bool showFavorites;
}

class MarketPage extends StatelessWidget {
  const MarketPage({
    super.key,
    required this.content,
    this.navigation,
    this.title,
    this.floatingActionButton,
  });

  final Widget content;
  final MarketNavigation? navigation;
  final String? title;
  final Widget? floatingActionButton;

  Widget _menu(BuildContext context, {bool drawer = false}) {
    final links = navigation;
    void follow(VoidCallback action) {
      if (drawer) Scaffold.of(context).closeDrawer();
      action();
    }

    return MarketSidebar(
      onProducts: () => follow(links?.onProducts ?? () => Navigator.pop(context)),
      onAdd: links == null ? null : () => follow(links.onAdd),
      onFavorites: links == null ? null : () => follow(links.onFavorites),
      showFavorites: links?.showFavorites ?? false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pageTitle = title;
    return LayoutBuilder(
      builder: (context, viewport) {
        final desktop = viewport.maxWidth >= MarketSidebar.desktopBreakpoint;
        return Scaffold(
          appBar: desktop || navigation == null
              ? null
              : AppBar(
                  title: const Text('AgriMarket'),
                  toolbarHeight: 48,
                ),
          drawer: desktop || navigation == null
              ? null
              : Drawer(
                  width: MarketSidebar.width,
                  child: Builder(builder: (context) => _menu(context, drawer: true)),
                ),
          floatingActionButton: floatingActionButton,
          body: SafeArea(
            child: Row(
              children: [
                if (desktop) _menu(context),
                Expanded(
                  child: Stack(
                    children: [
                      const Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 32,
                        child: MarketWaves(),
                      ),
                      Positioned.fill(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            desktop ? 26 : 14,
                            8,
                            desktop ? 26 : 14,
                            34,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (navigation case final links?) ...[
                                links.toolbar,
                                const SizedBox(height: 10),
                              ],
                              if (navigation != null) const MarketBanner(),
                              if (pageTitle != null)
                                Row(
                                  children: [
                                    BackButton(color: Theme.of(context).colorScheme.secondary),
                                    Expanded(
                                      child: Text(
                                        pageTitle,
                                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          color: Theme.of(context).colorScheme.secondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              content,
                            ],
                          ),
                        ),
                      ),
                    ],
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

class MarketToolbar extends StatelessWidget {
  const MarketToolbar({
    super.key,
    required this.search,
    required this.category,
    required this.categories,
  });

  final TextEditingController search;
  final ValueNotifier<String> category;
  final Set<String> categories;

  Widget _frame(Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xFFE4E7E2)),
      boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 4, offset: Offset(0, 2))],
    ),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, bounds) {
        final wide = bounds.maxWidth >= 660;
        final searchBox = _frame(
          TextField(
            controller: search,
            style: const TextStyle(fontSize: 14),
            decoration: const InputDecoration(
              hintText: 'Rechercher un produit...',
              prefixIcon: Icon(Icons.search, size: 21),
              prefixIconConstraints: BoxConstraints(minWidth: 40),
              filled: false,
              contentPadding: EdgeInsets.symmetric(vertical: 9, horizontal: 10),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        );
        final selector = SizedBox(
          width: wide ? 218 : 204,
          child: _frame(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ValueListenableBuilder<String>(
                valueListenable: category,
                builder: (context, selected, child) => DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selected,
                    isDense: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    isExpanded: true,
                    icon: const Icon(Icons.expand_more, size: 19),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.black87),
                    onChanged: (value) {
                      if (value != null) category.value = value;
                    },
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Row(
                          children: [
                            Icon(Icons.filter_alt_outlined, size: 18),
                            SizedBox(width: 7),
                            Expanded(child: Text('Toutes les catégories', overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      ),
                      for (final value in {...categories, if (selected.isNotEmpty) selected})
                        DropdownMenuItem(value: value, child: Text(value, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        // Ces pictogrammes figurent dans la maquette et restent décoratifs.
        const icons = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_none_rounded, size: 25, semanticLabel: 'Notifications'),
            SizedBox(width: 18),
            CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFFF0F1EF),
              foregroundColor: Colors.black87,
              child: Icon(Icons.person_outline, size: 22, semanticLabel: 'Profil'),
            ),
          ],
        );

        if (wide) {
          return Row(
            children: [
              Expanded(flex: 5, child: searchBox),
              const SizedBox(width: 22),
              selector,
              const Spacer(flex: 4),
              icons,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            searchBox,
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [selector, icons],
            ),
          ],
        );
      },
    );
  }
}

class MarketBanner extends StatelessWidget {
  const MarketBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, bounds) {
        final wide = bounds.maxWidth >= 680;
        final photo = wide ? 0.48 : 0.57;
        const features = [
          _BannerFeature(Icons.eco_outlined, 'Produits frais', 'Qualité locale'),
          _BannerFeature(Icons.verified_user_outlined, 'Producteurs locaux', 'Soutien aux agriculteurs'),
          _BannerFeature(Icons.local_shipping_outlined, 'Livraison rapide', 'Partout en Tunisie'),
        ];
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              const Positioned.fill(child: ColoredBox(color: Color(0xFFF4FAEB))),
              Positioned.fill(
                left: bounds.maxWidth * (1 - photo),
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/reference-field.jpg'),
                      fit: BoxFit.cover,
                      alignment: Alignment(0.55, 0.12),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: const [Color(0xFFF4FAEB), Color(0xFFF4FAEB), Color(0x00F4FAEB)],
                      stops: [0, wide ? 0.56 : 0.45, wide ? 0.75 : 0.78],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                width: bounds.maxWidth * 0.72,
                height: 32,
                child: const MarketWaves(bright: true),
              ),
              const Positioned(
                top: -9,
                left: -4,
                child: MarketLeaf(size: 57),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: wide ? 86 : 116),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(wide ? 42 : 15, 12, 10, 12),
                  // Les arguments du bandeau passent à la ligne si le texte manque de place.
                  child: wide
                      ? const Wrap(
                          spacing: 28,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: features,
                        )
                      : const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 4,
                          children: features,
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BannerFeature extends StatelessWidget {
  const _BannerFeature(this.icon, this.title, this.subtitle);

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 710;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: compact ? 20 : 28, color: const Color(0xFF079218)),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              Text(subtitle, style: const TextStyle(fontSize: 11, height: 1.1)),
            ],
          ),
        ),
      ],
    );
  }
}

