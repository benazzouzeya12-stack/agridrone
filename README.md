# 🚁 AgriDrone — Drone agricole hexacoptère + application mobile

> Surveillez vos cultures et pilotez l'arrosage / la pulvérisation depuis une application mobile.

![Flutter](https://img.shields.io/badge/Flutter-App_mobile-0081A7?style=flat-square)
![ArduPilot](https://img.shields.io/badge/ArduPilot-APM_2.8-00AFB9?style=flat-square)
![Hexacopter](https://img.shields.io/badge/Drone-Hexacopt%C3%A8re-F07167?style=flat-square)

Projet académique — ISET Charguia, Licence Technologie de l'Informatique, Systèmes Embarqués et Mobiles.

---

## 📖 Présentation

**AgriDrone** est un projet de drone agricole de type **hexacoptère** (6 moteurs), piloté par un contrôleur de vol **APM 2.8 (ArduPilot)**. Il est accompagné d'une **application mobile Flutter** qui permet de suivre l'état du drone, de surveiller les cultures et de gérer les opérations agricoles (arrosage, pulvérisation).

## ✨ Fonctionnalités de l'application

L'application comporte **4 pages** :

| Page | Description |
|---|---|
| 🏠 **Accueil** | Vue générale : état du drone, batterie, connexion, accès rapide |
| 📡 **Surveillance** | Suivi en temps réel du vol et de la zone cultivée |
| 🕘 **Historique** | Liste des missions et opérations effectuées |
| 🌱 **Agriculture** | Gestion de l'arrosage et de la pulvérisation, explication du fonctionnement |

## 🔧 Matériel du drone

| Composant | Rôle |
|---|---|
| Frame hexacoptère | Structure du drone (6 bras) |
| 6 moteurs brushless | Propulsion |
| 6 ESC | Contrôle de la vitesse des moteurs |
| Hélices | Portance et poussée |
| Contrôleur de vol **APM 2.8 (ArduPilot)** | Cerveau du drone : stabilisation et navigation |
| Module **GPS** | Positionnement et vol autonome |
| Batterie **LiPo** | Alimentation |
| Système d'arrosage / pulvérisation | Réservoir + pompe (partie agricole) |

## 🏗️ Architecture

```
Application Flutter ◄──► Liaison de communication ◄──► APM 2.8 (ArduPilot) ──► ESC ──► Moteurs
                                                              │
                                                              ├── GPS
                                                              └── Capteurs / pompe d'arrosage
```

## 💻 Technologies

- **Flutter / Dart** — application mobile
- **ArduPilot** + **Mission Planner** — configuration et calibration du drone
- **MAVLink** — protocole de communication drone ↔ application

## 🚀 Installation de l'application

```bash
# Cloner le projet
git clone https://github.com/VOTRE_COMPTE/agridrone.git
cd agridrone

# Installer les dépendances
flutter pub get

# Lancer l'application
flutter run
```

**Prérequis :** Flutter SDK, Android Studio, un téléphone Android ou un émulateur.

## 📁 Structure du projet

```
agridrone/
├── lib/
│   ├── main.dart
│   ├── pages/
│   │   ├── accueil.dart
│   │   ├── surveillance.dart
│   │   ├── historique.dart
│   │   └── agriculture.dart
│   └── widgets/
├── assets/
├── docs/            # Compte rendu, schémas, documentation
└── README.md
```

## 📸 Aperçu

> Ajouter ici les captures d'écran de l'application et les photos du drone :
>
> `![Accueil](assets/screens/accueil.png)`
> `![Drone](docs/drone.jpg)`

## 🔮 Améliorations futures

- Vol autonome avec plan de mission (waypoints) sur la parcelle
- Caméra embarquée pour l'analyse de la santé des cultures
- Alertes en temps réel (batterie faible, perte de signal)
- Export des rapports de mission

## 👩‍💻 Auteure

**Eya Ben Azzouz** — ISET Charguia

## 📄 Licence

Projet académique — libre d'utilisation à des fins éducatives.
