# CrackTech Development Setup Guide

## Prerequisites

### System Requirements
- **Operating System**: Windows 10/11, macOS 10.14+, or Ubuntu 18.04+
- **RAM**: Minimum 8GB, Recommended 16GB
- **Storage**: 10GB free space for development tools
- **Network**: Stable internet connection for dependencies

### Required Software

#### 1. Flutter SDK
```bash
# Download Flutter SDK from https://flutter.dev/docs/get-started/install
# Add Flutter to PATH
export PATH="$PATH:`pwd`/flutter/bin"

# Verify installation
flutter doctor
```

#### 2. PHP 8.x
```bash
# Windows (using Chocolatey)
choco install php

# macOS (using Homebrew)
brew install php

# Ubuntu
sudo apt update
sudo apt install php8.1 php8.1-cli php8.1-json
```

#### 3. Android Studio / VS Code
- **Android Studio**: For Android emulator and development
- **VS Code**: Lightweight alternative with Flutter extensions

#### 4. Git
```bash
# Verify Git installation
git --version
```

## Project Setup

### 1. Clone Repository
```bash
git clone https://github.com/your-org/cracktech.git
cd cracktech
```

### 2. Backend Setup

#### Navigate to Backend Directory
```bash
cd backend
```

#### Install Dependencies (if using Composer)
```bash
# Currently using simple PHP server, no dependencies required
# For future Laravel setup:
# composer install
```

#### Start PHP Server
```bash
# Start the development server
php -S 0.0.0.0:8000 simple_server.php
```

**Important**: Use `0.0.0.0:8000` to allow connections from Android emulator.

#### Verify Backend
```bash
# Test the API endpoint
curl http://localhost:8000/api/ui/role_selection
```

Expected response: JSON schema for role selection screen.

### 3. Frontend Setup

#### Navigate to Frontend Directory
```bash
cd frontend
```

#### Install Flutter Dependencies
```bash
flutter pub get
```

#### Verify Flutter Setup
```bash
flutter doctor
```

Ensure all checkmarks are green, especially:
- ✓ Flutter (Channel stable)
- ✓ Android toolchain
- ✓ Connected device

#### Start Android Emulator
```bash
# List available emulators
flutter emulators

# Start an emulator
flutter emulators --launch <emulator_id>

# Or use Android Studio to start emulator
```

#### Run Flutter Application
```bash
flutter run
```

The app should launch on the emulator and display the role selection screen.

## Development Workflow

### 1. Backend Development

#### File Structure
```
backend/
├── simple_server.php          # Main server file
└── README.md                  # Backend documentation
```

#### Adding New Endpoints
1. Edit `simple_server.php`
2. Add new case in the switch statement
3. Create handler function
4. Test with curl or Postman

#### Example: Adding New Schema
```php
case '/ui/new_screen':
    handleNewScreenSchema();
    break;

function handleNewScreenSchema() {
    $schema = [
        'type' => 'screen',
        'title' => 'New Screen',
        // ... schema definition
    ];
    echo json_encode($schema, JSON_PRETTY_PRINT);
}
```

### 2. Frontend Development

#### File Structure
```
frontend/lib/
├── main.dart                  # App entry point
└── screens/
    ├── role_selection_screen.dart
    ├── login_screen.dart
    ├── otp_verification_screen.dart
    ├── signup_screen.dart
    └── location_screen.dart
```

#### Adding New Screens
1. Create new screen file in `lib/screens/`
2. Add route in `main.dart`
3. Implement Hybrid SDUI pattern
4. Test navigation flow

#### Hot Reload Development
```bash
# In Flutter terminal
r    # Hot reload (preserves state)
R    # Hot restart (resets state)
q    # Quit
```

### 3. Testing Workflow

#### Backend Testing
```bash
# Test role selection schema
curl http://localhost:8000/api/ui/role_selection

# Test login endpoint
curl -X POST http://localhost:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"country_code":"+91","phone_number":"9876543210","role_id":1}'

# Test signup endpoint
curl -X POST http://localhost:8000/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{"name":"Test User","country_code":"+91","phone_number":"9999999999","email":"test@example.com","role_id":1}'
```

