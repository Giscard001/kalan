# Backend & Supabase - Mode Arène (Défi)

## 1. Schéma SQL (Table `battles`)

```sql
-- Création de la table 'battles'
CREATE TABLE battles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    inviter_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    invited_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    theme TEXT DEFAULT 'Général',
    xp_bet INT DEFAULT 50,
    status TEXT DEFAULT 'invitation_sent', -- invitation_sent, generating, in_progress, finished, abandoned, refused
    content JSONB, -- Contiendra les 10 flashcards et 10 quiz générés par Qwen
    current_question_index INT DEFAULT 0,
    inviter_score INT DEFAULT 0,
    invited_score INT DEFAULT 0,
    winner_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Activation de Realtime pour la table battles
ALTER PUBLICATION supabase_realtime ADD TABLE battles;
```

## 2. Fonctions RPC (Stored Procedures)

### `submit_answer`
Gère la validation des réponses et la mise à jour des scores en temps réel.
```sql
CREATE OR REPLACE FUNCTION submit_answer(
    p_battle_id UUID,
    p_user_id UUID,
    p_question_index INT,
    p_answer TEXT
) RETURNS void AS $$ ... $$;
```

### `abandon_battle`
Déclare l'autre joueur vainqueur en cas de déconnexion ou abandon.
```sql
CREATE OR REPLACE FUNCTION abandon_battle(p_battle_id UUID, p_loser_id UUID) RETURNS void AS $$ ... $$;
```

### `finish_battle`
Finalise la partie et compare les scores pour désigner le vainqueur.
```sql
CREATE OR REPLACE FUNCTION finish_battle(p_battle_id UUID) RETURNS void AS $$ ... $$;
```

## 3. Changements Majeurs
- **Supprimé** : Les Edge Functions (serverless) pour la génération, remplacées par un appel direct à l'API Qwen depuis le client pour plus de réactivité.
- **Ajouté** : Support complet du Realtime pour la synchronisation des écrans entre les deux joueurs.
