import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/presence_service.dart';
import '../../services/battle_service.dart';
import '../../data/remote/supabase_service.dart';
import '../../data/models/battle_model.dart';
import 'waiting_room_screen.dart';
import '../widgets/challenge_invitation_bottom_sheet.dart';

class VersusScreen extends StatefulWidget {
  const VersusScreen({super.key});

  @override
  State<VersusScreen> createState() => _VersusScreenState();
}

class _VersusScreenState extends State<VersusScreen> with SingleTickerProviderStateMixin {
  int _wagerXp = 50;
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _pulseController;
  
  final PresenceService _presenceService = PresenceService();
  final BattleService _battleService = BattleService();
  List<Map<String, dynamic>> _onlineUsers = [];
  StreamSubscription? _presenceSubscription;
  StreamSubscription? _invitationSubscription;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _setupPresence();
    _listenForInvitations();
  }

  void _setupPresence() {
    final user = SupabaseService.client.auth.currentUser;
    if (user != null) {
      _presenceService.joinLobby({
        'id': user.id,
        'pseudo': user.userMetadata?['pseudo'] ?? 'Élève Kalan',
        'avatar': user.userMetadata?['avatar_url'] ?? 'assets/avatars/avatar1.png',
        'xp': user.userMetadata?['xp'] ?? 0,
      });
    }

    _presenceSubscription = _presenceService.presenceStream.listen((presenceState) {
      if (mounted) {
        final List<Map<String, dynamic>> users = [];
        presenceState.forEach((key, value) {
          for (var presence in value) {
            if (presence.payload['id'] != user?.id) {
              // Éviter les doublons si même utilisateur connecté plusieurs fois
              if (!users.any((u) => u['id'] == presence.payload['id'])) {
                users.add(Map<String, dynamic>.from(presence.payload));
              }
            }
          }
        });
        setState(() {
          _onlineUsers = users;
        });
      }
    });
  }

  void _listenForInvitations() {
    _invitationSubscription = _battleService.subscribeToInvitations().listen((invitations) {
      if (invitations.isNotEmpty && mounted) {
        final invitation = invitations.first;
        _showInvitation(invitation);
      }
    });
  }

  void _showInvitation(Battle invitation) async {
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ChallengeInvitationBottomSheet(
        battle: invitation,
        inviterName: "Un ami", 
      ),
    );

    if (accepted == true && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => WaitingRoomScreen(battleId: invitation.id),
        ),
      );
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _searchController.dispose();
    _presenceSubscription?.cancel();
    _invitationSubscription?.cancel();
    _presenceService.leaveLobby();
    super.dispose();
  }

  ImageProvider _getAvatarImage(String? avatar) {
    if (avatar == null || avatar.isEmpty) {
      return const AssetImage('assets/avatars/avatar1.png');
    }
    if (avatar.startsWith('assets/')) {
      return AssetImage(avatar);
    }
    return NetworkImage(avatar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EC),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2D5C14)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Mode Versus', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2D5C14))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard(),
            const SizedBox(height: 25),
            _buildWagerSelector(),
            const SizedBox(height: 25),
            _buildSearchBox(),
            const SizedBox(height: 20),
            const Text(
              'Élèves en ligne',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF2A1A08)),
            ),
            const SizedBox(height: 10),
            _buildFriendsList(),
            const SizedBox(height: 25),
            _buildQuickMatchButton(),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black.withOpacity(0.03)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('⚔️', style: TextStyle(fontSize: 32)),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Défis en temps réel !',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF2A1A08)),
                ),
                SizedBox(height: 4),
                Text(
                  'Mise tes points XP, invite un ami à réviser, et remporte la totalité des points misés en finissant premier au quiz !',
                  style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.4, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWagerSelector() {
    final List<int> presetWagers = [50, 100, 200, 500];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choisis ta mise (XP)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF2A1A08)),
        ),
        const SizedBox(height: 12),
        Row(
          children: presetWagers.map((wager) {
            final isSelected = _wagerXp == wager;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: wager == presetWagers.first ? 0 : 4,
                  right: wager == presetWagers.last ? 0 : 4,
                ),
                child: GestureDetector(
                  onTap: () => setState(() => _wagerXp = wager),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF2D5C14) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? Colors.transparent : const Color(0xFFE0D8CC),
                        width: 1,
                      ),
                      boxShadow: isSelected
                          ? [BoxShadow(color: const Color(0xFF2D5C14).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))]
                          : [],
                    ),
                    child: Text(
                      '$wager XP',
                      style: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF2A1A08),
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSearchBox() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() {}),
        decoration: InputDecoration(
          hintText: "Rechercher un pseudo...",
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13, fontWeight: FontWeight.w500),
          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF2D5C14)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.black.withOpacity(0.03)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.black.withOpacity(0.03)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF2D5C14), width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildFriendsList() {
    final filteredUsers = _onlineUsers.where((u) {
      final pseudo = u['pseudo']?.toString().toLowerCase() ?? '';
      final search = _searchController.text.toLowerCase();
      return pseudo.contains(search);
    }).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withOpacity(0.02)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: filteredUsers.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: Text('Aucun élève en ligne', style: TextStyle(color: Colors.grey))),
            )
          : ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredUsers.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade100),
              itemBuilder: (context, index) {
                final user = filteredUsers[index];

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: Stack(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(shape: BoxShape.circle),
                        child: ClipOval(child: Image(image: _getAvatarImage(user['avatar']), fit: BoxFit.cover)),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  title: Text(
                    user['pseudo'] ?? 'Élève',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2A1A08)),
                  ),
                  subtitle: Row(
                    children: [
                      Text('En ligne', style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                      const SizedBox(width: 8),
                      Text('•', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                      const SizedBox(width: 8),
                      Text('${user['xp'] ?? 0} XP', style: const TextStyle(fontSize: 11, color: Color(0xFF5A8A20), fontWeight: FontWeight.w700)),
                    ],
                  ),
                  trailing: ElevatedButton(
                    onPressed: () => _sendInvitation(user['id']),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2D5C14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                    child: const Text('Défier', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                );
              },
            ),
    );
  }

  void _sendInvitation(String invitedId) async {
    try {
      final battle = await _battleService.createBattle(
        invitedId: invitedId,
        theme: 'Général',
        xpBet: _wagerXp,
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WaitingRoomScreen(battleId: battle.id),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l\'envoi du défi: $e')),
        );
      }
    }
  }

  Widget _buildQuickMatchButton() {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.98, end: 1.02).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
      ),
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF3D2008), Color(0xFF5C3317)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3D2008).withOpacity(0.25),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: InkWell(
          onTap: () {
             ScaffoldMessenger.of(context).showSnackBar(
               const SnackBar(content: Text('Matchmaking bientôt disponible !')),
             );
          },
          borderRadius: BorderRadius.circular(20),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.flash_on_rounded, color: Color(0xFFFAC775), size: 24),
              SizedBox(width: 10),
              Text(
                'Matchmaking Rapide',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

