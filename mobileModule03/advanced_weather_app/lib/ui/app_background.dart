import 'package:material_ui/material_ui.dart';

// Ruta de la imagen de fondo (declarada en pubspec.yaml, sección assets).
const String backgroundAsset = 'assets/images/background.jpg';

// Fondo de la app. Se crea UNA sola vez, en MaterialApp.builder, es decir, POR ENCIMA
// del navegador y de todas las pantallas: pestañas, búsqueda y errores van encima,
// y él no se redibuja ni se duplica (requisito del enunciado).
//
// Capas de abajo arriba:
//   1. imagen a pantalla completa (BoxFit.cover: rellena, recortando lo que sobra por los bordes);
//   2. degradado oscuro: algo más oscuro arriba (bajo el campo de búsqueda) y abajo (bajo la barra
//      de pestañas), para que el texto claro se lea sobre cualquier trozo de la imagen;
//   3. la propia interfaz (child).
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          backgroundAsset,
          fit: BoxFit.cover,
          excludeFromSemantics: true, // decorativa: el lector de pantalla no la necesita
          // Si el archivo se pierde, la app sigue siendo legible sobre un color liso.
          errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
              const ColoredBox(color: Color(0xFF1B3A5C)),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x80000000), Color(0x33000000), Color(0x99000000)],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
