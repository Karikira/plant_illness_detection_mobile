# Plant Disease Detector - API Documentation

## Base URL
```
http://localhost:8000
```
(Update `localhost:8000` with your server's IP/domain when deploying)

---

## Authentication Endpoints

### 1. Register User
**POST** `/register`

**Request:**
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "securePassword123"
}
```

**Response (200 OK):**
```json
{
  "message": "Registration successful"
}
```

**Error (400):**
```json
{
  "detail": "User already exists or invalid input"
}
```

---

### 2. Login User
**POST** `/login`

**Request:**
```json
{
  "email": "john@example.com",
  "password": "securePassword123"
}
```

**Response (200 OK):**
```json
{
  "message": "Login successful"
}
```

**Error (401):**
```json
{
  "detail": "Invalid credentials"
}
```

---

## Disease Detection Endpoints

### 3. Predict Plant Disease
**POST** `/predict`

**Request:**
- Content-Type: `multipart/form-data`
- Parameter: `file` (image file - JPEG, PNG, etc.)

**Example cURL:**
```bash
curl -X POST "http://localhost:8000/predict" \
  -H "accept: application/json" \
  -F "file=@plant_leaf.jpg"
```

**Response (200 OK):**
```json
{
  "result": {
    "disease_name": "Early Blight",
    "confidence": 92.5
  }
}
```

---

### 4. Get Prediction History
**GET** `/history`

**Response (200 OK):**
```json
[
  {
    "id": 1,
    "user_id": "user@example.com",
    "disease_name": "Early Blight",
    "confidence": 92.5,
    "date": "2026-02-28T10:30:00",
    "image_url": "s3://bucket/image1.jpg"
  },
  {
    "id": 2,
    "user_id": "user@example.com",
    "disease_name": "Healthy",
    "confidence": 88.0,
    "date": "2026-02-28T09:15:00",
    "image_url": "s3://bucket/image2.jpg"
  }
]
```

---

## Flutter App Integration Guide

### Setup

1. **Install dependencies:**
```bash
pip install -r requirements.txt
```

2. **Configure environment variables** (create `.env` file):
```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_KEY=your-anon-key
OPENAI_API_KEY=sk-your-openai-key
```

3. **Start the server:**
```bash
python -m uvicorn app:app --reload
```

### Flutter Integration Example

#### Register
```dart
Future<void> registerUser(String name, String email, String password) async {
  final response = await http.post(
    Uri.parse('http://localhost:8000/register'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'name': name,
      'email': email,
      'password': password,
    }),
  );
  
  if (response.statusCode == 200) {
    print('Registration successful');
  } else {
    print('Registration failed');
  }
}
```

#### Login
```dart
Future<void> loginUser(String email, String password) async {
  final response = await http.post(
    Uri.parse('http://localhost:8000/login'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'email': email,
      'password': password,
    }),
  );
  
  if (response.statusCode == 200) {
    print('Login successful');
  } else {
    print('Login failed');
  }
}
```

#### Predict Disease
```dart
Future<Map<String, dynamic>> predictDisease(File imageFile) async {
  var request = http.MultipartRequest(
    'POST',
    Uri.parse('http://localhost:8000/predict'),
  );
  
  request.files.add(
    await http.MultipartFile.fromPath('file', imageFile.path),
  );
  
  var response = await request.send();
  final responseData = await response.stream.bytesToString();
  
  if (response.statusCode == 200) {
    return jsonDecode(responseData)['result'];
  } else {
    throw Exception('Failed to predict disease');
  }
}
```

#### Get History
```dart
Future<List<dynamic>> getPredictionHistory(String userId) async {
  // Note: the backend expects the user ID as part of the path.
  final response = await http.get(
    Uri.parse('http://localhost:8000/history/\$userId'),
  );
  
  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception('Failed to fetch history');
  }
}
```

---

## CORS Configuration

The API accepts requests from all origins. Update this in `app.py` for production:

```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://yourdomain.com"],  # Restrict to your domain
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)
```

---

## Error Handling

All errors return a `detail` field:
```json
{
  "detail": "Error message here"
}
```

Common status codes:
- `200 OK` - Success
- `400 Bad Request` - Invalid input
- `401 Unauthorized` - Invalid credentials
- `404 Not Found` - Resource doesn't exist
- `500 Internal Server Error` - Server error

---

## Database Schema (Supabase)

### Users Table
```sql
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255),
  email VARCHAR(255) UNIQUE,
  password_hash VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Predictions Table
```sql
CREATE TABLE predictions (
  id SERIAL PRIMARY KEY,
  user_id INT REFERENCES users(id),
  disease_name VARCHAR(255),
  confidence FLOAT,
  image_url VARCHAR(500),
  date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

---

## Support

For issues or questions, refer to:
- Backend: Check logs in terminal
- Flutter: Ensure API base URL matches your server address
- Database: Verify Supabase credentials in `.env`
