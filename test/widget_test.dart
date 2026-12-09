import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_voz/main.dart';

const _speechChannel = MethodChannel('plugin.csdcorp.com/speech_to_text');
const _ttsChannel = MethodChannel('flutter_tts');

void main() {
  testWidgets('micrófono y botones ejecutan la lista y hablan las respuestas', (
    WidgetTester tester,
  ) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final parametrosEscucha = <Map<String, dynamic>>[];
    final respuestasHabladas = <String>[];
    messenger.setMockMethodCallHandler(_speechChannel, (call) async {
      if (call.method == 'initialize') return true;
      if (call.method == 'listen') {
        parametrosEscucha.add(Map<String, dynamic>.from(call.arguments as Map));
        return true;
      }
      return null;
    });
    messenger.setMockMethodCallHandler(_ttsChannel, (call) async {
      if (call.method == 'setLanguage') return 0;
      if (call.method == 'speak') {
        final arguments = call.arguments;
        respuestasHabladas.add(
          arguments is String
              ? arguments
              : (arguments as Map)['text'] as String,
        );
      }
      return null;
    });

    Future<void> enviarEventoVoz(String metodo, Object argumentos) async {
      final mensaje = const StandardMethodCodec().encodeMethodCall(
        MethodCall(metodo, argumentos),
      );
      await messenger.handlePlatformMessage(_speechChannel.name, mensaje, null);
      await tester.pump();
    }

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Lista por voz'), findsOneWidget);
    expect(find.byTooltip('Escuchar orden'), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNotNull,
    );

    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(parametrosEscucha, hasLength(1));
    expect(parametrosEscucha.single['localeId'], 'es_ES');
    expect(parametrosEscucha.single['listenFor'], 5000);

    final resultadoParcial = jsonEncode({
      'alternates': [
        {'recognizedWords': 'hola', 'confidence': 0.9},
      ],
      'resultType': 0,
    });
    await enviarEventoVoz('textRecognition', resultadoParcial);
    expect(find.text('Transcripción: hola'), findsOneWidget);

    final resultadoFinal = jsonEncode({
      'alternates': [
        {'recognizedWords': 'hola', 'confidence': 0.9},
      ],
      'resultType': 2,
    });
    await enviarEventoVoz('textRecognition', resultadoFinal);
    expect(
      find.text('No he entendido «hola». Di «ayuda» para oír las órdenes.'),
      findsOneWidget,
    );

    await enviarEventoVoz('notifyStatus', 'done');
    await enviarEventoVoz(
      'notifyError',
      jsonEncode({'errorMsg': 'error_permission', 'permanent': true}),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
    expect(find.text('No hay permiso para usar el micrófono.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Añadir'));
    await tester.pump();
    expect(find.text('Elemento 1'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Leer'));
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, 'Borrar'));
    await tester.pump();
    expect(find.text('Elemento 1'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Borrar'));
    await tester.pump();

    expect(respuestasHabladas, [
      'Añadido el elemento 1',
      'Hay 1 elemento',
      'Borrado el elemento 1',
      'La lista está vacía',
    ]);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
