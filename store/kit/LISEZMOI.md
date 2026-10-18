# Les méditations 5.0.12 — préparer la mise à jour sur Google Play et l'App Store

Kit préparé le 18 octobre 2026 depuis pop-os. Il sert à mettre à jour les deux fiches
(textes, icône, bandeau, captures) et à préparer la version, **sans rien publier** :
les deux boutons finaux restent à presser à la main.

Ce document s'adresse autant à Pierre qu'à Claude sur le Mac (Claude Desktop / Claude Code
pour le terminal, Claude in Chrome pour la Play Console et App Store Connect). Claude : lis-le
en entier avant la première commande, et ne contourne jamais les deux règles de la fin.

## 1. État des lieux

| | En ligne aujourd'hui | À publier |
|---|---|---|
| Google Play (`enpleineconscience.lesmeditations`) | 5.0.4 (mars 2026) | versionCode **50012**, poussé par Codemagic sur la piste **beta** |
| App Store (`ch.enpleineconscience.lesmeditations`, id 1059249936) | 5.0.4 (12 mars 2026) | version **50.0.12** (build 50012), poussé par Codemagic sur **TestFlight** |

Deux choses à savoir :
- Le numéro visible sur l'App Store sera **50.0.12** (c'est le `MARKETING_VERSION` du projet iOS,
  choisi en septembre ; Apple exige un numéro croissant). Si tu préfères 5.0.12, il faut un
  nouveau build Codemagic ; le kit suppose 50.0.12.
- Les captures iPhone/iPad sont la surface Flutter de l'app rendue aux dimensions Apple
  (1320×2868 et 2064×2752) sur l'émulateur Android. Même interface, à une nuance près : la
  flèche « retour » ← des écrans 2 et 3 est une × sur iOS.

## 2. Contenu du kit

```
LISEZMOI.md                 ce document
kit.sh                      les commandes (deps, pull, check, play-dry, play, play-promote, ios)
fastlane/Fastfile, Appfile  la mécanique (supply pour Play, deliver pour l'App Store)
fastlane/.env.example       à copier en fastlane/.env avec les clés
fastlane/metadata/android/{fr-FR,en-US}/
    title, short_description, full_description, changelogs/50012.txt (notes de version)
    images/icon.png 512², images/featureGraphic.png 1024×500, images/phoneScreenshots/1-5.png 1080×1920
fastlane/metadata/ios/{fr-FR,en-US}/
    name, subtitle, keywords, promotional_text, description, release_notes
fastlane/screenshots/ios/fr-FR/   5 captures iPhone 6,9" + 5 captures iPad 13"
images/                     les mêmes images en vrac, pour un envoi à la main dans le navigateur
```

Relis les textes avant d'envoyer (`fastlane/metadata/**/*.txt`) : la description reprend
celle en ligne, mise au goût de la 5.0.12 (catégories, « Garder sur le téléphone », onglet
Hors ligne, grands caractères, mode sombre). La ligne « Application développée avec Claude Code
à partir d'Anytime Podcast Player » est à ta discrétion.

## 3. Préalables sur le Mac (une fois)

1. **fastlane** : `./kit.sh deps` (installe via Homebrew s'il manque ; Homebrew lui-même : https://brew.sh).
2. **Clé Google Play** : la clé JSON d'un compte de service qui a accès à l'app. Celle qui est
   dans Codemagic (groupe `google_play_credentials`) convient si tu as encore le fichier.
   Sinon : Play Console → Paramètres → Accès à l'API → le compte de service → « Gérer » (Google
   Cloud) → Clés → Ajouter une clé → JSON. Le compte doit avoir le droit *Gérer les versions*
   et *Modifier la fiche* sur l'app.
