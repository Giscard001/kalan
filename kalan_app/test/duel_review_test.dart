import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kalan_app/presentation/screens/duel_flashcard_review_screen.dart';
import 'package:kalan_app/data/models/battle_model.dart';

void main() {
  testWidgets('DuelFlashcardReviewScreen displays cards and progress', (WidgetTester tester) async {
    final battle = Battle(
      id: 'test-battle',
      inviterId: 'u1',
      invitedId: 'u2',
      status: BattleStatus.inProgress,
      content: {
        'flashcards': [
          {'question': 'Q1', 'answer': 'A1'},
          {'question': 'Q2', 'answer': 'A2'},
        ],
      },
      createdAt: DateTime.now(),
    );

    await tester.pumpWidget(MaterialApp(
      home: DuelFlashcardReviewScreen(battle: battle),
    ));

    // Check first card
    expect(find.text('Q1'), findsOneWidget);
    expect(find.text('A1'), findsOneWidget);
    expect(find.text('Révision : 1/2'), findsOneWidget);

    // Progress bar should be present
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    // Wait for timer to trigger next card (10s = 100 * 100ms)
    // We can fast-forward time in tests
    await tester.pump(const Duration(seconds: 11));

    // Should now show second card
    expect(find.text('Q2'), findsOneWidget);
    expect(find.text('A2'), findsOneWidget);
    expect(find.text('Révision : 2/2'), findsOneWidget);
  });
}
