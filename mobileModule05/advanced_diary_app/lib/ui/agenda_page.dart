import 'package:material_ui/material_ui.dart';
// show: el paquete también exporta su propia isSameDay; usamos la nuestra (diary_stats).
import 'package:table_calendar/table_calendar.dart'
    show AvailableGestures, CalendarFormat, CalendarStyle, DaysOfWeekStyle, StartingDayOfWeek, TableCalendar;

import '../logic/diary_stats.dart';
import '../models/diary_entry.dart';
import 'diary_actions.dart';
import 'entry_tile.dart';
import 'formatters.dart';

// Inicio del día (00:00 en hora local). El paquete table_calendar envía los días en UTC;
// nos quedamos solo con año, mes y día.
DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

// Pestaña «Agenda»: calendario (paquete table_calendar) y entradas del día elegido.
//
// Se abre en la fecha de hoy (enunciado: «el calendario muestra la fecha actual»).
// Recuerda dos valores: qué día está elegido y qué mes se muestra. Las entradas llegan
// ya hechas desde HomePage, por eso borrar una entrada actualiza la lista sola.
class AgendaPage extends StatefulWidget {
  const AgendaPage({
    super.key,
    required this.entries,
    required this.actions,
    required this.now,
  });

  final List<DiaryEntry> entries;
  final DiaryActions actions;

  // «Hoy»: llega desde AppServices (en el test se pone una fecha conocida).
  final DateTime Function() now;

  @override
  State<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends State<AgendaPage> {
  late DateTime _selected; // día elegido (medianoche)
  late DateTime _focused; // cualquier día del mes mostrado

  @override
  void initState() {
    super.initState();
    _selected = _dateOnly(widget.now());
    _focused = _selected;
  }

  // Cabecera propia (headerVisible: false en el calendario): los botones del paquete usan
  // el InkWell del Material antiguo (flutter/material.dart) y no encontrarían el Material nuevo.
  Widget _header(ThemeData theme) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          tooltip: 'Previous month',
          onPressed: () => setState(() => _focused = DateTime(_focused.year, _focused.month - 1)),
        ),
        Expanded(
          child: Text(
            formatMonth(_focused),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          tooltip: 'Next month',
          onPressed: () => setState(() => _focused = DateTime(_focused.year, _focused.month + 1)),
        ),
        TextButton(
          onPressed: () => setState(() => _selected = _focused = _dateOnly(widget.now())),
          child: const Text('Today'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final List<DiaryEntry> dayEntries = entriesOnDay(widget.entries, _selected);

    // CustomScrollView: el calendario y la lista se desplazan JUNTOS. En una pantalla baja
    // (horizontal, teclado) el calendario sube y la lista sigue accesible;
    // «Column + Expanded» daría ahí un desbordamiento (franjas amarillas y negras).
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Column(
              children: [
                _header(theme),
                TableCalendar<DiaryEntry>(
                  firstDay: DateTime.utc(2000),
                  lastDay: DateTime.utc(2100),
                  focusedDay: _focused,
                  currentDay: widget.now(),
                  startingDayOfWeek: StartingDayOfWeek.monday,
                  headerVisible: false,
                  calendarFormat: CalendarFormat.month,
                  // Solo swipe horizontal (cambia de mes); el vertical desplaza la página.
                  availableGestures: AvailableGestures.horizontalSwipe,
                  selectedDayPredicate: (DateTime day) => isSameDay(day, _selected),
                  eventLoader: (DateTime day) => entriesOnDay(widget.entries, day),
                  onDaySelected: (DateTime selected, DateTime focused) => setState(() {
                    _selected = _dateOnly(selected);
                    _focused = focused;
                  }),
                  onPageChanged: (DateTime focused) => setState(() => _focused = focused),
                  daysOfWeekStyle: DaysOfWeekStyle(
                    weekdayStyle: TextStyle(color: colors.onSurfaceVariant),
                    weekendStyle: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  calendarStyle: CalendarStyle(
                    outsideDaysVisible: false,
                    markersMaxCount: 1, // un punto bajo el día con entradas
                    defaultTextStyle: TextStyle(color: colors.onSurface),
                    weekendTextStyle: TextStyle(color: colors.onSurface),
                    // Elegido: relleno. Hoy: borde. Con entradas: punto. Ninguna señal depende solo del color.
                    selectedDecoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
                    selectedTextStyle: TextStyle(color: colors.onPrimary, fontWeight: FontWeight.w700),
                    todayDecoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.primary, width: 1.5),
                    ),
                    todayTextStyle: TextStyle(color: colors.onSurface, fontWeight: FontWeight.w700),
                    markerDecoration: BoxDecoration(color: colors.tertiary, shape: BoxShape.circle),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: Divider(height: 24)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              formatLongDate(_selected),
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        if (dayEntries.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Text('No entries on this day.'),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            sliver: SliverList.builder(
              itemCount: dayEntries.length,
              itemBuilder: (BuildContext context, int index) {
                final DiaryEntry entry = dayEntries[index];
                return EntryTile(
                  entry: entry,
                  subtitle: formatTime(entry.date),
                  onTap: () => widget.actions.read(context, entry),
                  onDelete: () => widget.actions.confirmAndDelete(context, entry),
                );
              },
            ),
          ),
      ],
    );
  }
}