3. **Clé App Store Connect** : appstoreconnect.apple.com → Utilisateurs et accès → Intégrations
   → App Store Connect API → Clés d'équipe → Générer, rôle **App Manager**. Note le *Key ID*,
   l'*Issuer ID* et télécharge le `.p8` (une seule fois possible).
   Sans clé : mettre `FASTLANE_USER` dans `.env` ; fastlane demandera le mot de passe et le code
   à deux facteurs dans le terminal (ça marche, c'est juste interactif).
4. `cp fastlane/.env.example fastlane/.env` et compléter les chemins.

## 4. Déroulé (Claude dans le terminal)

```
./kit.sh deps          # fastlane présent
./kit.sh pull          # sauvegarde des fiches ACTUELLES dans fastlane/pulled/ + liste des langues en ligne
./kit.sh check         # langues kit vs en ligne, longueurs, dimensions
```
Le `check` dit si une langue du kit (`en-US`, par exemple) n'existe pas en ligne : l'envoyer
**ajouterait** cette langue à la fiche. Ne pas l'ajouter sans l'accord de Pierre : supprimer le
dossier de langue dans `fastlane/metadata/android/` et/ou `fastlane/metadata/ios/`. Si la langue
en ligne est `fr-CH` ou `fr-CA` plutôt que `fr-FR`, renommer le dossier `fr-FR` du kit en
conséquence (idem dans `fastlane/screenshots/ios/`).

Comparer aussi `fastlane/pulled/android/<langue>/images/featureGraphic.png` avec le nouveau
bandeau : le kit **remplace** le bandeau et l'icône en ligne. Si l'ancien bandeau plaît
davantage, supprimer `images/featureGraphic.png` et `images/icon.png` du kit avant d'envoyer.

```
./kit.sh play-dry      # Google valide tout sans rien enregistrer
./kit.sh play          # textes + icône + bandeau + captures de la fiche Play
./kit.sh play-promote  # le build 50012 passe de beta à production, en BROUILLON, avec ses notes
./kit.sh ios           # version 50.0.12 dans App Store Connect : textes + captures, rien de soumis
./kit.sh ios 50012     # idem en attachant le build 50012 (une fois son traitement TestFlight fini)
```

Si `play-promote` ne trouve pas 50012 sur beta (Codemagic n'a pas publié, ou autre piste) :
télécharger le `.aab` depuis la page du build Codemagic, puis
`fastlane android upload_aab aab:/chemin/app-release.aab` (brouillon de production aussi).

Si `play` s'arrête sur « changesNotSentForReview », le Fastfile réessaie tout seul avec l'option
voulue ; il faudra alors un clic de plus dans la Console (Aperçu de la publication →
Envoyer pour examen).

## 5. Les boutons finaux (Pierre, avec Claude in Chrome pour vérifier)

**Google Play** — https://play.google.com/console → Les méditations → Production.
Un brouillon « 50012 » attend, avec les notes de version. Vérifier la fiche (Présence sur le
Store → Fiche principale : textes, icône, bandeau, 5 captures), puis **Examiner la version**
→ **Déployer en production**. Si la Console signale des déclarations à mettre à jour (sécurité
des données, public cible), elles bloquent le déploiement : les régler d'abord.

**App Store** — https://appstoreconnect.apple.com → Mes apps → Les méditations.
La version **50.0.12** est préparée : vérifier textes et captures (iPhone 6,9" et iPad 13"),
choisir le build 50012 s'il n'est pas déjà attaché (il doit avoir fini son traitement
TestFlight ; déclaration de chiffrement éventuelle à confirmer), puis **Ajouter pour examen**
→ **Soumettre à l'examen**. Diffusion : laisser « manuelle » ou « automatique » selon ton choix.

Claude in Chrome : ouvrir ces deux pages, lire ce qui est affiché, confirmer que tout y est,
puis **s'arrêter avant le bouton** et le laisser à Pierre.

## 6. Si fastlane ne veut pas (plan B, dans le navigateur)

Tout est aussi dans `images/` et dans les `.txt` : Claude in Chrome peut coller les textes et
déposer les images dans la Fiche principale (Play) et sur la page de version (App Store) avec son
outil d'envoi de fichiers. Ordre des captures : 1 accueil, 2 catégorie, 3 lecture, 4 accueil
pendant la lecture, 5 mode sombre. Le build, lui, est déjà sur beta / TestFlight : il suffit de
« Promouvoir la version » (Play) ou de le choisir (App Store).

## 7. Deux règles pour Claude sur le Mac

- Ne jamais mettre `submit_for_review: true`, `release_status: completed`, ni cliquer sur
  « Déployer », « Soumettre », « Envoyer pour examen ». Ces clics sont ceux de Pierre.
- Rien ne remplace la relecture des fiches dans la Console et App Store Connect après l'envoi :
  dire ce qui est affiché, pas ce qui a été envoyé.
