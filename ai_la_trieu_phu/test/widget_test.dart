import 'package:flutter_test/flutter_test.dart';

import 'package:ai_la_trieu_phu/main.dart';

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
}
