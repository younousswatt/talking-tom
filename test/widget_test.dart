import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:talking_tom/main.dart';

void main() {
  testWidgets('app bootstraps its pet state', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const ProviderScope(child: MyTalkingPetApp()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Pip'), findsOneWidget);
    expect(find.text('Feed'), findsOneWidget);
    expect(find.textContaining('Hunger'), findsOneWidget);
  });
}
