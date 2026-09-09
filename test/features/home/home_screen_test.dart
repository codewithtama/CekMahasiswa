import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pddikti_explorer/features/home/presentation/screens/home_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'pddikti_user_consent': true});
  });

  testWidgets('HomeScreen renders authoritative header and category tiles without AI fingerprints',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Unified headline
    expect(find.text('PDDikti Explorer'), findsOneWidget);

    // 2. Directory categories in natural sentence case
    expect(find.text('Kategori direktori'), findsOneWidget);
    expect(find.text('Perguruan Tinggi'), findsOneWidget);
    expect(find.text('Program Studi'), findsOneWidget);
    expect(find.text('Dosen'), findsOneWidget);
    expect(find.text('Mahasiswa'), findsOneWidget);

    // 3. Verify absence of generic AI fingerprints
    expect(find.text('BENTO TILES'), findsNothing);
  });
}
