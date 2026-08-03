<<<<<<< HEAD
import 'package:flutter/material.dart';
=======
>>>>>>> 725ba07567723b2f2a19d00d65f45833bb48b81b
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:ai_la_trieu_phu/main.dart';
import 'package:ai_la_trieu_phu/providers/game_provider.dart';
import 'package:ai_la_trieu_phu/providers/language_provider.dart';
import 'package:ai_la_trieu_phu/screens/result_screen.dart';

void main() {
  testWidgets(
    'home screen shows the expected game title and primary actions',
    (tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.text('AI LÀ TRIỆU PHÚ'), findsOneWidget);
      expect(find.text('BẮT ĐẦU CHƠI'), findsOneWidget);
      expect(find.text('THÔNG TIN NHÓM'), findsOneWidget);
      expect(find.text('BẢNG XẾP HẠNG'), findsOneWidget);
    },
  );
<<<<<<< HEAD

  testWidgets('result screen shows home button only', (
    tester,
  ) async {
    final game = GameProvider();
    await game.startGame('vi');
    game.walkAway();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => LanguageProvider(),
          ),
          ChangeNotifierProvider.value(value: game),
        ],
        child: const MaterialApp(home: ResultScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('VỀ MÀN HÌNH CHÍNH'), findsOneWidget);
    expect(find.text('CHƠI LẠI'), findsNothing);
  });
=======
>>>>>>> 725ba07567723b2f2a19d00d65f45833bb48b81b
}
