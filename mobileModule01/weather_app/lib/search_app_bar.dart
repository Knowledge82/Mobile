import 'package:material_ui/material_ui.dart';

import 'search_request.dart';

// Barra superior: campo de búsqueda + botón de geolocalización.
//
// Por qué StatefulWidget: el campo tiene un TextEditingController, y el
// controlador hay que crearlo una sola vez y liberarlo al final (dispose).
// Eso es trabajo del State.
//
// Por qué implements PreferredSizeWidget: Scaffold.appBar solo acepta
// widgets que saben decir de antemano su altura (preferredSize), para que
// Scaffold sepa cuánto espacio dejar al cuerpo de la página.
class SearchAppBar extends StatefulWidget implements PreferredSizeWidget {
  const SearchAppBar({super.key, required this.onRequest});

  // La barra no muestra nada por sí sola: solo avisa hacia arriba de qué se
  // buscó. null = se vació el campo, no hay nada que buscar.
  final ValueChanged<SearchRequest?> onRequest;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<SearchAppBar> createState() => _SearchAppBarState();
}

class _SearchAppBarState extends State<SearchAppBar> {
  // En pantallas anchas no estiramos el campo hasta el absurdo.
  static const double _maxFieldWidth = 760;

  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose(); // super.dispose() siempre va el último
  }

  // Se dispara con cada carácter escrito o borrado.
  void _handleTextChanged(String text) {
    final String query = text.trim();
    widget.onRequest(query.isEmpty ? null : TextSearch(query));
  }

  void _handleGeolocation() {
    // Vaciamos el campo para que lo que hay en el campo y lo que se ve en las
    // pestañas no se desincronicen. El vaciado por código NO llama a
    // onChanged, así que avisamos nosotros a continuación.
    _controller.clear();
    // Quitamos el foco: en el móvil se cierra el teclado.
    FocusScope.of(context).unfocus();
    widget.onRequest(const GeolocationSearch());
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxFieldWidth),
          child: TextField(
            controller: _controller,
            onChanged: _handleTextChanged,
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
          onPressed: _handleGeolocation,
        ),
      ],
    );
  }
}
