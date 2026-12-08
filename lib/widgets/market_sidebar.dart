import 'package:material_ui/material_ui.dart';

class MarketSidebar extends StatelessWidget {
  const MarketSidebar({
    super.key,
    required this.onProducts,
    this.onAdd,
    this.onFavorites,
    this.showFavorites = false,
  });

  static const double width = 192;
  static const double desktopBreakpoint = 960;

  final VoidCallback onProducts;
  final VoidCallback? onAdd;
  final VoidCallback? onFavorites;
  final bool showFavorites;

  @override
  Widget build(BuildContext context) {
    // Le décor est fixe pendant que les liens restent accessibles au défilement.
    return SizedBox(
      width: width,
      child: Material(
        color: const Color(0xFF005034),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF03462F), Color(0xFF005437)],
                ),
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 144,
              child: IgnorePointer(child: _SidebarLandscape()),
            ),
            ListView(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 148),
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 10, bottom: 10),
                  child: Row(
                    children: [
                      MarketLeaf(size: 31),
                      SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'AgriMarket',
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Color(0x536EA96A)),
                const SizedBox(height: 4),
                _SidebarItem('Produits', Icons.grid_view_rounded, onProducts, selected: !showFavorites),
                _SidebarItem('Ajouter un produit', Icons.add_circle_outline, onAdd),
                _SidebarItem('Favoris', Icons.favorite_border, onFavorites, selected: showFavorites),
                const _SidebarItem('Profil', Icons.person_outline, null),
                const Divider(color: Color(0x536EA96A)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem(this.label, this.icon, this.onTap, {this.selected = false});

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? const Color(0xFF12351B) : Colors.white;
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: selected ? const Color(0xFFB3E956) : Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 11),
            child: Row(
              children: [
                Icon(icon, size: 21, color: foreground),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(label, style: TextStyle(color: foreground, fontSize: 13, fontWeight: selected ? FontWeight.w800 : FontWeight.w500)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MarketLeaf extends StatelessWidget {
  const MarketLeaf({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size, size * 0.82),
    painter: const _LeafPainter(),
  );
}

class _LeafPainter extends CustomPainter {
  const _LeafPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final leaf = Path()
      ..moveTo(w * 0.08, h * 0.88)
      ..cubicTo(w * 0.03, h * 0.25, w * 0.43, h * 0.04, w * 0.98, h * 0.12)
      ..cubicTo(w * 0.79, h * 0.5, w * 0.71, h * 0.89, w * 0.23, h * 0.86)
      ..close();
    canvas.drawPath(leaf, Paint()..shader = const LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: [Color(0xFF56A909), Color(0xFFBBEF40)],
    ).createShader(Offset.zero & size));
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.04, h * 0.98)
        ..quadraticBezierTo(w * 0.22, h * 0.65, w * 0.70, h * 0.33),
      Paint()
        ..color = const Color(0xFFC4EF79)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.038,
    );
  }

  @override
  bool shouldRepaint(_LeafPainter oldDelegate) => false;
}

class _SidebarLandscape extends StatelessWidget {
  const _SidebarLandscape();

  @override
  Widget build(BuildContext context) => const Stack(
    children: [
      Positioned.fill(child: CustomPaint(painter: _LandscapePainter())),
      Positioned(left: 21, top: 5, child: MarketLeaf(size: 57)),
      Positioned(right: 28, top: 36, child: Icon(Icons.agriculture_outlined, color: Color(0xFFB3E956), size: 34)),
    ],
  );
}

class _LandscapePainter extends CustomPainter {
  const _LandscapePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.69)
        ..quadraticBezierTo(w * 0.57, h * 0.19, w, h * 0.47)
        ..lineTo(w, h)..lineTo(0, h)..close(),
      Paint()..color = const Color(0xFF17691D),
    );
    // Les sillons convergent vers l'horizon derrière le tracteur.
    for (var i = 0; i < 8; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(w * (0.03 + i * 0.13), h)
          ..quadraticBezierTo(w * (0.42 + i * 0.075), h * 0.49, w, h * (0.46 + i * 0.013)),
        Paint()
          ..color = const Color(0xFF88BA32).withValues(alpha: 0.46 - i * 0.034)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.49)
        ..cubicTo(w * 0.42, h * 0.41, w * 0.58, h * 0.82, w, h * 0.83)
        ..lineTo(w, h)..lineTo(0, h)..close(),
      Paint()..shader = const LinearGradient(colors: [Color(0xFF89C735), Color(0xFF287D19)]).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.68)
        ..cubicTo(w * 0.34, h * 0.53, w * 0.63, h * 0.95, w, h * 0.94)
        ..lineTo(w, h)..lineTo(0, h)..close(),
      Paint()..color = const Color(0xFF227D21),
    );
  }

  @override
  bool shouldRepaint(_LandscapePainter oldDelegate) => false;
}

class MarketWaves extends StatelessWidget {
  const MarketWaves({super.key, this.bright = false});

  final bool bright;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(painter: _WavePainter(bright)),
  );
}

class _WavePainter extends CustomPainter {
  const _WavePainter(this.bright);

  final bool bright;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final wave = Path()
      ..moveTo(0, h * 0.26)
      ..cubicTo(w * 0.24, h * 1.1, w * 0.23, 0, w * 0.46, h * 0.52)
      ..quadraticBezierTo(w * 0.68, h * 1.18, w, h * 0.85)
      ..lineTo(w, h)..lineTo(0, h)..close();
    canvas.drawPath(wave, Paint()..shader = LinearGradient(
      colors: bright
          ? const [Color(0xFFDAF5BE), Color(0xFFA8DE64), Color(0x00E7F7D6)]
          : const [Color(0xFFEAF7E1), Color(0xFFDFF1D6), Color(0xFFE9F6DE)],
    ).createShader(Offset.zero & size));
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => oldDelegate.bright != bright;
}

