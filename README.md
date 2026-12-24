# TheGoodCorner

An iOS app that lists classified ads from the local API server in `server/`.

[English](#english) · [Français](#français)

## English

### Run the server

```bash
cd server
swift run
```

It listens on `http://localhost:8080`.

### Run the app

Open `TheGoodCorner/TheGoodCorner.xcodeproj` in Xcode 26 or later, pick an iPhone simulator and press Run. The app supports iOS 16 and later.

### Project structure

- `App`: entry point
- `Core`: models and networking
- `Features`: the listings and detail screens
- `Shared`: reusable views and formatters

### Main choices

- MVVM with SwiftUI
- `async`/`await` for networking
- A repository protocol, so the view model can be tested with a fake
- The full feed is loaded once and the category filter runs on the device
- One image placeholder, shared by the list and the detail screen
- If a refresh fails, the list stays on screen with a banner to retry

### Tests

Press `Cmd+U` in Xcode. There are 12 tests and they do not need the server.

### Bonus

Search: it waits until typing pauses, drops outdated results and works with the category filter.

## Français

Une application iOS qui affiche des petites annonces servies par l'API locale du dossier `server/`.

### Lancer le serveur

```bash
cd server
swift run
```

Il écoute sur `http://localhost:8080`.

### Lancer l'application

Ouvrez `TheGoodCorner/TheGoodCorner.xcodeproj` dans Xcode 26 ou plus récent, choisissez un simulateur iPhone puis lancez avec Run. L'application fonctionne à partir d'iOS 16.

### Structure du projet

- `App` : point d'entrée
- `Core` : modèles et réseau
- `Features` : les écrans de liste et de détail
- `Shared` : vues et formateurs réutilisables

### Choix principaux

- MVVM avec SwiftUI
- `async`/`await` pour le réseau
- Un protocole repository, pour tester le view model avec un faux
- Le flux complet est chargé une seule fois et le filtre par catégorie s'applique sur l'appareil
- Une seule image de remplacement, partagée entre la liste et le détail
- Si un rafraîchissement échoue, la liste reste affichée avec un bandeau pour réessayer

### Tests

Appuyez sur `Cmd+U` dans Xcode. Il y a 12 tests et ils fonctionnent sans le serveur.

### Bonus

La recherche : elle attend une pause dans la saisie, ignore les résultats dépassés et fonctionne avec le filtre par catégorie.
