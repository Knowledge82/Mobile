// «Estado de ánimo»: los nombres se guardan en la base, por eso no se pueden cambiar, y hay que leerlos
// con tolerancia. Detalles: docs/04-ex01.md.
//
// IMPORTANTE: los tests no se han ejecutado (ver docs/04-ex00.md).

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:advanced_diary_app/models/feeling.dart';
import 'package:advanced_diary_app/ui/feeling_icon.dart';

void main() {
  test('los nombres de los valores son el formato de almacenamiento: no se pueden cambiar (las entradas antiguas se romperían)', () {
    expect(
      Feeling.values.map((Feeling f) => f.name).toList(),
      ['verySatisfied', 'satisfied', 'neutral', 'dissatisfied', 'veryDissatisfied'],
    );
  });

  test('fromName: reconoce los nombres conocidos', () {
    for (final Feeling f in Feeling.values) {
      expect(Feeling.fromName(f.name), f);
    }
  });

  test('fromName: uno desconocido, vacío o que no es cadena dan neutral, no una excepción', () {
    expect(Feeling.fromName('ecstatic'), Feeling.neutral);
    expect(Feeling.fromName(''), Feeling.neutral);
    expect(Feeling.fromName(null), Feeling.neutral);
    expect(Feeling.fromName(42), Feeling.neutral);
  });

  test('cada valor tiene su etiqueta, icono y color (el significado no está solo en el color)', () {
    expect(Feeling.values.map((Feeling f) => f.label).toSet(), hasLength(5));
    expect(Feeling.values.map(feelingIcon).toSet(), hasLength(5));
    expect(Feeling.values.map(feelingColor).toSet(), hasLength(5));
    expect(feelingIcon(Feeling.satisfied), Icons.sentiment_satisfied);
  });
}
