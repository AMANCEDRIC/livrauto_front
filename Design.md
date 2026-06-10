---
name: LIVR'AUTO Visual Identity
colors:
  surface: '#f8f9fa'
  surface-dim: '#d9dadb'
  surface-bright: '#f8f9fa'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f3f4f5'
  surface-container: '#edeeef'
  surface-container-high: '#e7e8e9'
  surface-container-highest: '#e1e3e4'
  on-surface: '#191c1d'
  on-surface-variant: '#424751'
  inverse-surface: '#2e3132'
  inverse-on-surface: '#f0f1f2'
  outline: '#737782'
  outline-variant: '#c2c6d3'
  surface-tint: '#265ea8'
  primary: '#003e7e'
  on-primary: '#ffffff'
  primary-container: '#1a56a0'
  on-primary-container: '#b3cdff'
  inverse-primary: '#a9c7ff'
  secondary: '#086b53'
  on-secondary: '#ffffff'
  secondary-container: '#a0f3d4'
  on-secondary-container: '#167159'
  tertiary: '#523c00'
  on-tertiary: '#ffffff'
  tertiary-container: '#6f5200'
  on-tertiary-container: '#ffc32e'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#d6e3ff'
  primary-fixed-dim: '#a9c7ff'
  on-primary-fixed: '#001b3d'
  on-primary-fixed-variant: '#00468c'
  secondary-fixed: '#a0f3d4'
  secondary-fixed-dim: '#84d6b9'
  on-secondary-fixed: '#002117'
  on-secondary-fixed-variant: '#00513e'
  tertiary-fixed: '#ffdf9f'
  tertiary-fixed-dim: '#f9bd22'
  on-tertiary-fixed: '#261a00'
  on-tertiary-fixed-variant: '#5c4300'
  background: '#f8f9fa'
  on-background: '#191c1d'
  surface-variant: '#e1e3e4'
typography:
  display-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  body-lg:
    fontFamily: Public Sans
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 26px
  body-md:
    fontFamily: Public Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-md:
    fontFamily: Public Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
  currency-display:
    fontFamily: Public Sans
    fontSize: 22px
    fontWeight: '700'
    lineHeight: 28px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 4px
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
  container-margin: 16px
  gutter: 12px
---

# LIVR'AUTO — Design system

Source de vérité visuelle pour l'application mobile Flutter et la page web client.

Voir aussi : [skills/livrauto.md](skills/livrauto.md) (cahier des charges).

---

## Brand & style

**Reliable Modernism** — lisibilité maximale, clarté fonctionnelle pour le marché ouest-africain.

- **Corporate / Modern** : confiance institutionnelle (bleu profond)
- **Soft Minimalism** : cibles tactiles généreuses, interface épurée
- **Information First** : pas de décor superflu ; logistique et paiements time-sensitive
- **Cible** : Android-first, grille fluide ~390px de large

---

## Colors

| Rôle | Hex | Usage |
|------|-----|--------|
| Primary deep | `#003E7E` | Boutons primaires, focus inputs |
| Primary container | `#1A56A0` | AppBar, identité marque |
| Secondary (teal) | `#086B53` | CTA secondaires, gains livreur |
| Background | `#F8F9FA` | Fond écran (soft white) |
| Surface card | `#FFFFFF` | Cartes livraison |
| Outline input | `#E5E7EB` | Bordures champs |

### Status logic

| Statut | Fond | Texte |
|--------|------|-------|
| En cours | `#FBBF24` | ton foncé |
| Livré | `#10B981` | blanc |
| En attente | `#6B7280` | blanc |

---

## Typography

| Token | Police | Taille | Poids |
|-------|--------|--------|-------|
| display-lg | Plus Jakarta Sans | 32px | 700 |
| headline-md | Plus Jakarta Sans | 24px | 600 |
| headline-sm | Plus Jakarta Sans | 20px | 600 |
| body-lg / body-md | Public Sans | 18 / 16px | 400 |
| label-md | Public Sans | 14px | 600 |
| currency-display | Public Sans | 22px | 700 |

### Devise

- Format app : **`8 500 F`** (espace insécable milliers, suffixe `F`)
- Page paiement client web : `8 500 F CFA` si contexte légal requis

---

## Layout & spacing

- Marges écran : **16px** (`md`)
- Gutter listes cartes : **12px**
- Grille baseline : **4px**
- Touch targets : **min 48px**

---

## Elevation & shapes

| Niveau | Style |
|--------|--------|
| Surface 0 | `#F8F9FA` |
| Card 2dp | Blanc, ombre 4px blur, 5% noir |
| FAB / CTA 6dp | Ombre 8px blur, 12% noir |

| Élément | Rayon |
|---------|-------|
| Cartes | 16px |
| Boutons | 12px |
| Inputs | 8px |
| Badges | pill (full) |

---

## Components

### Buttons

- **Primary** : fond `#1A56A0` / `#003E7E`, texte blanc, pleine largeur mobile
- **Secondary** : outline ou texte teal `#086B53`

### Delivery cards

- ID ou client en haut gauche, badge en haut droite
- Montant `currency-display` en bas droite
- Quartier en body

### Inputs

- Label **au-dessus** du champ (pas de floating label)
- Fond `#F8F9FA`, bordure 1px `#E5E7EB`
- Focus : bordure primary `#1A56A0`

### Bottom navigation (V1.1)

Accueil · Livraisons · Paiements · Profil — non implémenté en V1 ; navigation AppBar + FAB.

---

## Screens (maquettes)

### Écran 1 — Patronne : Dashboard

- « Bonjour, Adjoua 👋 » + cloche
- KPI : Revenus du jour (32 500 F), Courses (8), En attente (2)
- Commandes récentes (3 cartes : Kouamé — Yopougon, etc.)
- FAB « + Nouvelle commande »

### Écran 2 — Patronne : Nouvelle commande

- Formulaire + totaux auto + dropdown livreur
- Bouton « Créer et envoyer le lien de paiement »

### Écran 3 — Patronne : Détail commande

- Breakdown paiement + timeline + « Renvoyer le lien »

### Écran 4 — Livreur : Missions

- Gains du jour (badge teal) + liste missions

### Écran 5 — Livreur : Options paiement (bottom sheet)

- Lien / USSD / Demande directe + note Wave

### Écran 6 — Livreur : Gains

- Onglets semaine / mois + bar chart + historique

### Écran 7 — Client : Page web paiement

**Hors repo Flutter** — page mobile web minimaliste, opérateurs Wave / Orange / MTN / Moov.

---

## Mapping Flutter

| Spec | Fichier |
|------|---------|
| Écran 1 | `lib/features/patronne/screens/dashboard_screen.dart` |
| Écran 2 | `lib/features/patronne/screens/nouvelle_commande_screen.dart` |
| Écran 3 | `lib/features/patronne/screens/detail_commande_screen.dart` |
| Écran 4 | `lib/features/livreur/screens/missions_screen.dart` |
| Écran 5 | `lib/features/livreur/widgets/paiement_options_sheet.dart` |
| Écran 6 | `lib/features/livreur/screens/gains_screen.dart` |
| Tokens | `lib/core/constants/app_colors.dart`, `app_spacing.dart`, `app_radius.dart` |
| Theme | `lib/core/theme/app_theme.dart`, `app_typography.dart` |

---

## Implémentation Flutter

Tokens : `AppColors`, `AppSpacing`, `AppRadius`, `AppTypography` (google_fonts).

Widgets : `AppButton`, `AppCard`, `StatusBadge`, `SummaryStatCard`, `DeliveryCard`, `PaymentBreakdownCard`, `OrderTimeline`.
