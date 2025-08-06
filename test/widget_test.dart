import 'package:flutter_test/flutter_test.dart';
import 'package:chatbot/main.dart';

void main() {
  testWidgets('FarmerSupportChatbot renders correctly', (
    WidgetTester tester,
  ) async {
    // Build the app and trigger a frame.
    await tester.pumpWidget(const FarmerSupportChatbot());

    // Verify that the app title is present.
    expect(find.text('Farmer Support Chatbot'), findsOneWidget);
  });
}
