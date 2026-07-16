# 📖 Documentation API — Livrauto Backend

## Table des matières
1. [Configuration de base](#configuration-de-base)
2. [Format de réponse standard](#format-de-réponse-standard)
3. [Codes d'erreur](#codes-derreur)
4. [Authentification](#authentification)
5. [Missions](#missions)
6. [Commandes](#commandes)
7. [Modèles de données (Schemas)](#modèles-de-données-schemas)
8. [Guide d'intégration Flutter](#guide-dintégration-flutter)

---

## Configuration de base

| Paramètre | Valeur |
|---|---|
| **URL de base** | `http://192.168.100.28:8081` |
| **Port** | `8081` |
| **Format** | `application/json` |
| **Authentification** | JWT Bearer Token |

> [!IMPORTANT]
> Toutes les requêtes vers `/api/*` (sauf `/api/auth/*`) nécessitent un header `Authorization: Bearer <token>`.

---

## Format de réponse standard

**Toutes** les réponses de l'API ont la même enveloppe JSON :

```json
{
  "status_code": 200,
  "status_message": "Message descriptif",
  "data": { ... }
}
```

| Champ | Type | Description |
|---|---|---|
| `status_code` | `int` | Code HTTP de la réponse |
| `status_message` | `string` | Message lisible décrivant le résultat |
| `data` | `object \| array \| null` | Les données retournées (peut être `null` en cas d'erreur) |

---

## Codes d'erreur

| Code HTTP | Signification |
|---|---|
| `200` | Succès |
| `201` | Ressource créée avec succès |
| `401` | Non authentifié — token manquant ou expiré |
| `403` | Accès refusé — rôle insuffisant |
| `404` | Ressource introuvable |
| `400` | Données de requête invalides |
| `500` | Erreur interne du serveur |

---

## Authentification

**Base path :** `/api/auth`
**Accès :** Public (aucun token requis)

---

### `POST /api/auth/register` — Créer un compte

Crée un nouveau compte utilisateur sur la plateforme.

**Payload de requête :**
```json
{
  "nom": "Dupont",
  "prenom": "Jean",
  "telephone": "0600000000",
  "motDePasse": "monMotDePasse123",
  "role": "MERCHANT"
}
```

| Champ | Type | Requis | Description |
|---|---|---|---|
| `nom` | `string` | ✅ Oui | Nom de famille |
| `prenom` | `string` | ✅ Oui | Prénom |
| `telephone` | `string` | ✅ Oui | Numéro de téléphone (identifiant unique) |
| `motDePasse` | `string` | ✅ Oui | Mot de passe |
| `role` | `string` | ✅ Oui | Rôle : `"MERCHANT"`, `"LIVREUR"`, ou `"ADMIN"` |

**Réponse (201) :**
```json
{
  "status_code": 201,
  "status_message": "Inscription réussie",
  "data": {
    "token": "eyJhbGciOiJSUzI1NiJ9...",
    "id": 1,
    "nom": "Dupont",
    "prenom": "Jean",
    "role": "MERCHANT"
  }
}
```

> [!TIP]
> Stockez le `token` et l'`id` retournés immédiatement après l'inscription. Le token est utilisé pour toutes les requêtes authentifiées.

---

### `POST /api/auth/login` — Se connecter

Authentifie un utilisateur existant et retourne un token JWT.

**Payload de requête :**
```json
{
  "telephone": "0600000000",
  "motDePasse": "monMotDePasse123"
}
```

| Champ | Type | Requis | Description |
|---|---|---|---|
| `telephone` | `string` | ✅ Oui | Identifiant du compte |
| `motDePasse` | `string` | ✅ Oui | Mot de passe |

**Réponse (200) :**
```json
{
  "status_code": 200,
  "status_message": "Connexion réussie",
  "data": {
    "token": "eyJhbGciOiJSUzI1NiJ9...",
    "id": 1,
    "nom": "Dupont",
    "prenom": "Jean",
    "role": "MERCHANT"
  }
}
```

---

## Missions

**Base path :** `/api/missions`
**Accès :** Authentifié (JWT requis)

---

### `POST /api/missions` — Créer une mission
**Rôle requis :** `MERCHANT`

**Payload de requête :**
```json
{
  "titre": "Tournée centre-ville",
  "description": "Livraisons du lundi matin",
  "livreurId": 5,
  "dateDepart": "2026-07-20T08:00:00"
}
```

| Champ | Type | Requis | Description |
|---|---|---|---|
| `titre` | `string` | ✅ Oui | Nom de la mission |
| `description` | `string` | ❌ Non | Description détaillée |
| `livreurId` | `number` | ❌ Non | ID du livreur à assigner. Si fourni, le statut passe à `ASSIGNEE` |
| `dateDepart` | `string` | ❌ Non | Date/heure de départ au format ISO 8601 : `"YYYY-MM-DDTHH:mm:ss"` |

**Réponse (201) :**
```json
{
  "status_code": 201,
  "status_message": "Mission créée avec succès",
  "data": {
    "id": 3,
    "reference": "MSN-A8DAC622",
    "titre": "Tournée centre-ville",
    "description": "Livraisons du lundi matin",
    "statut": "CREEE",
    "merchant": {
      "id": 1,
      "nom": "Dupont",
      "prenom": "Jean",
      "telephone": "0600000000",
      "email": null,
      "role": "MERCHANT",
      "statut": "EN_ATTENTE"
    },
    "livreur": null,
    "dateDepart": "2026-07-20T08:00:00",
    "dateArrivee": null,
    "createdAt": "2026-07-16T09:00:00",
    "updatedAt": "2026-07-16T09:00:00",
    "commandes": []
  }
}
```

---

### `GET /api/missions` — Lister mes missions
**Rôle requis :** `MERCHANT`

Retourne toutes les missions créées par le marchand connecté.

**Aucun payload requis.**

**Réponse (200) :**
```json
{
  "status_code": 200,
  "status_message": "Missions récupérées",
  "data": [
    {
      "id": 2,
      "reference": "MSN-98338F12",
      "titre": "Tournée nord",
      "description": "...",
      "statut": "CREEE",
      "merchant": { "id": 1, "nom": "Dupont", "prenom": "Jean", "role": "MERCHANT", ... },
      "livreur": null,
      "dateDepart": "2026-07-14T16:54:24",
      "dateArrivee": null,
      "createdAt": "2026-07-14T16:54:25",
      "updatedAt": "2026-07-14T16:54:25",
      "commandes": [
        {
          "id": 1,
          "reference": "CMD-XXXX",
          "missionId": 2,
          "statut": "CREEE",
          "client": { "id": 10, "nom": "Martin", "telephone": "0700000000" },
          "fraisLivraison": 1500.00,
          "montantTotal": 3600.00,
          "adresseLivraison": "12 rue des Lilas",
          "colis": [ ... ]
        }
      ]
    }
  ]
}
```

---

### `GET /api/missions/{id}` — Détail d'une mission
**Rôle requis :** `MERCHANT`, `LIVREUR`, `ADMIN`

**Paramètre d'URL :** `id` — L'identifiant numérique de la mission.

**Exemple :** `GET /api/missions/3`

**Réponse (200) :** Même structure que dans la liste, mais pour un seul objet dans `data`.

**Réponse (404) :**
```json
{
  "status_code": 404,
  "status_message": "Mission introuvable",
  "data": null
}
```

---

### `DELETE /api/missions/{id}` — Annuler une mission
**Rôle requis :** `MERCHANT`

Effectue un **soft delete** : le statut de la mission passe à `ANNULEE`, elle n'est pas supprimée de la base.

**Paramètre d'URL :** `id` — L'identifiant de la mission à annuler.

**Réponse (200) :**
```json
{
  "status_code": 200,
  "status_message": "Mission annulée avec succès",
  "data": null
}
```

---

### `GET /api/missions/mes-missions` — Missions du livreur connecté
**Rôle requis :** `LIVREUR`

Retourne les missions assignées au livreur actuellement connecté.

**Aucun payload requis.**

**Réponse (200) :** Liste de missions (même structure que `GET /api/missions`).

---

### `GET /api/missions/{id}/commandes` — Commandes d'une mission
**Rôle requis :** `MERCHANT`, `LIVREUR`, `ADMIN`

Retourne la liste des commandes appartenant à une mission spécifique.

**Paramètre d'URL :** `id` — L'identifiant de la mission.

**Réponse (200) :**
```json
{
  "status_code": 200,
  "status_message": "Commandes de la mission récupérées",
  "data": [
    {
      "id": 1,
      "reference": "CMD-XXXX1234",
      "missionId": 2,
      "merchant": { ... },
      "client": { "id": 10, "nom": "Martin", "telephone": "0700000000", "email": null, "adresse": null },
      "statut": "CREEE",
      "montantColis": 2000.00,
      "fraisLivraison": 1500.00,
      "commissionPlateforme": 100.00,
      "montantTotal": 3600.00,
      "adresseLivraison": "12 rue des Lilas",
      "notesLivraison": "Fragile",
      "createdAt": "2026-07-14T17:00:00",
      "updatedAt": "2026-07-14T17:00:00",
      "colis": [
        {
          "id": 1,
          "description": "Vêtements",
          "quantite": 2,
          "poids": 1.5,
          "valeurUnitaire": 1000.00,
          "notes": null
        }
      ]
    }
  ]
}
```

---

## Commandes

**Base path :** `/api/commandes`
**Accès :** Authentifié (JWT requis)

---

### `POST /api/commandes` — Créer une commande
**Rôle requis :** `MERCHANT`

Crée une commande liée à une mission existante. **Au moins un colis est obligatoire.**

**Payload de requête :**
```json
{
  "missionId": 2,
  "clientNom": "Martin Alice",
  "clientTelephone": "0700000000",
  "fraisLivraison": 1500.00,
  "adresseLivraison": "12 rue des Lilas, Abidjan",
  "notesLivraison": "Appeler avant de livrer",
  "colis": [
    {
      "description": "Vêtements",
      "quantite": 2,
      "poids": 1.5,
      "valeurUnitaire": 1000.00,
      "notes": "Fragile"
    }
  ]
}
```

**Champs de la commande :**

| Champ | Type | Requis | Description |
|---|---|---|---|
| `missionId` | `number` | ✅ Oui | ID de la mission parente |
| `clientNom` | `string` | ✅ Oui | Nom complet du client destinataire |
| `clientTelephone` | `string` | ✅ Oui | Téléphone du client (sert d'identifiant unique client) |
| `fraisLivraison` | `number` | ✅ Oui | Montant des frais de livraison (décimal) |
| `adresseLivraison` | `string` | ✅ Oui | Adresse de livraison complète |
| `notesLivraison` | `string` | ❌ Non | Instructions spéciales pour la livraison |
| `colis` | `array` | ✅ Oui | Liste de colis (minimum 1 élément) |

**Champs de chaque colis (`colis[]`) :**

| Champ | Type | Requis | Description |
|---|---|---|---|
| `description` | `string` | ✅ Oui | Description du colis |
| `quantite` | `number` | ✅ Oui | Nombre d'articles |
| `poids` | `number` | ❌ Non | Poids en kg (décimal) |
| `valeurUnitaire` | `number` | ❌ Non | Valeur marchande unitaire (décimal) |
| `notes` | `string` | ❌ Non | Notes spécifiques au colis |

> [!NOTE]
> Le `montantColis` est calculé automatiquement : `Σ (valeurUnitaire × quantite)` par colis.
> Le `montantTotal` = `montantColis + fraisLivraison + commissionPlateforme (100.00 fixe)`.

**Réponse (201) :**
```json
{
  "status_code": 201,
  "status_message": "Commande créée avec succès",
  "data": {
    "id": 1,
    "reference": "CMD-XXXX1234",
    "missionId": 2,
    "merchant": { "id": 1, "nom": "Dupont", "prenom": "Jean", "role": "MERCHANT", ... },
    "client": { "id": 10, "nom": "Martin Alice", "telephone": "0700000000", "email": null, "adresse": null },
    "statut": "CREEE",
    "montantColis": 2000.00,
    "fraisLivraison": 1500.00,
    "commissionPlateforme": 100.00,
    "montantTotal": 3600.00,
    "adresseLivraison": "12 rue des Lilas, Abidjan",
    "notesLivraison": "Appeler avant de livrer",
    "createdAt": "2026-07-16T09:00:00",
    "updatedAt": "2026-07-16T09:00:00",
    "colis": [
      {
        "id": 1,
        "description": "Vêtements",
        "quantite": 2,
        "poids": 1.5,
        "valeurUnitaire": 1000.00,
        "notes": "Fragile"
      }
    ]
  }
}
```

---

### `GET /api/commandes` — Lister mes commandes
**Rôle requis :** `MERCHANT`

Retourne toutes les commandes créées par le marchand connecté.

**Aucun payload requis.**

**Réponse (200) :** Liste de `CommandeDto` (même structure que la création, dans un tableau).

---

### `GET /api/commandes/{id}` — Détail d'une commande
**Rôle requis :** `MERCHANT`, `LIVREUR`, `ADMIN`

**Paramètre d'URL :** `id` — L'identifiant numérique de la commande.

**Réponse (200) :** Un seul objet `CommandeDto` dans `data`.

**Réponse (404) :**
```json
{
  "status_code": 404,
  "status_message": "Commande introuvable",
  "data": null
}
```

---

### `PUT /api/commandes/{id}` — Mettre à jour une commande
**Rôle requis :** `MERCHANT`

Met à jour l'adresse, les notes, les frais et/ou la liste des colis d'une commande.

**Paramètre d'URL :** `id` — L'identifiant de la commande à modifier.

**Payload de requête :**
```json
{
  "adresseLivraison": "45 avenue de la Paix",
  "notesLivraison": "Laisser en gardiennerie",
  "fraisLivraison": 2000.00,
  "colis": [
    {
      "id": 1,
      "description": "Vêtements (mis à jour)",
      "quantite": 3,
      "poids": 2.0,
      "valeurUnitaire": 1200.00,
      "notes": null
    },
    {
      "description": "Chaussures (nouveau colis)",
      "quantite": 1,
      "valeurUnitaire": 500.00
    }
  ]
}
```

**Champs de la requête de mise à jour :**

| Champ | Type | Requis | Description |
|---|---|---|---|
| `fraisLivraison` | `number` | ✅ Oui | Nouveaux frais de livraison |
| `adresseLivraison` | `string` | ❌ Non | Nouvelle adresse |
| `notesLivraison` | `string` | ❌ Non | Nouvelles notes |
| `colis` | `array` | ❌ Non | Nouvelle liste complète de colis (remplace l'ancienne) |

**Champs de chaque colis lors d'une mise à jour (`colis[]`) :**

| Champ | Type | Requis | Description |
|---|---|---|---|
| `id` | `number` | ❌ Non | ID d'un colis existant. Si `null` ou absent → **nouveau colis créé** |
| `description` | `string` | ✅ Oui | Description |
| `quantite` | `number` | ❌ Non | Quantité (défaut = 1, minimum = 1) |
| `poids` | `number` | ❌ Non | Poids en kg |
| `valeurUnitaire` | `number` | ❌ Non | Valeur unitaire |
| `notes` | `string` | ❌ Non | Notes |

> [!WARNING]
> Lors d'un `PUT`, la liste `colis` **remplace complètement** l'ancienne liste. Si vous omettez `colis`, les colis existants sont supprimés. Envoyez toujours la liste complète des colis souhaités.

**Réponse (200) :** L'objet `CommandeDto` mis à jour.

---

## Modèles de données (Schemas)

### `UserSummaryDto`
```json
{
  "id": 1,
  "nom": "Dupont",
  "prenom": "Jean",
  "telephone": "0600000000",
  "email": null,
  "role": "MERCHANT",
  "statut": "EN_ATTENTE"
}
```

| Champ | Type | Valeurs possibles |
|---|---|---|
| `role` | `string` | `MERCHANT`, `LIVREUR`, `ADMIN` |
| `statut` | `string` | `EN_ATTENTE`, `ACTIF`, `SUSPENDU` |

### `MissionDto`
```json
{
  "id": 2,
  "reference": "MSN-98338F12",
  "titre": "string",
  "description": "string | null",
  "statut": "CREEE",
  "merchant": { "UserSummaryDto" },
  "livreur": { "UserSummaryDto | null" },
  "dateDepart": "2026-07-14T16:54:24",
  "dateArrivee": "null",
  "createdAt": "2026-07-14T16:54:25",
  "updatedAt": "2026-07-14T16:54:25",
  "commandes": ["CommandeDto..."]
}
```

| Champ `statut` | Description |
|---|---|
| `CREEE` | Mission créée, sans livreur assigné |
| `ASSIGNEE` | Un livreur est assigné |
| `EN_COURS` | Mission en cours |
| `TERMINEE` | Mission terminée |
| `ANNULEE` | Mission annulée (soft delete) |

### `CommandeDto`
```json
{
  "id": 1,
  "reference": "CMD-XXXX1234",
  "missionId": 2,
  "merchant": { "UserSummaryDto" },
  "client": { "ClientDto" },
  "statut": "CREEE",
  "montantColis": 2000.00,
  "fraisLivraison": 1500.00,
  "commissionPlateforme": 100.00,
  "montantTotal": 3600.00,
  "adresseLivraison": "string",
  "notesLivraison": "string | null",
  "createdAt": "datetime",
  "updatedAt": "datetime",
  "colis": ["ColisDto..."]
}
```

| Champ `statut` | Description |
|---|---|
| `CREEE` | Commande créée |
| `EN_COURS` | En cours de livraison |
| `LIVREE` | Livrée avec succès |
| `ECHOUEE` | Livraison échouée |
| `ANNULEE` | Annulée |

### `ColisDto`
```json
{
  "id": 1,
  "description": "Vêtements",
  "quantite": 2,
  "poids": 1.5,
  "valeurUnitaire": 1000.00,
  "notes": "Fragile"
}
```

### `ClientDto`
```json
{
  "id": 10,
  "nom": "Martin Alice",
  "telephone": "0700000000",
  "email": null,
  "adresse": null
}
```

---

## Guide d'intégration Flutter

Le projet Flutter utilise `Dio` via `ApiService`. Voici des exemples d'utilisation directe.

### Authentification

```dart
// LOGIN
Future<void> login(String telephone, String motDePasse) async {
  final response = await apiService.post('/api/auth/login', data: {
    'telephone': telephone,
    'motDePasse': motDePasse,
  });

  final data = response.data['data'];
  final token = data['token'] as String;
  final role  = data['role']  as String;
  final id    = data['id']    as int;

  await storageService.saveToken(token);
  // Sauvegarder role et id si nécessaire
}
```

### Créer une mission

```dart
Future<Map<String, dynamic>> creerMission({
  required String titre,
  String? description,
  int? livreurId,
  DateTime? dateDepart,
}) async {
  final response = await apiService.post('/api/missions', data: {
    'titre': titre,
    if (description != null) 'description': description,
    if (livreurId != null)   'livreurId': livreurId,
    if (dateDepart != null)  'dateDepart': dateDepart.toIso8601String(),
  });
  return response.data['data'] as Map<String, dynamic>;
}
```

### Lister les missions

```dart
Future<List<dynamic>> getMissions() async {
  final response = await apiService.get('/api/missions');
  return response.data['data'] as List<dynamic>;
}
```

### Créer une commande

```dart
Future<Map<String, dynamic>> creerCommande({
  required int missionId,
  required String clientNom,
  required String clientTelephone,
  required double fraisLivraison,
  required String adresseLivraison,
  String? notesLivraison,
  required List<Map<String, dynamic>> colis,
}) async {
  final response = await apiService.post('/api/commandes', data: {
    'missionId': missionId,
    'clientNom': clientNom,
    'clientTelephone': clientTelephone,
    'fraisLivraison': fraisLivraison,
    'adresseLivraison': adresseLivraison,
    if (notesLivraison != null) 'notesLivraison': notesLivraison,
    'colis': colis,
  });
  return response.data['data'] as Map<String, dynamic>;
}

// Exemple d'appel :
await creerCommande(
  missionId: 2,
  clientNom: 'Martin Alice',
  clientTelephone: '0700000000',
  fraisLivraison: 1500.0,
  adresseLivraison: '12 rue des Lilas',
  colis: [
    {
      'description': 'Vêtements',
      'quantite': 2,
      'valeurUnitaire': 1000.0,
    }
  ],
);
```

### Gestion des erreurs recommandée

```dart
try {
  final response = await apiService.post('/api/auth/login', data: body);
  // Traiter le succès
} on DioException catch (e) {
  final statusCode = e.response?.statusCode;
  final message    = e.response?.data['status_message'] ?? 'Erreur réseau';

  if (statusCode == 401) {
    // Rediriger vers login
  } else if (statusCode == 403) {
    // Afficher "Accès non autorisé"
  } else if (statusCode == 404) {
    // Afficher "Ressource introuvable"
  } else {
    // Afficher message générique
  }
}
```

---

> [!NOTE]
> Les dates sont toujours au format **ISO 8601** : `"2026-07-20T08:00:00"` (sans timezone). En Dart, utilisez `dateTime.toIso8601String()` pour l'envoi et `DateTime.parse(str)` pour la réception.
