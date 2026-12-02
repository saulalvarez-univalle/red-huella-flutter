import 'package:flutter_test/flutter_test.dart';

import 'package:red_huella/main.dart';

void main() {
  testWidgets('La app arranca con la marca Red Huella', (tester) async {
    await tester.pumpWidget(const RedHuellaApp());
    expect(find.text('Red Huella'), findsOneWidget);
  });
}
