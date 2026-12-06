import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:followcat/page/about/about_page.dart';

void main() {
  testWidgets('about page renders', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) => const MaterialApp(home: AboutPage()),
      ),
    );
    await tester.pump();
    expect(find.text('Followcat'), findsOneWidget);
  });
}
