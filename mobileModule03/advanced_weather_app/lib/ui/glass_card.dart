import 'package:material_ui/material_ui.dart';

// «Cristal»: placa oscura semitransparente. A través de ella se ve el fondo (lo vemos y
// entendemos dónde estamos), y el texto sobre ella se lee sobre cualquier imagen:
// fondo más oscuro bajo el texto = más contraste.
//
// Color 0x66 = 40% de opacidad del negro (0x66 / 0xFF).
const Color glassColor = Color(0x66000000);

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.radius = 20,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: glassColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: const Color(0x33FFFFFF)), // borde fino y claro
      ),
      child: child,
    );
  }
}
