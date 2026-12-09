import 'package:material_ui/material_ui.dart';

import '../models/place.dart';
import '../state/weather_controller.dart';
import 'glass_card.dart' show glassColor;
import 'search_app_bar.dart';
import 'suggestions_list.dart';
import 'tab_page.dart';
import 'weather_tab.dart';

// Página principal: esqueleto «barra superior + pestañas + barra inferior».
// El estado del tiempo vive en WeatherController (se lo traen de fuera),
// y aquí solo está lo que pertenece a la propia pantalla: el controlador del campo de texto.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.controller});

  final WeatherController controller;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // «Al arrancar la app»: intentamos determinar el lugar por GPS de inmediato.
    widget.controller.useCurrentLocation();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleGeolocation() {
    _searchController.clear(); // como en ex01: el campo y la pantalla no deben contradecirse
    FocusScope.of(context).unfocus();
    widget.controller.useCurrentLocation();
  }

  void _handleSubmitted(String text) {
    widget.controller.search(text);
  }

  void _handleSuggestionSelected(Place place) {
    // Escribir en el campo desde código NO llama a onChanged: no habrá sugerencias nuevas.
    _searchController.text = place.name;
    FocusScope.of(context).unfocus();
    widget.controller.select(place);
  }

  @override
  Widget build(BuildContext context) {
    final TabBar tabBar = TabBar(
      dividerColor: Colors.transparent,
      tabs: [
        for (final WeatherTab tab in WeatherTab.values)
          Tab(icon: Icon(tab.icon), text: tab.title),
      ],
    );

    // DefaultTabController está POR ENCIMA de ListenableBuilder, así que el redibujado
    // en cada cambio de datos no le afecta. Así se cumple el requisito
    // «tras buscar nos quedamos en la misma pestaña»: la pestaña elegida vive
    // en el TabController y no depende de lo que muestren las páginas.
    return DefaultTabController(
      length: WeatherTab.values.length,
      child: Scaffold(
        // Transparente: el fondo de la app (AppBackground) es uno solo y va debajo de todas las pantallas.
        backgroundColor: Colors.transparent,
        appBar: SearchAppBar(
          controller: _searchController,
          onTextChanged: widget.controller.queryChanged,
          onSubmitted: _handleSubmitted,
          onGeolocation: _handleGeolocation,
        ),
        body: ListenableBuilder(
          listenable: widget.controller,
          builder: (BuildContext context, Widget? child) {
            return Stack(
              children: [
                TabBarView(
                  children: [
                    for (final WeatherTab tab in WeatherTab.values)
                      TabPage(tab: tab, state: widget.controller.state),
                  ],
                ),
                if (widget.controller.suggestions.isNotEmpty)
                  SuggestionsList(
                    places: widget.controller.suggestions,
                    onSelected: _handleSuggestionSelected,
                  ),
              ],
            );
          },
        ),
        bottomNavigationBar: BottomAppBar(
          color: glassColor, // panel semitransparente: el fondo se ve también debajo
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          height: tabBar.preferredSize.height,
          padding: EdgeInsets.zero,
          child: tabBar,
        ),
      ),
    );
  }
}
