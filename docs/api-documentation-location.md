# Location API Documentation
## CrackTech Phase 2A Location Endpoints

**Base URL:** `http://localhost:8000/api`  
**Authentication:** Bearer token required for data endpoints  
**Content-Type:** `application/json`

---

## 📍 **Location UI Schema Endpoint**

### **GET /ui/location**
Returns the UI schema for the location permission screen.

**Request:**
```bash
GET /api/ui/location
Accept: application/json
```

**Response:**
```json
{
  "type": "screen",
  "title": "Location Permission",
  "subtitle": "We need your location to provide better service",
  "welcome_text": "Hello, nice to\nmeet you!",
  "description": "We need your location to provide better service and connect you with nearby opportunities.",
  "consent_text": "I agree to share my location for service delivery",
  "privacy_text": "Your location data is used only for service delivery and will be kept secure.",
  "button_text": "Use Current Location",
  "components": {
    "map": {},
    "info": {},
    "consent": {},
    "button": {}
  }
}
```

---

## 💾 **Location Data Storage Endpoint**

### **POST /data/user/location**
Stores user location data in the backend.

**Request:**
```bash
POST /api/data/user/location
Authorization: Bearer {token}
Content-Type: application/json

{
  "latitude": 37.7749,
  "longitude": -122.4194,
  "accuracy": 10.0,
  "address": "San Francisco, CA",
  "location_type": "current"
}
```

**Required Fields:**
- `latitude` (float): GPS latitude coordinate
- `longitude` (float): GPS longitude coordinate

**Optional Fields:**
- `accuracy` (float): GPS accuracy in meters
- `address` (string): Human-readable address
- `location_type` (string): Type of location (default: "current")

**Response:**
```json
{
  "success": true,
  "message": "Location stored successfully",
  "location": {
    "id": 1,
    "user_id": 1,
    "latitude": 37.7749,
    "longitude": -122.4194,
    "address": "San Francisco, CA",
    "accuracy": 10.0,
    "location_type": "current",
    "is_active": true,
    "created_at": "2024-12-22T13:45:30+00:00"
  },
  "next_action": "dashboard_redirect"
}
```

**Error Responses:**
```json
// Missing required fields
{
  "error": "Missing required field: latitude"
}

// Missing authentication
{
  "error": "Authentication token required"
}
```

---

## 📋 **Location History Endpoint**

### **GET /data/user/location**
Retrieves user's location history.

**Request:**
```bash
GET /api/data/user/location
Authorization: Bearer {token}
```

**Response:**
```json
{
  "success": true,
  "locations": [
    {
      "id": 1,
      "user_id": 1,
      "latitude": 37.7749,
      "longitude": -122.4194,
      "address": "San Francisco, CA",
      "accuracy": 10.0,
      "location_type": "current",
      "is_active": true,
      "created_at": "2024-12-22T13:45:30+00:00"
    }
  ]
}
```

---

## 📍 **Current Location Endpoint**

### **GET /data/user/location/current**
Retrieves user's most recent active location.

**Request:**
```bash
GET /api/data/user/location/current
Authorization: Bearer {token}
```

**Response:**
```json
{
  "success": true,
  "current_location": {
    "id": 1,
    "user_id": 1,
    "latitude": 37.7749,
    "longitude": -122.4194,
    "address": "San Francisco, CA",
    "accuracy": 10.0,
    "location_type": "current",
    "is_active": true,
    "created_at": "2024-12-22T13:45:30+00:00"
  }
}
```

**Response (No Location Found):**
```json
{
  "success": true,
  "current_location": null,
  "message": "No active location found"
}
```

---

## 🔐 **Authentication**

All data endpoints require authentication via Bearer token:

```bash
Authorization: Bearer {token}
```

**Mock Token:** For development, any non-empty token is accepted (e.g., `mock_token`)

---

## 🚨 **Error Handling**

### **Common Error Codes:**
- **400 Bad Request**: Missing required fields or invalid data
- **401 Unauthorized**: Missing or invalid authentication token
- **404 Not Found**: Endpoint not found
- **500 Internal Server Error**: Server-side error

### **Error Response Format:**
```json
{
  "error": "Error message description"
}
```

---

## 🧪 **Testing Examples**

### **Test Location Storage:**
```bash
curl -X POST http://localhost:8000/api/data/user/location \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer mock_token" \
  -d '{
    "latitude": 37.7749,
    "longitude": -122.4194,
    "accuracy": 10.0,
    "address": "San Francisco, CA",
    "location_type": "current"
  }'
```

### **Test Location History:**
```bash
curl -X GET http://localhost:8000/api/data/user/location \
  -H "Authorization: Bearer mock_token"
```

### **Test UI Schema:**
```bash
curl -X GET http://localhost:8000/api/ui/location \
  -H "Accept: application/json"
```

---

## 📝 **Notes**

1. **Mock Implementation**: Current endpoints use mock data storage that resets on server restart
2. **Laravel Migration**: Production implementation will use Laravel with MySQL persistence
3. **Google Maps**: Map functionality requires Google Maps API key for production use
4. **Location Accuracy**: GPS accuracy varies based on device and environment (typically 3-10 meters)
5. **Privacy**: Location data is only stored with explicit user consent

---

## 🔄 **Integration with Flutter**

The Flutter app integrates with these endpoints through the Hybrid SDUI pattern:

1. **Schema Loading**: `GET /ui/location` → UI structure
2. **Location Collection**: Device GPS → Flutter geolocator
3. **User Consent**: Flutter checkbox → User agreement
4. **Data Storage**: `POST /data/user/location` → Backend persistence
5. **Navigation**: Success response → Role-specific dashboard

**Flutter Implementation:** `frontend/lib/screens/location_screen.dart`
