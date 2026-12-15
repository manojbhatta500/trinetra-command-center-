import 'package:flutter_test/flutter_test.dart';
import 'package:trinetra_command_center/main.dart';
import 'package:trinetra_command_center/presentation/initials/pages/homepage/homepage.dart';

void main() {
  testWidgets('app starts on the home page', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(HomePage), findsOneWidget);
  });
}
