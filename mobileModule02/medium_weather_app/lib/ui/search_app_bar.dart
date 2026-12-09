import 'package:material_ui/material_ui.dart';

// Barra superior: campo de búsqueda + botón de geolocalización.
//
// En el módulo 01 era un StatefulWidget con su propio controlador del campo. Ahora el campo
// debe poder cambiar también desde fuera (elegir una sugerencia escribe la ciudad en el campo), por eso
// el controlador está ELEVADO a HomePage, y la barra vuelve a ser StatelessWidget: todo lo recibe
// por parámetros. Es el mismo «elevar el estado», solo que esta vez subió
// una pieza más.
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

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  // El campo de búsqueda no se estira a todo el ancho en una ventana ancha.
  static const double _maxFieldWidth = 760;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxFieldWidth),
          child: TextField(
            controller: controller,
            onChanged: onTextChanged,
            onSubmitted: onSubmitted,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search location...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.my_location),
          tooltip: 'Geolocation',
          onPressed: onGeolocation,
        ),
      ],
    );
  }
}
