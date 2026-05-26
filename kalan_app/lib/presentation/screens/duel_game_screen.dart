import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/battle_service.dart';
import '../../data/models/battle_model.dart';
import '../../data/remote/supabase_service.dart';
import 'challenge_result_screen.dart';

class DuelGameScreen extends StatefulWidget {
  final String battleId;

  const DuelGameScreen({super.key, required this.battleId});

  @override
  State<DuelGameScreen> createState() => _DuelGameScreenState();
}

class _DuelGameScreenState extends State<DuelGameScreen> {
  final BattleService _battleService = BattleService();
  StreamSubscription? _subscription;
  Battle? _battle;
  int _currentIndex = -1;
  double _timerProgress = 1.0;
  Timer? _countdownTimer;
  bool _hasAnswered = false;
  String? _selectedAnswer;

  @override
  void initState() {
    super.initState();
    _listenToBattle();
  }

  void _listenToBattle() {
    _subscription = _battleService.subscribeToBattle(widget.battleId).listen((battle) {
      if (mounted) {
        setState(() {
          _battle = battle;
          if (_currentIndex != battle.currentQuestionIndex) {
            _currentIndex = battle.currentQuestionIndex;
            _resetQuestion();
          }
          
          if (battle.status == BattleStatus.finished) {
            _goToResults();
          }
        });
      }
    });
  }

  void _resetQuestion() {
    _hasAnswered = false;
    _selectedAnswer = null;
    _startTimer();
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    _timerProgress = 1.0;
    _countdownTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      if (mounted) {
        setState(() {
          _timerProgress -= 0.01; // ~15s (100 * 150ms)
          if (_timerProgress <= 0) {
            _timerProgress = 0;
            _countdownTimer?.cancel();
            if (!_hasAnswered) {
              _submitAnswer(""); // Temps écoulé
            }
          }
        });
      }
    });
  }

  void _submitAnswer(String answer) {
    if (_hasAnswered) return;
    setState(() {
      _hasAnswered = true;
      _selectedAnswer = answer;
    });

    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId != null) {
      _battleService.submitAnswer(
        battleId: widget.battleId,
        userId: userId,
        questionIndex: _currentIndex,
        answer: answer,
      );
    }
  }

  void _goToResults() {
    _subscription?.cancel();
    _countdownTimer?.cancel();
    if (_battle != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ChallengeResultScreen(battle: _battle!),
        ),
      );
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_battle == null || _currentIndex == -1) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final quiz = _battle!.content?['quiz'] as List<dynamic>?;
    if (quiz == null || _currentIndex >= quiz.length) {
      return const Scaffold(body: Center(child: Text('Chargement du quiz...')));
    }

    final questionData = quiz[_currentIndex];
    final options = (questionData['options'] as List<dynamic>?) ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EC),
      appBar: AppBar(
        title: Text('Question ${_currentIndex + 1}/10', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: _timerProgress,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(_timerProgress < 0.3 ? Colors.red : const Color(0xFF2D5C14)),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              questionData['question'] ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2A1A08)),
            ),
          ),
          const SizedBox(height: 40),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index].toString();
                final isSelected = _selectedAnswer == option;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: _hasAnswered ? null : () => _submitAnswer(option),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF2D5C14) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? Colors.transparent : Colors.black.withOpacity(0.05),
                        ),
                      ),
                      child: Text(
                        option,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : const Color(0xFF2A1A08),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          _buildScoreBoard(),
        ],
      ),
    );
  }

  Widget _buildScoreBoard() {
    final currentUserId = SupabaseService.client.auth.currentUser?.id;
    final isInviter = _battle!.inviterId == currentUserId;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildPlayerScore('Toi', isInviter ? _battle!.inviterScore : _battle!.invitedScore, true),
          const Text('VS', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.grey)),
          _buildPlayerScore('Adversaire', isInviter ? _battle!.invitedScore : _battle!.inviterScore, false),
        ],
      ),
    );
  }

  Widget _buildPlayerScore(String label, int score, bool isMe) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
        Text(score.toString(), style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: isMe ? const Color(0xFF2D5C14) : Colors.orange)),
      ],
    );
  }
}
