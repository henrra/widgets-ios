# Widgets iPhone de Rado

Application iOS personnelle qui contient des widgets d'écran d'accueil. Elle remplace quatre widgets faits dans l'app Claude (JavaScript), trop limités.
Le code d'origine est dans `reference/`, les images du rendu voulu dans `reference/images/`. Ce sont des modèles à reproduire, pas du code à exécuter.

## Avec qui tu travailles
- Développeur .NET / C#. Débute en Swift : explique ce qui est propre à Swift, pas les bases de la programmation.
- Réponds en français simple, avec des phrases courtes.

## Contraintes
- **Pas de Mac**, seulement un PC sous Ubuntu 26.04. SwiftUI et WidgetKit ne se compilent pas sous Linux : l'app et les widgets passent par GitHub Actions (runner macOS).
- La logique pure (dates, semaines ISO, grille du mois, textes de pluie, lecture de la météo) va dans un paquet Swift séparé, sans SwiftUI. Elle peut ainsi être testée sur le PC avec `swift test` (Swift pour Linux ou image Docker `swift`), sans utiliser de minutes macOS.
- Tout en Swift : SwiftUI + WidgetKit. Pas de Flutter ni de MAUI, car l'interface d'un widget doit de toute façon être en SwiftUI.
- Pas encore de compte Apple Developer payant (99 $ par an). Étape 1 sans signature, sur simulateur. TestFlight ensuite.
- Jamais de clé, certificat ou mot de passe dans le dépôt : uniquement dans les Secrets GitHub.
- Cible : iOS 27, pour iPhone (runner GitHub `xcode-27`).

## Étapes
1. Projet décrit en texte (par exemple XcodeGen, `project.yml`), pour ne jamais avoir besoin d'ouvrir Xcode : une app et une extension de widgets.
2. Workflow GitHub Actions : compile pour le simulateur, sans signature, puis produit des images des widgets (téléchargeables en « artifact »). Le plus fiable est de dessiner les vues SwiftUI en PNG dans un test (`ImageRenderer`), en clair et en sombre.
3. **Horloge à aiguilles**, petit carré.
4. **Calendrier du mois**, rectangle, d'abord sans météo.
5. Météo du calendrier, puis widget **Pluie**, puis **Horloge numérique**.
6. Événements du calendrier de l'iPhone (EventKit) : demandé au début, impossible dans les widgets Claude.
7. Installer sur l'iPhone 18 Pro de Rado seulement : le workflow « IPA » crée un IPA non signé, installé depuis Ubuntu avec iloader (`docs/IPHONE.md`). TestFlight est prêt mais facultatif (`docs/TESTFLIGHT.md`).

Fais une étape à la fois, et attends les images du workflow avant de passer à la suivante.
Les minutes macOS de GitHub sont comptées sur un dépôt privé : évite les lancements inutiles.

## Style commun
Sombre par défaut, même si l'iPhone est en mode clair. Réglage « Apparence » : Automatique, Sombre, Clair (AppIntentConfiguration).

| Rôle | Clair | Sombre |
|---|---|---|
| Fond | #FBF7F4 | #121214 |
| Grands textes | #2B0A4A | #FFFFFF |
| Petits textes | #7A3E9D | #CDB5EE |
| Accent (température, semaine en cours) | #D6006C | #FF5CA0 |
| Aiguille des heures | #8A2BFF | #A66EFF |
| Aiguille des minutes | #E8104F | #FF4868 |
| Traits du cadran | #8A2BFF à 60 % | #A66EFF à 60 % |
| Nuage | #8A2BFF | #B07CFF |
| Soleil | #E07000 | #FFD15C |
| Pastille du jour (dégradé de gauche à droite, chiffre blanc) | #8A2BFF vers #E0104F | pareil |
| Barres de pluie (dégradé de bas en haut) | #8A2BFF vers #F01446 | #A66EFF vers #FF4868 |

- Police système (SF Pro). Formes rondes plutôt que carrées.
- Textes en français, semaines ISO (lundi en premier).

## Les widgets
### Horloge à aiguilles (`reference/horloge-aiguilles.js.txt`)
- 12, 3, 6 et 9 en chiffres, huit traits, deux aiguilles arrondies, pas de trotteuse.
- Toucher ne fait rien de particulier.
- Timeline : une entrée par minute, une heure à l'avance.

### Calendrier du mois (`reference/calendrier.js.txt`)
- À gauche, environ un quart : « dim 27 » en grand, icône et température, « ↓5° ↑10° », ville.
- À droite : le mois, avec les numéros de semaine (colonne « Sem »).
- Aujourd'hui dans une pastille ronde. Pas d'heure dans ce widget.
- Un point sous les jours qui ont un événement (EventKit).
- Toucher la météo ouvre Météo d'Apple. Toucher le jour ou le calendrier ne fait rien.

### Agenda (nouveau, sans modèle)
- Rectangle. À gauche « dim 27 » et le nombre d'événements du jour. À droite, les prochains événements sur 14 jours, 5 lignes au plus.
- Toucher ouvre Calendrier d'Apple.

### Horloge numérique (`reference/horloge-numerique.js.txt`)
- L'heure sur une seule ligne, en SF condensée, avec le « : » bien centré.
- 12 points au-dessus et 12 en dessous, un par heure. Dégradé du violet au rouge, l'heure actuelle en vif, les heures à venir en gris.
- Pas de barre, pas de nom du jour dans le petit carré.

### Pluie (`reference/pluie.js.txt`)
- « Pluie dans 20 min » ou « Sec encore 1 h 10 », puis « D'ici 30 min : … ».
- Barres par quart d'heure sur 3 heures. Les 30 prochaines minutes en blanc (prune en clair).

## Météo
Open-Meteo, modèle Météo-France (`models=meteofrance_seamless`), sans clé. Les adresses exactes sont dans le code de référence. Position arrondie à deux décimales.
Demander la position à l'iPhone, ne pas l'écrire dans le code.

## Limites d'iOS à garder en tête
- Pas d'animation continue, pas de défilement, pas de saisie dans un widget. iOS limite le nombre de mises à jour.
- Aucun accès aux alarmes de l'app Horloge.
- Prévoir les modes « teinté » et « transparent » de l'écran d'accueil : sans couleur, l'information doit rester lisible.
