import 'package:material_ui/material_ui.dart';

import 'search_app_bar.dart';
import 'search_request.dart';
import 'tab_page.dart';
import 'weather_tab.dart';

// Página principal la que orquestra todo: 
// 1. guarda el estado compartido (qué se buscó)
// 2. monta el esqueleto «barra superior + pestañas + barra inferior».
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Único estado de la app en esta etapa. null = aún no se ha buscado nada.
  SearchRequest? _request;

  void _handleRequest(SearchRequest? request) {
    setState(() {
      _request = request;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Barra inferior de pestañas. Se construye antes para poder leer su altura.
    final TabBar tabBar = TabBar(
      dividerColor: Colors.transparent, // sin línea divisoria abajo
      tabs: [
        for (final WeatherTab tab in WeatherTab.values)
          Tab(icon: Icon(tab.icon), text: tab.title),
      ],
    );

    // DefaultTabController crea el TabController y lo reparte a todos sus
    // descendientes: TabBar (los botones) y TabBarView (las páginas) se
    // conectan a él solos. Es él quien une «pulsé una pestaña» con «cambió
    // la página».
    return DefaultTabController(
      length: WeatherTab.values.length,
      child: Scaffold(
        appBar: SearchAppBar(onRequest: _handleRequest),
        body: TabBarView(
          children: [
            for (final WeatherTab tab in WeatherTab.values)
              TabPage(tab: tab, request: _request),
          ],
        ),
        // padding: zero y height: la altura de la propia TabBar. Por defecto,
        // el BottomAppBar de Material 3 mide 80 y tiene márgenes de 12+12
        // arriba y abajo: a la pestaña (necesita 72 más 2 del indicador) le
        // quedarían solo 56.
        bottomNavigationBar: BottomAppBar(
          height: tabBar.preferredSize.height,
          padding: EdgeInsets.zero,
          child: tabBar,
        ),
      ),
    );
  }
}
