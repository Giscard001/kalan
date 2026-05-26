import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/models/battle_model.dart';
import 'duel_game_screen.dart';

class DuelFlashcardReviewScreen extends StatefulWidget {
  final Battle battle;

  const DuelFlashcardReviewScreen({super.key, required this.battle});

  @override
  State<DuelFlashcardReviewScreen> createState() => _DuelFlashcardReviewScreenState();
}

class _DuelFlashcardReviewScreenState extends State<DuelFlashcardReviewScreen> {
  int _currentIndex = 0;
  double _progress = 1.0;
  Timer? _timer;
  late List<dynamic> _flashcards;

  @override
  void initState() {
    super.initState();
    _flashcards = widget.battle.content?['flashcards'] ?? [];
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _progress = 1.0;
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (mounted) {
        setState(() {
          _progress -= 0.01; // 100 * 100ms = 10s
          if (_progress <= 0) {
            _nextCard();
          }
        });
      }
    });
  }

  void _nextCard() {
    if (_currentIndex < _flashcards.length - 1) {
      setState(() {
        _currentIndex++;
        _startTimer();
      });
    } else {
      _timer?.cancel();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DuelGameScreen(battleId: widget.battle.id),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_flashcards.isEmpty) {
      return const Scaffold(body: Center(child: Text('Erreur: Pas de flashcards')));
    }

    final card = _flashcards[_currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Révision : ${_currentIndex + 1}/${_flashcards.length}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const Text('⚡ Battle', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2D5C14))),
                ],
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: _progress,
                backgroundColor: Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2D5C14)),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const Spacer(),
              _buildFlashcard(card),
              const Spacer(),
              const Text(
                'Mémorise bien, le quiz commence bientôt !',
                style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFlashcard(Map<String, dynamic> card) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'QUESTION',
            style: TextStyle(color: Color(0xFF2D5C14), fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
          const SizedBox(height: 16),
          Text(
            card['question'] ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 32),
          const Text(
            'RÉPONSE',
            style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
          const SizedBox(height: 16),
          Text(
            card['answer'] ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2A1A08)),
          ),
        ],
      ),
    );
  }
}
