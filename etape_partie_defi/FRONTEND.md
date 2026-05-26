# Frontend (Flutter) - Mode Arène (Défi)

## 1. Architecture et Flux Synchrone
Le mode Arène est 100% temps réel et synchrone. Les deux joueurs voient la même chose au même moment.

### Flux de navigation :
1. **Lobby (`BattleLobbyScreen`)** : Recherche d'adversaires en ligne.
2. **Setup (`BattleSetupScreen`)** : Choix du thème et de la mise en XP.
3. **Invitation (`BattleInvitationScreen` / `BottomSheet`)** : L'adversaire reçoit l'invitation.
4. **Salle d'attente (`WaitingRoomScreen`)** : Une fois accepté, l'IA Qwen génère le contenu.
5. **Révision (`DuelFlashcardReviewScreen`)** : 10 flashcards défilent (10s par carte).
6. **Quiz (`DuelGameScreen`)** : 10 questions (15s par question).
7. **Résultat (`ChallengeResultScreen`)** : Calcul des scores et attribution des XP.

## 2. Interfaces Clés (Presentation)
- `lib/presentation/screens/battle_lobby_screen.dart` : Gestion des utilisateurs en ligne.
- `lib/presentation/screens/waiting_room_screen.dart` : Synchronisation du démarrage.
- `lib/presentation/screens/duel_flashcard_review_screen.dart` : Mode révision automatique.
- `lib/presentation/screens/duel_game_screen.dart` : Mode Quiz temps réel avec avatars en bas.
- `lib/presentation/widgets/challenge_invitation_bottom_sheet.dart` : Notification interactive.

## 3. Services et Connexions
- `lib/services/battle_service.dart` : Orchestrateur CRUD et Realtime pour les défis.
- `lib/services/presence_service.dart` : Gère le statut en ligne via le Heartbeat.
- `lib/services/local_ai_service.dart` : Génération du contenu via Qwen (Online).

## 4. Routes et Chemins
Les écrans sont accessibles via les chemins standards dans `lib/presentation/screens/`. Le passage d'un écran à l'autre se fait via `Navigator.pushReplacement` pour assurer la synchronisation.
