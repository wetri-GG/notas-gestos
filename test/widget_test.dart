import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_voz/main.dart';

const _speechChannel = MethodChannel('plugin.csdcorp.com/speech_to_text');
const _ttsChannel = MethodChannel('flutter_tts');

void main() {
  testWidgets('muestra la lista y habilita el microfono al inicializar', (
    WidgetTester tester,
  ) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_speechChannel, (call) async {
      if (call.method == 'initialize') return true;
      return null;
    });
    messenger.setMockMethodCallHandler(_ttsChannel, (call) async {
      if (call.method == 'setLanguage') return 0;
      return null;
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Lista por voz'), findsOneWidget);
    expect(find.byTooltip('Escuchar orden'), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNotNull,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
