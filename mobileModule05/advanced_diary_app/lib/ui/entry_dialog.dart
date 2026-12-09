import 'package:material_ui/material_ui.dart';

import '../models/diary_entry.dart';
import 'feeling_icon.dart';
import 'formatters.dart';

// Ventana de lectura de una entrada. Devuelve true si se pulsó «Delete» (el borrado en sí y la
// pregunta «¿seguro?» los hace el perfil), y null si simplemente se cerró.
class EntryDialog extends StatelessWidget {
  const EntryDialog({super.key, required this.entry});

  final DiaryEntry entry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return AlertDialog(
      scrollable: true, // el texto largo se desplaza dentro de la ventana
      title: Text(entry.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(feelingIcon(entry.feeling), color: feelingColor(entry.feeling)),
              const SizedBox(width: 8),
              Flexible(child: Text(entry.feeling.label)),
            ],
          ),
          const SizedBox(height: 4),
          Text(formatDateTime(entry.date), style: theme.textTheme.bodySmall),
          const Divider(height: 24),
          // SelectableText: el texto se puede seleccionar y copiar.
          SelectableText(entry.content),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
          child: const Text('Delete'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
