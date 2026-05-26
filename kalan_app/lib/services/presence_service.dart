import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/remote/supabase_service.dart';

class PresenceService {
  static final PresenceService _instance = PresenceService._internal();
  factory PresenceService() => _instance;
  PresenceService._internal();

  final SupabaseClient _client = SupabaseService.client;
  RealtimeChannel? _lobbyChannel;
  final _presenceController = StreamController<Map<String, List<Presence>>>.broadcast();

  /// Rejoint le lobby et annonce sa présence
  void joinLobby(Map<String, dynamic> userInfo) {
    if (_lobbyChannel != null) {
      leaveLobby();
    }

    _lobbyChannel = _client.channel('lobby', opts: const RealtimeChannelConfig(self: true));

    _lobbyChannel!
        .onPresenceSync((payload) {
          final state = _lobbyChannel!.presenceState();
          // Convert List<SinglePresenceState> to Map<String, List<Presence>>
          final Map<String, List<Presence>> mappedState = {};
          for (var entry in state) {
            mappedState[entry.key] = entry.presences;
          }
          _presenceController.add(mappedState);
        })
        .subscribe((status, [error]) async {
          if (status == RealtimeSubscribeStatus.subscribed) {
            await _lobbyChannel!.track(userInfo);
          }
        });
  }

  /// Quitte le lobby
  void leaveLobby() {
    _lobbyChannel?.unsubscribe();
    _lobbyChannel = null;
    _presenceController.add({});
  }

  /// Stream des utilisateurs présents dans le lobby
  Stream<Map<String, List<Presence>>> get presenceStream => _presenceController.stream;
}
