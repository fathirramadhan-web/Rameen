import 'package:flutter_test/flutter_test.dart';
import 'package:rameen/main.dart';
import 'package:rameen/state/app_state.dart';

void main() {
  testWidgets('Rameen app mounts cleanly', (WidgetTester tester) async {
    final state = AppState();
    await tester.pumpWidget(RameenApp(state: state));
    expect(find.text('rameen'), findsWidgets);
  });
}
