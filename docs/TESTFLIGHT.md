# Installer l'app avec TestFlight

Tout se fait dans un navigateur, sans Mac. Les noms des menus d'Apple peuvent changer un peu.

## 1. Compte Apple Developer
S'inscrire sur https://developer.apple.com/programs/ (99 $ par an). Attendre la confirmation d'Apple.

## 2. Déclarer l'app et l'extension
Sur https://developer.apple.com/account, dans « Identifiers », créer deux « App IDs » de type « App », avec un identifiant « Explicit » :
- `fr.rado.widgets`
- `fr.rado.widgets.extension`

Aucune « Capability » à cocher. Si un identifiant est déjà pris, en choisir un autre et le changer aussi dans `project.yml`.
Celui de l'extension doit commencer par celui de l'app.

## 3. Créer la fiche de l'app
Sur https://appstoreconnect.apple.com, « Apps », « + », « New App » :
- plateforme iOS, langue français, identifiant `fr.rado.widgets` ;
- le nom doit être unique dans tout l'App Store, par exemple « Mes widgets violets » ;
- le SKU est libre, par exemple `widgets`.

## 4. Créer la clé d'envoi
Dans App Store Connect, « Users and Access », « Integrations », « App Store Connect API », « Team Keys » :
- créer une clé avec le rôle **Admin** (Apple l'exige pour signer sans certificat local) ;
- noter « Key ID » et « Issuer ID » ;
- télécharger le fichier `.p8`. Apple ne le donne qu'une fois.

Cette clé donne accès à tout le compte développeur. Ne jamais la mettre dans le dépôt ni dans une conversation.
En cas de doute, la révoquer sur la même page.

## 5. Ajouter les secrets dans GitHub
Dans le dépôt : « Settings », « Secrets and variables », « Actions », « New repository secret ».

| Nom | Valeur |
|---|---|
| `APPLE_TEAM_ID` | « Team ID », dans developer.apple.com/account, « Membership details » |
| `ASC_KEY_ID` | « Key ID » de l'étape 4 |
| `ASC_ISSUER_ID` | « Issuer ID » de l'étape 4 |
| `ASC_KEY_P8` | Tout le texte du fichier `.p8`, lignes BEGIN et END comprises |

## 6. Envoyer
Onglet « Actions », « TestFlight », « Run workflow ». Sans les secrets, le workflow compile mais n'envoie rien.

## 7. Installer
1. App Store Connect, l'app, « TestFlight » : créer un groupe « Internal Testing » et s'y ajouter.
2. Sur l'iPhone, installer l'app TestFlight d'Apple, puis « Widgets ».
3. Ouvrir l'app une fois, et autoriser la position et le calendrier.

Une version TestFlight expire après 90 jours : relancer le workflow pour en avoir une nouvelle.

## À vérifier sur l'iPhone
- [ ] Les cinq widgets apparaissent dans la galerie.
- [ ] Les horloges avancent à chaque minute, même après deux heures.
- [ ] Toucher une horloge ou la grille du mois n'ouvre rien.
- [ ] Toucher la météo ou la pluie ouvre Météo. Toucher l'agenda ouvre Calendrier.
- [ ] La météo et la ville sont justes.
- [ ] Les événements et les points sont justes.
- [ ] Le réglage « Apparence » marche : Automatique, Sombre, Clair.
- [ ] Tout reste lisible en mode teinté et en mode transparent.