#### Frontend Testing
1. **Manual Testing**: Use emulator to test user flows
2. **Hot Reload**: Test UI changes instantly
3. **Debug Console**: Monitor logs for errors
4. **Network Testing**: Disconnect/reconnect to test fallbacks

## Configuration

### 1. Backend Configuration

#### Server Settings
```php
// In simple_server.php
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Accept');
```

#### Mock Data
```php
// Test users for each role
$mockUsers = [
    1 => [ // Field Executive
        '+919876543210' => ['name' => 'John Doe', 'email' => 'john@example.com'],
    ],
    // ... other roles
];
```

### 2. Frontend Configuration

#### API Endpoints
```dart
// For Android emulator
const String baseUrl = 'http://10.0.2.2:8000/api';

// For iOS simulator
const String baseUrl = 'http://localhost:8000/api';

// For physical device
const String baseUrl = 'http://YOUR_IP:8000/api';
```

#### Navigation Routes
```dart
getPages: [
  GetPage(name: '/', page: () => const RoleSelectionScreen()),
  GetPage(name: '/field_login', page: () => const LoginScreen(roleName: 'Field Executive', roleId: 1)),
  // ... other routes
],
```

## Troubleshooting

### Common Issues

#### 1. Backend Not Accessible from Emulator
**Problem**: Flutter app can't connect to backend
**Solution**: 
- Use `0.0.0.0:8000` when starting PHP server
- Use `10.0.2.2:8000` in Flutter app for Android emulator
- Check firewall settings

#### 2. Flutter Dependencies Issues
**Problem**: `flutter pub get` fails
**Solution**:
```bash
flutter clean
flutter pub get
```

#### 3. Emulator Not Starting
**Problem**: Android emulator won't start
**Solution**:
- Check Android Studio AVD Manager
- Ensure virtualization is enabled in BIOS
- Try creating a new virtual device

#### 4. Hot Reload Not Working
**Problem**: Changes not reflecting in app
**Solution**:
- Use `R` for hot restart instead of `r`
- Check for compilation errors
- Restart Flutter app completely

### Debug Commands

#### Flutter Debugging
```bash
# Check Flutter installation
flutter doctor -v

# Analyze project for issues
flutter analyze

# Run tests
flutter test

# Build for debugging
flutter build apk --debug
```

#### Backend Debugging
```bash
# Check PHP version
php --version

# Test server manually
php -S localhost:8000 simple_server.php

# Check server logs
# Logs appear in terminal where server is running
```

## Performance Optimization

### 1. Backend Optimization
- Enable gzip compression for JSON responses
- Implement response caching
- Optimize database queries (when using real database)

### 2. Frontend Optimization
- Use `const` constructors for widgets
- Implement lazy loading for large lists
- Cache network responses
- Optimize image assets

## Production Deployment

### 1. Backend Deployment
- Replace simple PHP server with proper Laravel setup
- Configure production database
- Set up SSL certificates
- Implement proper authentication

### 2. Frontend Deployment
- Build release APK: `flutter build apk --release`
- Configure app signing
- Test on multiple devices
- Submit to app stores

## Development Best Practices

### 1. Code Organization
- Follow Flutter/Dart style guide
- Use meaningful variable names
- Comment complex business logic
- Separate UI from business logic

### 2. Version Control
- Commit frequently with descriptive messages
- Use feature branches for new development
- Keep main branch stable
- Tag releases appropriately

### 3. Testing Strategy
- Test on multiple screen sizes
- Verify offline functionality
- Test error scenarios
- Validate form inputs

## Support and Resources

### Documentation
- [Flutter Documentation](https://flutter.dev/docs)
- [PHP Documentation](https://www.php.net/docs.php)
- [GetX Documentation](https://github.com/jonataslaw/getx)

### Community
- Flutter Discord
- Stack Overflow
- GitHub Issues

### Internal Resources
- Project Wiki
- Team Slack Channel
- Code Review Guidelines
