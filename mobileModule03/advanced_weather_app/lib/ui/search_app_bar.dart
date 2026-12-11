import 'package:material_ui/material_ui.dart';

// Barra superior: campo de búsqueda + botón de geolocalización.
//
// El campo de búsqueda es blanco y vivo: sobre cualquier fondo es el elemento más visible de la pantalla.
// La pista dentro («Search for a city...») dice directamente QUÉ se busca aquí,
// y el botón de geolocalización está relleno de color y tiene su descripción (tooltip).
//
// La barra no tiene estado: el controlador del campo pertenece a HomePage (para que elegir
// una sugerencia pueda escribir la ciudad en el campo); todo lo demás llega por parámetros.
class SearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SearchAppBar({
    super.key,
    required this.controller,
    required this.onTextChanged,
    required this.onSubmitted,
    required this.onGeolocation,
  });

  final TextEditingController controller;
  final ValueChanged<String> onTextChanged; // cada carácter: para las sugerencias
  final ValueChanged<String> onSubmitted; // «intro»/«buscar» del teclado
  final VoidCallback onGeolocation;

  static const double _height = 68;
  static const Color _locationIconColor = Color(0xFF0D1B2E);

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  // No estiramos el campo a todo el ancho en una ventana ancha.
  static const double _maxFieldWidth = 760;

  void _clear() {
    controller.clear(); // borrar desde código no llama a onChanged...
    onTextChanged(''); // ...así que avisamos nosotros: las sugerencias deben desaparecer
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: _height,
      backgroundColor: Colors.transparent, // el fondo de la app se ve a través de la barra
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleSpacing: 16,
      title: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxFieldWidth),
          child: TextField(
            controller: controller,
            onChanged: onTextChanged,
            onSubmitted: onSubmitted,
            textInputAction: TextInputAction.search,
            style: const TextStyle(color: Color(0xDE000000)), // negro al 87% sobre blanco
            cursorColor: const Color(0xFF1565C0),
            decoration: InputDecoration(
              hintText: 'Search for a city...',
              hintStyle: const TextStyle(color: Color(0x99000000)),
              prefixIcon: const Icon(Icons.search, color: Color(0x99000000)),
              // La cruz solo se muestra cuando hay algo que borrar. Nos suscribimos
              // al propio controlador: no necesita setState ni un redibujado completo.
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (BuildContext context, TextEditingValue value, Widget? child) {
                  if (value.text.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    icon: const Icon(Icons.close, color: Color(0x99000000)),
                    tooltip: 'Clear',
                    onPressed: _clear,
                  );
                },
              ),
              filled: true,
              fillColor: const Color(0xF2FFFFFF), // blanco al 95%
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: IconButton.filled(
            // El color del botón lo pone el tema (azul claro); el icono, expresamente oscuro:
            // sin esto heredaba un gris claro de la barra y se fundía con el botón (contraste ~1:1).
            // Azul casi negro sobre el azul claro: ~10:1 (WCAG pide 3:1 para iconos y 4,5:1 para texto).
            icon: const Icon(Icons.my_location, color: _locationIconColor),
            tooltip: 'Use my location',
            onPressed: onGeolocation,
          ),
        ),
      ],
    );
  }
}
