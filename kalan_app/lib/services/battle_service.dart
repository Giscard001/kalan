import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/battle_model.dart';
import '../data/remote/supabase_service.dart';

class BattleService {
  static final BattleService _instance = BattleService._internal();
  factory BattleService() => _instance;
  BattleService._internal();

  final SupabaseClient _client = SupabaseService.client;

  /// Crée un nouveau défi
  Future<Battle> createBattle({
    required String invitedId,
    required String theme,
    required int xpBet,
  }) async {
    final inviterId = _client.auth.currentUser!.id;
    
    final response = await _client.from('battles').insert({
      'inviter_id': inviterId,
      'invited_id': invitedId,
      'theme': theme,
      'xp_bet': xpBet,
      'status': BattleStatus.invitationSent.value,
    }).select().single();

    return Battle.fromJson(response);
  }

  /// Accepte un défi
  Future<void> acceptBattle(String battleId) async {
    await _client.from('battles').update({
      'status': BattleStatus.generating.value,
    }).eq('id', battleId);
  }

  /// Refuse un défi
  Future<void> refuseBattle(String battleId) async {
    await _client.from('battles').update({
      'status': BattleStatus.refused.value,
    }).eq('id', battleId);
  }

  /// Met à jour le contenu (flashcards + quiz) généré par l'IA
  Future<void> updateBattleContent(String battleId, Map<String, dynamic> content) async {
    await _client.from('battles').update({
      'content': content,
      'status': BattleStatus.inProgress.value,
    }).eq('id', battleId);
  }

  /// Soumet une réponse via RPC
  Future<void> submitAnswer({
    required String battleId,
    required String userId,
    required int questionIndex,
    required String answer,
  }) async {
    await _client.rpc('submit_answer', params: {
      'p_battle_id': battleId,
      'p_user_id': userId,
      'p_question_index': questionIndex,
      'p_answer': answer,
    });
  }

  /// Abandonne la partie
  Future<void> abandonBattle(String battleId) async {
    final userId = _client.auth.currentUser!.id;
    await _client.rpc('abandon_battle', params: {
      'p_battle_id': battleId,
      'p_loser_id': userId,
    });
  }

  /// Finalise la partie
  Future<void> finishBattle(String battleId) async {
    await _client.rpc('finish_battle', params: {
      'p_battle_id': battleId,
    });
  }

  /// S'abonne aux changements d'une battle spécifique en temps réel
  Stream<Battle> subscribeToBattle(String battleId) {
    return _client
        .from('battles')
        .stream(primaryKey: ['id'])
        .eq('id', battleId)
        .map((data) => Battle.fromJson(data.first));
  }

  /// Écoute les invitations entrantes pour l'utilisateur actuel
  Stream<List<Battle>> subscribeToInvitations() {
    final userId = _client.auth.currentUser!.id;
    return _client
        .from('battles')
        .stream(primaryKey: ['id'])
        .eq('invited_id', userId)
        .map((data) => data
            .where((json) => json['status'] == BattleStatus.invitationSent.value)
            .map((json) => Battle.fromJson(json))
            .toList());
  }
}
