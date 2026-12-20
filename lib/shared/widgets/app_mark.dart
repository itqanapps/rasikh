import 'package:material_ui/material_ui.dart';

/// The Rasikh logo tile: a teal sapling with an open book, on a light tile
/// in the light theme and a dark tile in the dark theme.
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.size = 72, this.semanticLabel});

  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: Image.asset(
        dark
            ? 'assets/brand/app_mark_dark.png'
            : 'assets/brand/app_mark_light.png',
        width: size,
        height: size,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
