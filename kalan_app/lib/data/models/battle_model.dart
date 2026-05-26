import 'dart:convert';

enum BattleStatus {
  invitationSent,
  generating,
  inProgress,
  finished,
  abandoned,
  refused
}

extension BattleStatusExtension on BattleStatus {
  String get value {
    switch (this) {
      case BattleStatus.invitationSent:
        return 'invitation_sent';
      case BattleStatus.generating:
        return 'generating';
      case BattleStatus.inProgress:
        return 'in_progress';
      case BattleStatus.finished:
        return 'finished';
      case BattleStatus.abandoned:
        return 'abandoned';
      case BattleStatus.refused:
        return 'refused';
    }
  }

  static BattleStatus fromValue(String value) {
    switch (value) {
      case 'invitation_sent':
        return BattleStatus.invitationSent;
      case 'generating':
        return BattleStatus.generating;
      case 'in_progress':
        return BattleStatus.inProgress;
      case 'finished':
        return BattleStatus.finished;
      case 'abandoned':
        return BattleStatus.abandoned;
      case 'refused':
        return BattleStatus.refused;
      default:
        return BattleStatus.invitationSent;
    }
  }
}

class Battle {
  final String id;
  final String inviterId;
  final String invitedId;
  final String theme;
  final int xpBet;
  final BattleStatus status;
  final Map<String, dynamic>? content;
  final int currentQuestionIndex;
  final int inviterScore;
  final int invitedScore;
  final String? winnerId;
  final DateTime createdAt;

  Battle({
    required this.id,
    required this.inviterId,
    required this.invitedId,
    this.theme = 'Général',
    this.xpBet = 50,
    this.status = BattleStatus.invitationSent,
    this.content,
    this.currentQuestionIndex = 0,
    this.inviterScore = 0,
    this.invitedScore = 0,
    this.winnerId,
    required this.createdAt,
  });

  factory Battle.fromJson(Map<String, dynamic> json) {
    return Battle(
      id: json['id'],
      inviterId: json['inviter_id'],
      invitedId: json['invited_id'],
      theme: json['theme'] ?? 'Général',
      xpBet: json['xp_bet'] ?? 50,
      status: BattleStatusExtension.fromValue(json['status'] ?? 'invitation_sent'),
      content: json['content'] != null ? Map<String, dynamic>.from(json['content']) : null,
      currentQuestionIndex: json['current_question_index'] ?? 0,
      inviterScore: json['inviter_score'] ?? 0,
      invitedScore: json['invited_score'] ?? 0,
      winnerId: json['winner_id'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inviter_id': inviterId,
      'invited_id': invitedId,
      'theme': theme,
      'xp_bet': xpBet,
      'status': status.value,
      'content': content,
      'current_question_index': currentQuestionIndex,
      'inviter_score': inviterScore,
      'invited_score': invitedScore,
      'winner_id': winnerId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Battle copyWith({
    String? id,
    String? inviterId,
    String? invitedId,
    String? theme,
    int? xpBet,
    BattleStatus? status,
    Map<String, dynamic>? content,
    int? currentQuestionIndex,
    int? inviterScore,
    int? invitedScore,
    String? winnerId,
    DateTime? createdAt,
  }) {
    return Battle(
      id: id ?? this.id,
      inviterId: inviterId ?? this.inviterId,
      invitedId: invitedId ?? this.invitedId,
      theme: theme ?? this.theme,
      xpBet: xpBet ?? this.xpBet,
      status: status ?? this.status,
      content: content ?? this.content,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      inviterScore: inviterScore ?? this.inviterScore,
      invitedScore: invitedScore ?? this.invitedScore,
      winnerId: winnerId ?? this.winnerId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
