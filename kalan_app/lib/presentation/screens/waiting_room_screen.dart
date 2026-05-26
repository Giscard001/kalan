import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/battle_service.dart';
import '../../services/local_ai_service.dart';
import '../../data/models/battle_model.dart';
import '../../data/remote/supabase_service.dart';
import 'duel_flashcard_review_screen.dart';

class WaitingRoomScreen extends StatefulWidget {
  final String battleId;

  const WaitingRoomScreen({super.key, required this.battleId});

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  final BattleService _battleService = BattleService();
  final LocalAIService _aiService = LocalAIService();
  StreamSubscription? _subscription;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _listenToBattle();
  }

  void _listenToBattle() {
    _subscription = _battleService.subscribeToBattle(widget.battleId).listen((battle) {
      if (mounted) {
        if (battle.status == BattleStatus.generating && !_isGenerating) {
          final currentUserId = SupabaseService.client.auth.currentUser?.id;
          if (battle.inviterId == currentUserId) {
            _generateContent(battle);
          }
        } else if (battle.status == BattleStatus.inProgress) {
          _subscription?.cancel();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DuelFlashcardReviewScreen(battle: battle),
            ),
          );
        } else if (battle.status == BattleStatus.refused || battle.status == BattleStatus.abandoned) {
          _subscription?.cancel();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Le défi a été annulé ou refusé.')),
          );
          Navigator.pop(context);
        }
      }
    });
  }

  Future<void> _generateContent(Battle battle) async {
    setState(() => _isGenerating = true);
    try {
      final content = await _aiService.generateBattleContent(theme: battle.theme);
      await _battleService.updateBattleContent(battle.id, content);
    } catch (e) {
      debugPrint('Error generating content: $e');
      setState(() => _isGenerating = false);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EC),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Color(0xFF2D5C14)),
            const SizedBox(height: 24),
            Text(
              _isGenerating ? 'L\'IA génère tes questions...' : 'Attente de l\'adversaire...',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Prépare-toi pour le duel !',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
