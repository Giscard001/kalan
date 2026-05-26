import 'package:flutter/material.dart';
import '../../data/models/battle_model.dart';
import '../../data/remote/supabase_service.dart';

class ChallengeResultScreen extends StatelessWidget {
  final Battle battle;

  const ChallengeResultScreen({super.key, required this.battle});

  @override
  Widget build(BuildContext context) {
    final currentUserId = SupabaseService.client.auth.currentUser?.id;
    final isWinner = battle.winnerId == currentUserId;
    final isDraw = battle.winnerId == null && battle.inviterScore == battle.invitedScore;
    
    String title;
    String emoji;
    Color color;
    int xpChange;

    if (isDraw) {
      title = "Égalité !";
      emoji = "🤝";
      color = Colors.orange;
      xpChange = 0;
    } else if (isWinner) {
      title = "Victoire !";
      emoji = "🏆";
      color = const Color(0xFF2D5C14);
      xpChange = battle.xpBet;
    } else {
      title = "Défaite...";
      emoji = "🤕";
      color = Colors.red;
      xpChange = -battle.xpBet;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 80)),
              const SizedBox(height: 16),
              Text(
                title,
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: color),
              ),
              const SizedBox(height: 8),
              Text(
                isWinner ? 'Félicitations, tu as été le plus rapide !' : 'Continue de réviser pour t\'améliorer !',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 48),
              _buildScoreComparison(currentUserId),
              const SizedBox(height: 48),
              _buildXpCard(xpChange, color),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D5C14),
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Retour à l\'accueil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreComparison(String? currentUserId) {
    final isInviter = battle.inviterId == currentUserId;
    final myScore = isInviter ? battle.inviterScore : battle.invitedScore;
    final opponentScore = isInviter ? battle.invitedScore : battle.inviterScore;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildScoreItem('Toi', myScore, true),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text('-', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.grey)),
        ),
        _buildScoreItem('Adversaire', opponentScore, false),
      ],
    );
  }

  Widget _buildScoreItem(String label, int score, bool isMe) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        Text(
          score.toString(),
          style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: isMe ? const Color(0xFF2D5C14) : Colors.orange),
        ),
      ],
    );
  }

  Widget _buildXpCard(int xpChange, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('✨', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Text(
            '${xpChange > 0 ? '+' : ''}$xpChange XP',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color),
          ),
        ],
      ),
    );
  }
}
