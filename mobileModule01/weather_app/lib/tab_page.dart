import 'package:material_ui/material_ui.dart';

import 'search_request.dart';
import 'weather_tab.dart';

// Contenido de una pestaña: su nombre y (si hubo búsqueda) su resultado.
// HomePage crea 3 de estas paginas, cada una para su tab correspondiente.
// StatelessWidget: no recuerda nada por sí mismo, todo lo recibe de HomePage.
class TabPage extends StatelessWidget {
  const TabPage({super.key, required this.tab, required this.request});

  final WeatherTab tab;
  final SearchRequest? request; // null = aún no se ha buscado nada

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final SearchRequest? request =
        this.request; // copia local para type promotion

    // Center le da «libertad» a la columna: ocupa justo lo que necesita y queda
    // centrada. SingleChildScrollView protege del desbordamiento: pantalla
    // girada, teclado, fuente enorme o texto largo; el contenido simplemente
    // se desplaza en vez de mostrar la franja amarilla y negra de overflow.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize
              .min, //ocupa tanta altura cuanto la necesitas para los hijos
          children: [
            Text(
              tab.title,
              style: textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            if (request != null) ...[
              //pon varios widgets y no uno solo
              const SizedBox(height: 8),
              Text(
                request.label, // <- aqui el tipo ya es SearchRequest (sin '?'),
                // y podemos escribir request.label y no request!.label(juro que no null)
                style: textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
