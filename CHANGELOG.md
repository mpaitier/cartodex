# Changelog

Toutes les évolutions notables de Cartodex sont consignées ici. Le format suit [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/) et le projet respecte le [versionnage sémantique](https://semver.org/lang/fr/).

## [Unreleased]

### Ajouté
- Détail d'une carte, ouvert par un appui long dans la grille d'un set : le logo du set, le nom de la carte, son numéro et sa rareté dans la barre du haut, l'illustration en grand, qu'un tap agrandit presque en plein écran (pincer pour zoomer), et la liste des comptes avec, pour chacun, s'il possède la carte. Le compte principal est toujours en tête, suivi des comptes qui ont la carte puis des autres. Un tap sur un compte coche ou décoche la carte pour lui, et la grille du set en tient compte au retour.
- Coût en points de booster dans le détail d'un set : un bandeau sous la barre du haut donne le prix des cartes manquantes du volet affiché dans la boutique du jeu, et le nombre de boosters à ouvrir pour gagner ces points. Il suit les filtres de booster, de rareté et de type. Un tap sur le bandeau détaille le calcul rareté par rareté (prix unitaire × nombre de cartes). Les cartes déjà sur un compte secondaire ne comptent pas, et les sets promo n'ont pas de bandeau. Un réglage des paramètres permet de le masquer.

### Modifié
- Nouvelles sources d'images : ptcgpocket.gg pour les cartes, retrouvées par code de set et numéro, et Pokémon GO Hub pour les logos de sets, les icônes de boosters et les logos d'éléments. La reconstruction des noms de fichiers à partir des noms de cartes (`PocketCardsImageSlug`) disparaît.
- Un set ouvert depuis le profil d'un compte secondaire n'affiche plus par défaut que les cartes que le compte principal n'a pas. Le panneau de filtres propose « En plus du principal » ou « Toutes ses cartes », puis toutes, uniques ou partagées avec un autre compte. Le choix « Partagées » existe aussi dans le sous-filtre des comptes secondaires.

### Corrigé
- Le logo et l'icône de booster de « Special Pack: First Partners » s'affichent, ainsi que les illustrations de ses cartes.

## [1.1.0] - 2026-12-02

### Ajouté
- Écran des paramètres qui regroupe les comptes TCG Pocket, l'affichage des cartes, la synchronisation du référentiel, la synchronisation cloud, le compte cloud et la langue.
- Réglage de l'affichage des cartes : une carte non débloquée peut montrer son numéro au lieu de l'illustration grisée, et une carte possédée seulement par un compte secondaire peut garder sa moitié basse ou sa moitié haute en couleur, ou être entièrement grisée. Chaque choix est prévisualisé sur une carte d'exemple.
- Filtre « cartes uniques » : les cartes qu'un compte secondaire est le seul à posséder, dans le profil du compte et dans le détail d'un set.
- « Mot de passe oublié ? » sur l'écran de connexion, qui envoie un lien de réinitialisation par email.
- « Changer le mot de passe » dans les paramètres, directement dans l'app, et « Définir un mot de passe » pour qu'un compte créé avec Google puisse aussi se connecter par email.
- Suppression du compte cloud depuis les paramètres, avec ses données Firestore, et en option la collection du téléphone.

### Modifié
- L'AppBar de l'accueil ne garde que les statistiques et les paramètres : les boutons comptes, référentiel, cloud et langue sont passés dans les paramètres.
- Avec le filtre Σ, la barre de progression d'une série est coupée en une partie losange et une partie étoile, sur l'accueil comme dans les statistiques. Chaque partie passe au vert quand le compte principal a toute la famille.
- Les images d'un set sont préchargées par lots dès son ouverture, et les caches disque et mémoire ont été agrandis : les cartes déjà vues s'affichent sans nouveau téléchargement.
- La CI utilise la version de Flutter écrite dans `pubspec.yaml` plutôt que la dernière stable.

### Corrigé
- Les illustrations de Nidoran♀ et Nidoran♂ ne se chargeaient pas (mauvais nom de fichier sur pocketcards.net).

## [1.0.0] - 2026-11-10

Première version publique.

### Catalogue
- Référentiel de cartes Pokémon TCG Pocket téléchargé à la demande depuis pokemon-tcg-pocket-database, puis consultable hors ligne.
- Accueil rangé par série (séries lettrées, Deluxe, Promo), avec swipe entre séries, feuille « Toutes les séries » et bandeau de progression par série.
- Tuiles de set avec bordure de progression losange / étoile.
- Filtre de raretés Σ / ◆ / ★ commun à toute l'application.

### Détail d'un set
- Trois volets (losange, tout, alternatif), possession par tap (compte principal) et double-tap (compte secondaire).
- Illustrations colorées, à moitié grisées ou grisées selon la possession.
- Panneau de filtres : booster, rareté, possession, type.
- Grille à 3 ou 5 colonnes au pincement, ajout en masse des cartes affichées.
- Noms de cartes en français quand le référentiel en fournit.

### Comptes et statistiques
- Plusieurs comptes de jeu, un principal et des secondaires, avec les cartes que chaque secondaire possède en plus.
- Tri et filtre par extension de la liste des comptes, modification du nom et du code ami.
- Progression globale et par série au format « X (+Y) / Z ».
- Boosters à ouvrir en priorité, classés selon le nombre moyen de cartes manquantes par ouverture, d'après les taux de tirage.

### Synchronisation cloud
- Compte applicatif Firebase (email ou Google) et fusion des comptes et de la possession avec Firestore.
- Limite de 4 synchronisations sur 24 heures glissantes par compte.
- Règles de sécurité Firestore versionnées dans le dépôt.

### Application
- Interface en français et en anglais, langue au choix dans l'application.
- Identifiant d'application définitif `com.mpaitier.cartodex` et release Android signée.
- Projet iOS compilable (iOS 15 minimum), vérifié par la CI mais pas encore testé sur appareil.
- Tests unitaires du domaine, des use cases et des Blocs, et CI GitHub Actions (analyse, tests, builds Android et iOS).

[Unreleased]: https://github.com/mpaitier/cartodex/compare/v1.1.0...HEAD
[1.1.0]: https://github.com/mpaitier/cartodex/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/mpaitier/cartodex/releases/tag/v1.0.0
