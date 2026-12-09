import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notas_gestos/main.dart';

void main() {
  testWidgets('añade una nota y permite deshacer su borrado', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byType(TextField), 'Comprar pan');
    await tester.tap(find.byTooltip('Añadir nota'));
    await tester.pump();

    expect(find.text('Comprar pan'), findsOneWidget);

    await tester.tap(find.byTooltip('Borrar nota'));
    await tester.pumpAndSettle();

    expect(find.text('Comprar pan'), findsNothing);
    expect(find.text('Nota borrada'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();

    expect(find.text('Comprar pan'), findsOneWidget);
  });

  testWidgets('deshacer restaura la nota en su posición original', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    for (final nota in ['Primera', 'Segunda', 'Tercera']) {
      await tester.enterText(find.byType(TextField), nota);
      await tester.tap(find.byTooltip('Añadir nota'));
      await tester.pump();
    }

    List<String?> titulos() => tester
        .widgetList<ListTile>(
          find.descendant(
            of: find.byType(Card),
            matching: find.byType(ListTile),
          ),
        )
        .map((tile) => (tile.title! as Text).data)
        .toList();

    expect(titulos(), ['Primera', 'Segunda', 'Tercera']);

    final tarjetaSegunda = find.ancestor(
      of: find.text('Segunda'),
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(
        of: tarjetaSegunda,
        matching: find.byTooltip('Borrar nota'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();

    expect(titulos(), ['Primera', 'Segunda', 'Tercera']);
  });
}
