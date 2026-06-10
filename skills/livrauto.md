---
project: livrauto
version: v1
locale: fr-CI
stack: flutter-mobile + lien-paiement-web + ImpactPay
---

# LIVR'AUTO — Cahier des charges et référence projet

Application mobile de répartition automatique et instantanée du paiement à la livraison en Côte d'Ivoire.

---

## 1. Contexte et problématique

### 1.1 Contexte

Dans le secteur de la livraison à domicile en Côte d'Ivoire, un modèle courant consiste pour une **patronne** (propriétaire de boutique ou e-commerçante) à confier ses livraisons à un **livreur indépendant**. Le client règle le colis et les frais de livraison à la réception, directement auprès du livreur.

Ce schéma engendre plusieurs problèmes concrets :

- Le livreur se retrouve à manipuler l'argent de la patronne (montant du colis) en plus de ses propres gains (frais de livraison).
- La patronne doit attendre que le livreur lui reverse sa part, ce qui crée des frictions et un manque de confiance.
- Les erreurs, oublis et malentendus sur les montants sont fréquents.
- Il n'existe pas de traçabilité claire des transactions pour aucune des deux parties.

### 1.2 Objectif du projet

**LIVR'AUTO** est une application mobile permettant la **répartition automatique et instantanée** du paiement à la livraison. Dès que le client paie, chaque partie (patronne, livreur, plateforme) reçoit automatiquement sa part sur son compte Mobile Money, sans intermédiaire humain.

**Exemple concret (montants client) :**

| Élément | Montant |
|---------|---------|
| Colis | 7 000 F CFA |
| Livraison | 1 500 F CFA |
| Commission plateforme | 100 F CFA |
| **Montant payé par le client** | **8 500 F CFA** |

> **Note :** l'exemple introductif du cahier des charges indiquait 6 900 F CFA (patronne) et 1 400 F CFA (livreur), soit un total distribué de 8 400 F CFA. La **source de vérité** pour le développement est la règle 50/50 du §5.1 : **6 950 + 1 450 + 100 = 8 500 F CFA**. Voir la section [Règles métier — répartition](#règles-métier--répartition-des-fonds).

---

## 2. Périmètre de la Version 1

### 2.1 Inclus dans la V1

- Gestion des commandes par la patronne (création, suivi)
- Attribution des livraisons à un livreur
- Génération d'un lien de paiement sécurisé envoyé au client par SMS ou WhatsApp
- Paiement par le client via Wave, Orange Money, MTN Money ou Moov Money
- Répartition automatique et instantanée des fonds à la confirmation du paiement
- Notifications en temps réel (patronne et livreur)
- Tableau de bord : historique des courses et revenus pour chaque utilisateur

### 2.2 Exclu de la V1 (prévu V2+)

- Gestion de plusieurs livreurs simultanés pour la même patronne
- Système de notation livreur / patronne
- Suivi GPS en temps réel du livreur
- Interface web (la V1 est exclusivement mobile)
- Paiement par carte bancaire
- Remboursement ou annulation de commande automatisé

---

## 3. Utilisateurs et rôles

| Rôle | Accès | Responsabilités principales |
|------|-------|----------------------------|
| **Patronne** | Application mobile | Crée les commandes, définit le montant du colis et les frais de livraison, suit les paiements reçus, consulte l'historique. |
| **Livreur** | Application mobile | Reçoit les missions assignées, marque la livraison comme effectuée, reçoit sa part automatiquement, consulte ses gains. |
| **Client** | Lien web uniquement (SMS / WhatsApp) | Reçoit un lien de paiement sécurisé, choisit son opérateur Mobile Money, valide le montant pré-rempli (non modifiable), confirme le paiement. |
| **Admin plateforme** | Back-office web | Gère les comptes, suit les transactions globales, gère les commissions, résout les litiges. |

**Contrainte V1 :** une patronne travaille avec **un seul livreur** (pas de multi-livreurs simultanés).

---

## 4. Fonctionnalités détaillées

### 4.1 Module Patronne

**Gestion des commandes**

- Création d'une commande : nom du client, numéro de téléphone, montant du colis, adresse de livraison
- Définition des frais de livraison (montant libre ou selon des tranches prédéfinies)
- Visualisation automatique : montant total que le client devra payer
- Attribution de la commande à un livreur enregistré dans son réseau
- Génération du lien de paiement et envoi automatique au client (SMS ou WhatsApp)

**Tableau de bord**

- Liste de toutes les commandes (en cours, livrées, en attente de paiement, annulées)
- Revenus du jour, de la semaine, du mois
- Notification en temps réel à chaque paiement confirmé

### 4.2 Module Livreur

