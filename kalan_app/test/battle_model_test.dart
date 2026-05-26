import 'package:flutter_test/flutter_test.dart';
import 'package:kalan_app/data/models/battle_model.dart';

void main() {
  group('Battle Model Tests', () {
    final now = DateTime.now();
    final battleJson = {
      'id': 'battle-123',
      'inviter_id': 'user-1',
      'invited_id': 'user-2',
      'theme': 'Mathématiques',
      'xp_bet': 100,
      'status': 'in_progress',
      'content': {
        'flashcards': [],
        'quiz': []
      },
      'current_question_index': 2,
      'inviter_score': 5,
      'invited_score': 3,
      'winner_id': null,
      'created_at': now.toIso8601String(),
    };

    test('should create Battle from JSON', () {
      final battle = Battle.fromJson(battleJson);

      expect(battle.id, 'battle-123');
      expect(battle.status, BattleStatus.inProgress);
      expect(battle.xpBet, 100);
      expect(battle.theme, 'Mathématiques');
    });

    test('should convert Battle to JSON', () {
      final battle = Battle(
        id: 'battle-123',
        inviterId: 'user-1',
        invitedId: 'user-2',
        theme: 'Mathématiques',
        xpBet: 100,
        status: BattleStatus.inProgress,
        createdAt: now,
      );

      final json = battle.toJson();

      expect(json['id'], 'battle-123');
      expect(json['status'], 'in_progress');
      expect(json['xp_bet'], 100);
    });

    test('copyWith should return a new instance with updated values', () {
      final battle = Battle(
        id: '1',
        inviterId: 'u1',
        invitedId: 'u2',
        createdAt: now,
      );

      final updated = battle.copyWith(status: BattleStatus.finished, inviterScore: 10);

      expect(updated.id, '1');
      expect(updated.status, BattleStatus.finished);
      expect(updated.inviterScore, 10);
      expect(battle.status, BattleStatus.invitationSent); // original unchanged
    });
  });
}
