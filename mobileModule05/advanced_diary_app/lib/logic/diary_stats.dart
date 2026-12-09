import '../models/diary_entry.dart';
import '../models/feeling.dart';

// Lógica pura del perfil y de la agenda: nada de Flutter, nada de base de datos.
// Por eso se puede probar con tests normales en una fracción de segundo.
//
// Todas las funciones reciben la lista COMPLETA de entradas que llegó de la base y cada vez
// calculan lo necesario de nuevo. La lista es pequeña, y recalcular con cada cambio da
// gratis el requisito del enunciado «todo se actualiza en tiempo real»: no hay
// contadores aparte que pudieran desincronizarse de la lista real.

// Últimas entradas: las más nuevas por fecha, no más de count.
// La lista de la base ya viene ordenada, pero no nos fiamos: ordenamos nosotros
// (sort no siempre es estable, así que con fechas iguales desempatamos por id).
List<DiaryEntry> lastEntries(List<DiaryEntry> entries, int count) {
  final List<DiaryEntry> sorted = [...entries]..sort(_newestFirst);
  return sorted.take(count).toList();
}

int _newestFirst(DiaryEntry a, DiaryEntry b) {
  final int byDate = b.date.compareTo(a.date);
  return byDate != 0 ? byDate : a.id.compareTo(b.id);
}

// Parte de un estado de ánimo: cuántas entradas y cuánto es en porcentaje.
class FeelingShare {
  const FeelingShare({required this.feeling, required this.count, required this.percent});

  final Feeling feeling;
  final int count;
  final int percent; // entero, 0..100

  @override
  bool operator ==(Object other) =>
      other is FeelingShare &&
      other.feeling == feeling &&
      other.count == count &&
      other.percent == percent;

  @override
  int get hashCode => Object.hash(feeling, count, percent);

  @override
  String toString() => 'FeelingShare($feeling, $count, $percent%)';
}

// Porcentajes por estado de ánimo, siempre una fila por CADA valor de Feeling
// (en el orden de declaración), aunque no haya entradas con él (entonces 0%).
//
// Redondeo: «método del mayor resto». El round() normal da una suma de 99 o 101
// (tres tercios iguales: 33+33+33=99). Aquí primero tomamos la parte entera de la cuota y luego
// las unidades que faltan se reparten a quienes tienen el resto fraccionario mayor (si hay
// empate, al que va antes en la lista). La suma es siempre exactamente 100 si hay entradas.
List<FeelingShare> feelingShares(List<DiaryEntry> entries) {
  final List<Feeling> all = Feeling.values;
  final Map<Feeling, int> counts = {for (final Feeling f in all) f: 0};
  for (final DiaryEntry entry in entries) {
    counts[entry.feeling] = counts[entry.feeling]! + 1;
  }

  final int total = entries.length;
  if (total == 0) {
    return [for (final Feeling f in all) FeelingShare(feeling: f, count: 0, percent: 0)];
  }

  // La cuota en «centésimas de por ciento» sin decimales: count * 100 / total como división entera
  // y el resto (count * 100) % total. Así no hay errores de la aritmética binaria de double.
  final Map<Feeling, int> floors = {};
  final Map<Feeling, int> remainders = {};
  int assigned = 0;
  for (final Feeling f in all) {
    final int scaled = counts[f]! * 100;
    floors[f] = scaled ~/ total;
    remainders[f] = scaled % total;
    assigned += floors[f]!;
  }

  int missing = 100 - assigned; // cuántas unidades quedan por repartir
  final List<Feeling> byRemainder = [...all]
    ..sort((Feeling a, Feeling b) {
      final int cmp = remainders[b]!.compareTo(remainders[a]!);
      return cmp != 0 ? cmp : a.index.compareTo(b.index);
    });
  for (final Feeling f in byRemainder) {
    if (missing == 0) break;
    if (remainders[f]! > 0) {
      floors[f] = floors[f]! + 1;
      missing--;
    }
  }

  return [
    for (final Feeling f in all)
      FeelingShare(feeling: f, count: counts[f]!, percent: floors[f]!),
  ];
}

// El mismo día del calendario (en hora local; la hora del día no importa).
bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

// Entradas del día elegido, las más tardías arriba.
List<DiaryEntry> entriesOnDay(List<DiaryEntry> entries, DateTime day) {
  final List<DiaryEntry> found = [
    for (final DiaryEntry e in entries)
      if (isSameDay(e.date, day)) e,
  ];
  found.sort(_newestFirst);
  return found;
}

// Cuántas entradas hay en cada día del calendario (clave: fecha sin hora).
// El calendario dibuja con esto los puntos bajo los días en que se escribió algo.
Map<DateTime, int> entryCountsByDay(List<DiaryEntry> entries) {
  final Map<DateTime, int> counts = {};
  for (final DiaryEntry e in entries) {
    final DateTime key = DateTime(e.date.year, e.date.month, e.date.day);
    counts[key] = (counts[key] ?? 0) + 1;
  }
  return counts;
}
