# Installer l'app sur son iPhone, depuis Ubuntu

Sans Mac et sans compte payant. Le workflow « IPA » compile l'app sans la signer.
Sur le PC, [iloader](https://github.com/nab138/iloader) la signe avec un compte Apple gratuit, puis l'installe par câble.

## 1. Récupérer l'IPA
Dans GitHub, onglet « Actions », « IPA », « Run workflow ». À la fin, télécharger `Widgets.ipa` dans « Artifacts ».

## 2. Préparer le PC (une seule fois)
1. Installer le service qui parle à l'iPhone : `sudo apt install usbmuxd`
2. Télécharger `iloader-linux-amd64.deb` sur https://github.com/nab138/iloader/releases. Les seules sources officielles sont cette page et iloader.app.
3. L'installer, depuis le dossier de téléchargement : `sudo apt install ./iloader-linux-amd64.deb`

iloader demande un compte Apple et son mot de passe. C'est un outil libre, mais il n'est pas fait par Apple.
Le plus prudent est de créer un compte Apple gratuit qui ne sert qu'à cela. L'iPhone garde son compte habituel.

## 3. Installer
1. Brancher l'iPhone, le déverrouiller, et toucher « Se fier ».
2. Dans iloader, se connecter, puis choisir d'importer un IPA, et prendre `Widgets.ipa`.
3. Sur l'iPhone, dans Réglages, « Confidentialité et sécurité », activer « Mode développeur ». L'iPhone redémarre.
   L'option n'apparaît parfois qu'après une première tentative d'installation.
4. Dans Réglages, « Général », « VPN et gestion de l'appareil », faire confiance au compte Apple utilisé.
5. Ouvrir l'app une fois, et autoriser la position et le calendrier.
6. Toucher longuement l'écran d'accueil, « Modifier », « Ajouter un widget », puis chercher « Widgets ».

## Limites du compte gratuit
- L'app marche **7 jours**. Ensuite, refaire l'installation avec le même compte et le même IPA. Il ne faut pas supprimer l'app avant.
- 3 apps installées de cette façon au plus, et environ 10 identifiants par semaine. L'app en utilise 2 : elle et son extension.

Avec le compte payant (99 $ par an), la signature dure un an.

## À vérifier sur l'iPhone
- [ ] Les cinq widgets apparaissent dans la galerie.
- [ ] Les horloges avancent à chaque minute, même après deux heures.
- [ ] Toucher une horloge ou la grille du mois n'ouvre rien.
- [ ] Toucher la météo ou la pluie ouvre Météo. Toucher l'agenda ouvre Calendrier.
- [ ] La météo et la ville sont justes.
- [ ] Les événements et les points sont justes.
- [ ] Le réglage « Apparence » marche : Automatique, Sombre, Clair.
- [ ] Tout reste lisible en mode teinté et en mode transparent.
