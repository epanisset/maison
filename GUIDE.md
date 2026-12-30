# Mise en ligne (à faire sur ordinateur, avec des comptes perso)

## 1. Supabase (données)
1. Créer un compte sur supabase.com puis un projet (région Europe).
2. SQL Editor : coller tout `supabase.sql`, puis Run.
3. Authentication > Users > Add user > Create new user : e-mail `famille@maison.local`,
   mot de passe familial (long : une phrase), cocher "Auto Confirm User".
4. Authentication > Sign In / Providers : désactiver "Allow new users to sign up".
5. Bouton "Connect" (ou Settings > API Keys) : noter l'URL du projet et la clé **publishable**.

## 2. Gemini (idées de recettes)
1. aistudio.google.com avec ton compte Google perso > créer une clé d'API (sans activer la facturation).
2. Supabase > Edge Functions > Secrets : ajouter `GEMINI_API_KEY`.
3. Edge Functions > nouvelle fonction via l'éditeur, nommée exactement `idees` : coller `fonction-idees.ts`, Deploy.
4. Dans les réglages de la fonction, désactiver "Verify JWT" (la fonction vérifie elle-même la connexion).

## 3. GitHub (l'appli)
1. Modifier `config.js` avec l'URL et la clé publishable.
2. Le dépôt `maison` contient déjà les fichiers.
3. Settings > Pages > Deploy from a branch > `main` / `(root)` > Save.
4. L'adresse s'affiche après une minute ou deux.

## 4. Téléphones
Ouvrir l'adresse dans Chrome > menu ⋮ > "Ajouter à l'écran d'accueil". Saisir le mot de passe familial.

## Si ça bloque
- "Connexion impossible" : projet Supabase en pause (le relancer depuis le tableau de bord) ou `config.js` erroné.
- Idées en échec : Edge Functions > idees > Logs. Si le modèle n'existe plus, ajouter un secret `GEMINI_MODEL`
  avec le nom d'un modèle Flash gratuit affiché dans AI Studio.

## Agenda partagé avec la famille élargie
1. SQL Editor : exécuter `agenda.sql` (une seule fois, après `supabase.sql`).
2. Pour chaque foyer : Authentication > Users > Add user, e-mail `identifiant@maison.local`, cocher "Auto Confirm User".
3. Dans l'appli, compte familial > Agenda > Accès de la famille élargie : saisir l'identifiant et le nom affiché.
4. Le foyer se connecte avec son identifiant et son mot de passe : il ne voit que l'agenda (hors entrées privées).
