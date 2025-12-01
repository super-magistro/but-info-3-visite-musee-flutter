# Avoir le template de commit
```
git config commit.template .gitmessage.txt
```

## Initialisation du projet

- Installer les dépendances

```bash
flutter pub get
```

- Copier `.env.sae` dans le fichier `.env`
Ce fichier contient les variables d'environnement nécessaires au bon fonctionnement de l'application pour le musée de La Rochelle ainsi que le musée Hébre de Rochefort.
```bash
cp .env.sae .env
```

Pour changer le musée cible, il faut décommenter les lignes correspondantes dans le fichier `.env` :
```env
# Data Rochefort
# SLUG_MUSEE='musee-hebre-rochefort'
# NOM_MUSEE='Musée Hèbre Rochefort'
```

- Initialiser les Mocks pour les tests

```bash
dart run build_runner build -d
```

- Lancer les tests

```bash
flutter test
```

- Lancer l'app

```bash
flutter run lib/main.dart
```

## Arborescence du projet

```
lib
├── main.dart
├── domain/
│   ├── models/
│   ├── repository/
|── presentation/
│   ├── cubit/
│   ├── pages/  
│   ├── styles/
│   ├── widgets/
│     ├── atomes/
│     ├── molecules/
│     ├── organismes/
│     ├── templates/
│   ├── utils/
|── routes/
│   ├── app_router.dart
|–– textes/
│   ├── textes_messages_anecdotes.dart
│   ├── textes_messages_oeuvre.dart
│   ├── textes_messages_parcours.dart
|–– utils/
```

L'ensemble des données (images, json) est stocké dans le dossier `assets/data/`. Dans ce dossier, vous trouverez les deux JSONs principaux :
- `museum-de-la-rochelle.json` : données du musée de La Rochelle
- `museum-hebre-rochefort.json` : données du musée Hébre de Rochefort
Les images sont stockées dans le dossier `assets/data/images/` et sont référencées dans les JSONs.