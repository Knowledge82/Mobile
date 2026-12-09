import 'package:material_ui/material_ui.dart';

// Esqueleto de las pestañas Today y Weekly: cabecera (lugar), gráfico y lista DESPLAZABLE.
//
// Dos modos de disposición, porque el espacio en las pantallas varía muchísimo:
//
//   holgado (pantalla alta):     la cabecera y el gráfico se quedan fijos y solo se
//                                desplaza la lista de debajo: el gráfico siempre se ve.
//   justo (horizontal, fuente    todo en una sola lista: la cabecera y el gráfico son los
//   grande, ventana baja):       primeros elementos y se desplaza toda la página. Si no,
//                                no quedaría sitio para la propia lista.
class ChartListPage extends StatelessWidget {
  const ChartListPage({
    super.key,
    required this.header,
    required this.chart,
    required this.itemCount,
    required this.itemBuilder,
  });

  final Widget header;
  final Widget chart;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  // Altura de ventana con la que cabecera y gráfico caben con holgura sobre la lista.
  static const double _roomyHeight = 560;

  static const EdgeInsets _listPadding = EdgeInsets.fromLTRB(16, 0, 16, 16);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        // Una fuente grande del sistema infla la cabecera: exigimos más espacio.
        final double scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final bool roomy = constraints.maxHeight >= _roomyHeight * (scale < 1 ? 1 : scale);

        // No más de 600 px: en una tableta o en una pantalla ancha las filas largas son incómodas de leer.
        Widget centered(Widget child) => Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: child),
        );

        if (roomy) {
          return centered(
            Column(
              children: [
                Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: header),
                Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: chart),
                Expanded(
                  child: ListView.builder(
                    padding: _listPadding,
                    itemCount: itemCount,
                    itemBuilder: itemBuilder,
                  ),
                ),
              ],
            ),
          );
        }

        return centered(
          ListView.builder(
            padding: _listPadding,
            itemCount: itemCount + 2, // +2: la cabecera y el gráfico
            itemBuilder: (BuildContext context, int index) {
              if (index == 0) {
                return Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: header);
              }
              if (index == 1) {
                return Padding(padding: const EdgeInsets.only(bottom: 12), child: chart);
              }
              return itemBuilder(context, index - 2);
            },
          ),
        );
      },
    );
  }
}
