import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_pay/widgets/brand_logo.dart';

void main() {
  testWidgets('brand logo renders', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: BrandLogo())));
    expect(find.text('GreenPay'), findsOneWidget);
  });
}