- Réception d'une notification dès qu'une mission lui est attribuée
- Fiche de mission : nom du client, adresse, montant total (informatif), frais de livraison qui lui reviennent
- Bouton de confirmation de livraison (déclenche l'envoi du lien de paiement au client si pas encore envoyé)
- Historique de ses courses et de ses gains
- Solde du mois en cours

### 4.3 Lien de paiement sécurisé (côté client)

> **Hors repo Flutter :** page web légère, hébergée côté backend / front paiement séparé.

- Page accessible depuis n'importe quel téléphone sans application
- Récapitulatif : nom de la boutique, détail du colis, montant total
- Montant **non modifiable** par le client
- Choix de l'opérateur : Wave, Orange Money, MTN Money, Moov Money
- Lien à usage unique — expiration après **30 minutes** ou après paiement réussi
- Confirmation visuelle immédiate après paiement (reçu à l'écran)

### 4.4 Répartition automatique des fonds

- Dès confirmation du paiement par l'API Mobile Money, déclenchement de **3 virements simultanés** :
  - Part patronne = montant du colis − 50 F CFA (moitié commission)
  - Part livreur = frais de livraison − 50 F CFA (moitié commission)
  - Commission plateforme = 100 F CFA fixe par course (paramétrable)
- Chaque virement est logé : horodatage, référence de transaction, numéro de destinataire
- En cas d'échec d'un virement : alerte immédiate à l'admin avec procédure de relance manuelle

---

## 5. Modèle économique

### 5.1 Commission plateforme

- Commission fixe : **100 F CFA par course**, répartie équitablement :
  - **50 F CFA** déduits de la part de la patronne
  - **50 F CFA** déduits de la part du livreur

**Pourquoi 100 F CFA fixe ?**

- Transparent et facile à expliquer
- Entre 1 % et 2 % d'une course moyenne — psychologiquement négligeable
- Avec 10 courses/jour par duo patronne-livreur : ~30 000 F CFA/mois pour la plateforme
- Avec 20 courses/jour : ~60 000 F CFA/mois — sans abonnement, sans friction

### 5.2 Pas d'abonnement en V1

Accès gratuit à l'application. Seule la commission par course s'applique — favorise l'adoption rapide.

---

## Règles métier — répartition des fonds

**À ne pas violer lors du développement.**

```
montantClient = montantColis + fraisLivraison
commissionPlateforme = 100   // paramétrable en admin
deductionPatronne = 50       // moitié commission
deductionLivreur = 50        // moitié commission

partPatronne = montantColis - deductionPatronne
partLivreur = fraisLivraison - deductionLivreur
```

**Vérification :** `partPatronne + partLivreur + commissionPlateforme = montantClient`

**Exemple validé (7 000 + 1 500) :**

| Bénéficiaire | Calcul | Montant |
|--------------|--------|---------|
| Patronne | 7 000 − 50 | **6 950 F CFA** |
| Livreur | 1 500 − 50 | **1 450 F CFA** |
| Plateforme | fixe | **100 F CFA** |
| **Total** | | **8 500 F CFA** |

**Écart documenté :** le cahier des charges mentionnait aussi 6 900 / 1 400 (total 8 400). Implémenter **6 950 / 1 450 / 100** sauf validation métier contraire.

**Autres règles V1 :**

- Lien paiement : usage unique ; expire à 30 min ou après succès
- Montant client : non modifiable sur la page web
- Opérateurs : Wave, Orange Money, MTN Money, Moov Money
- Échec virement : alerte admin + relance manuelle
- Un livreur par patronne en V1

---

## Parcours utilisateur (flux opérationnel)

```mermaid
sequenceDiagram
  participant Patronne
  participant App
  participant Livreur
  participant Client
  participant MM as MobileMoney

  Patronne->>App: Crée commande + assigne livreur
  App->>Livreur: Notification mission
  Livreur->>App: Confirme livraison si besoin
  App->>Client: SMS/WhatsApp lien paiement
  Client->>MM: Paie montant fixe
  MM->>App: Webhook confirmation
  App->>MM: 3 virements simultanés
  App->>Patronne: Notification paiement
  App->>Livreur: Notification paiement
```

---

## Structure `lib/` cible

> **État actuel du dépôt :** arborescence `lib/` scaffoldée + **design system** appliqué ([Design.md](../Design.md)) ; backend et Firebase à brancher.

```
livrauto/
├── lib/
│   ├── main.dart                     # Point d'entrée de l'app
│   ├── app.dart                      # MaterialApp + thème + routes
│   │
│   ├── core/                         # Éléments partagés partout
│   │   ├── constants/
│   │   │   ├── app_colors.dart           # #1A56A0, #0F6E56…
│   │   │   ├── app_strings.dart          # Textes en français
│   │   │   └── app_routes.dart           # Noms des routes
│   │   ├── theme/
│   │   │   └── app_theme.dart            # ThemeData Material 3
│   │   ├── utils/
│   │   │   ├── currency_formatter.dart   # 8500 → "8 500 F CFA"
│   │   │   └── validators.dart           # Validation des formulaires
│   │   └── widgets/                      # Composants réutilisables
│   │       ├── app_button.dart
│   │       ├── app_card.dart
│   │       ├── status_badge.dart
│   │       └── loading_overlay.dart
│   │
│   ├── features/
│   │   ├── auth/
│   │   │   ├── data/auth_repository.dart
│   │   │   ├── providers/auth_provider.dart
│   │   │   └── screens/login_screen.dart, register_screen.dart
│   │   │
│   │   ├── patronne/
│   │   │   ├── data/commande_repository.dart
│   │   │   ├── providers/commande_provider.dart
│   │   │   └── screens/
│   │   │       ├── dashboard_screen.dart         # Écran 1
│   │   │       ├── nouvelle_commande_screen.dart # Écran 2
│   │   │       └── detail_commande_screen.dart   # Écran 3
│   │   │
│   │   ├── livreur/
│   │   │   ├── data/mission_repository.dart
│   │   │   ├── providers/mission_provider.dart
│   │   │   └── screens/
│   │   │       ├── missions_screen.dart              # Écran 4
│   │   │       ├── paiement_options_screen.dart      # Écran 5
│   │   │       └── gains_screen.dart                 # Écran 6
│   │   │
│   │   └── paiement/
│   │       ├── data/paiement_repository.dart   # Appels ImpactPay
│   │       ├── providers/paiement_provider.dart
│   │       └── models/
│   │           ├── commande_model.dart
│   │           ├── paiement_model.dart
│   │           └── livreur_model.dart
│   │
│   └── services/
│       ├── api_service.dart              # Client HTTP (dio)
│       ├── notification_service.dart     # firebase_messaging
│       └── storage_service.dart          # Token JWT en local
│
├── assets/
│   ├── images/
│   └── fonts/
├── pubspec.yaml
└── .env                                  # Clés API — ne jamais commiter
```

### Couches

| Dossier | Rôle |
|---------|------|
| `core/` | Thème, couleurs, strings FR, widgets et utils partagés |
| `features/` | Une feature = data + providers + screens ; models partagés dans `paiement/` |
| `services/` | HTTP, notifications push, stockage local JWT |

---

## Écrans V1 (mapping)

| # | Fichier | Rôle |
|---|---------|------|
| — | `login_screen.dart`, `register_screen.dart` | Auth |
| 1 | `dashboard_screen.dart` | Patronne |
| 2 | `nouvelle_commande_screen.dart` | Patronne |
| 3 | `detail_commande_screen.dart` | Patronne |
| 4 | `missions_screen.dart` | Livreur |
| 5 | `paiement_options_screen.dart` | Livreur |
| 6 | `gains_screen.dart` | Livreur |

Page web client : **composant séparé** (pas dans ce repo mobile).

---

## Conventions techniques

**Comment coder LIVR'AUTO dans ce dépôt :**

| Sujet | Choix |
|-------|--------|
| State management | **Provider** (`providers/` par feature) |
| HTTP | **dio** via `services/api_service.dart` |
| Paiements | `features/paiement/data/paiement_repository.dart` → API **ImpactPay** |
| Notifications | **Firebase Messaging** (`notification_service.dart`) |
| Auth locale | JWT via `storage_service.dart` |
| UI | **Material 3** ; textes dans `app_strings.dart` ; montants via `currency_formatter.dart` |
| Couleurs & UI | Voir **[Design.md](../Design.md)** et `app_colors.dart` |
| Langue UI | Français (Côte d'Ivoire) |
| Secrets | `.env` à la racine — **jamais** versionner |

**Hors scope V1 (ne pas implémenter sans accord) :** interface web mobile, GPS temps réel, carte bancaire, multi-livreurs, notation, remboursement automatisé.

---

## Référence rapide pour l'agent

1. Lire ce fichier avant toute feature ou refactor structurel.
2. Respecter les formules de répartition (section [Règles métier](#règles-métier--répartition-des-fonds)).
3. Suivre l'arborescence `lib/` cible ; ne pas mélanger logique patronne / livreur hors de `features/`.
4. Textes utilisateur : français uniquement via `app_strings.dart`.
5. Paiement client : page web + ImpactPay ; app Flutter = patronne + livreur + auth.
