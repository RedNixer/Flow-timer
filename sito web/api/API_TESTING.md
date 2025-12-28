# API Testing Guide

## Endpoints Creati

### 1. Stats Sync (Upload)
**URL**: `POST /api/stats/sync.php`  
**Headers**: `Authorization: Bearer <JWT_TOKEN>`  
**Body**:
```json
{
  "stats": [
    {
      "workout_title": "Velocità Base",
      "workout_type": "speed",
      "duration_seconds": 600,
      "rounds_completed": 10,
      "completed_at": "2025-12-21 20:00:00"
    }
  ]
}
```

### 2. Stats Get (Download)
**URL**: `GET /api/stats/get.php?limit=50&offset=0`  
**Headers**: `Authorization: Bearer <JWT_TOKEN>`  
**Response**:
```json
{
  "stats": [...],
  "total": 100,
  "limit": 50,
  "offset": 0
}
```

### 3. Premium Verify
**URL**: `POST /api/premium/verify.php`  
**Headers**: `Authorization: Bearer <JWT_TOKEN>`  
**Body**:
```json
{
  "purchase_token": "google_play_token_here",
  "product_id": "pointfight_sub_1m"
}
```

**Product IDs**:
- `pointfight_sub_1m` (Mensile)
- `pointfight_sub_3m` (Trimestrale)
- `pointfight_sub_12m` (Annuale)

## Note Importanti

> **ATTENZIONE**: `verify.php` attualmente NON verifica il token con Google Play API.  
> In produzione, devi implementare la verifica reale usando l'API Google Play Developer.  
> Vedi: https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.subscriptions
