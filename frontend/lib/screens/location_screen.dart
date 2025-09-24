import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart'; // Temporarily disabled for testing

enum LocationPermissionState {
  unknown,
  checking,
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

enum LocationState { unknown, loading, success, error, timeout }

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  // UI Schema and Loading
  Map<String, dynamic>? _uiSchema;
  bool _isSchemaLoading = true;

  // Permission Management
  LocationPermissionState _permissionState = LocationPermissionState.unknown;
  bool _isRequestingPermission = false;

  // Location Management
  LocationState _locationState = LocationState.unknown;
  Position? _currentPosition;
  String? _currentAddress;
  bool _isGettingLocation = false;

  // User Interaction
  bool _isConsentGiven = false;
  bool _isStoringLocation = false;

  // Map Controller (Mock for testing)
  // GoogleMapController? _mapController; // Temporarily disabled for testing

  final String _baseUrl = 'http://10.0.2.2:8000/api';

  // Get user data from previous screen
  final String? _token = Get.parameters['token'];
  final String? _roleName = Get.parameters['role_name'];
  final int? _roleId = int.tryParse(Get.parameters['role_id'] ?? '1');

  @override
  void initState() {
    super.initState();
    _initializeScreen();
  }

  Future<void> _initializeScreen() async {
    await _loadUISchema();
    await _checkLocationPermission();
  }

  Future<void> _loadUISchema() async {
    try {
      debugPrint('🗺️ LOCATION: Loading UI schema from backend...');

      final response = await http
          .get(
            Uri.parse('$_baseUrl/ui/location'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ LOCATION: Successfully loaded schema from backend');
        debugPrint('📋 LOCATION: Schema data: $data');

        setState(() {
          _uiSchema = data;
          _isSchemaLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint('⚠️ LOCATION: Backend unavailable, using fallback: $e');
    }

    // Fallback to local schema
    debugPrint('📱 LOCATION: Using fallback schema');
    setState(() {
      _uiSchema = _getFallbackSchema();
      _isSchemaLoading = false;
    });
  }

  Map<String, dynamic> _getFallbackSchema() {
    return {
      'type': 'screen',
      'title': 'Location Permission',
      'subtitle': 'We need your location to provide better service',
      'welcome_text': 'Hello, nice to\nmeet you!',
      'description':
          'We need your location to provide better service and connect you with nearby opportunities.',
      'consent_text': 'I agree to share my location for service delivery',
      'privacy_text':
          'Your location data is used only for service delivery and will be kept secure.',
      'button_text': 'Use Current Location',
    };
  }

  Future<void> _checkLocationPermission() async {
    setState(() {
      _permissionState = LocationPermissionState.checking;
    });

    try {
      final permission = await Permission.location.status;
      debugPrint('📍 LOCATION: Permission status: $permission');

      setState(() {
        _permissionState = _mapPermissionStatus(permission);
      });

      if (_permissionState == LocationPermissionState.granted) {
        await _getCurrentLocation();
      }
    } catch (e) {
      debugPrint('❌ LOCATION: Error checking permission: $e');
      setState(() {
        _permissionState = LocationPermissionState.unknown;
      });
    }
  }

  LocationPermissionState _mapPermissionStatus(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return LocationPermissionState.granted;
      case PermissionStatus.denied:
        return LocationPermissionState.denied;
      case PermissionStatus.permanentlyDenied:
        return LocationPermissionState.permanentlyDenied;
      case PermissionStatus.restricted:
        return LocationPermissionState.restricted;
      default:
        return LocationPermissionState.unknown;
    }
  }

  Future<void> _requestLocationPermission() async {
    if (_isRequestingPermission) return;

    setState(() {
      _isRequestingPermission = true;
      _permissionState = LocationPermissionState.checking;
    });

    try {
      final permission = await Permission.location.request();
      debugPrint('📍 LOCATION: Permission request result: $permission');

      setState(() {
        _permissionState = _mapPermissionStatus(permission);
        _isRequestingPermission = false;
      });

      switch (_permissionState) {
        case LocationPermissionState.granted:
          await _getCurrentLocation();
          break;
        case LocationPermissionState.denied:
          _showPermissionDeniedDialog();
          break;
        case LocationPermissionState.permanentlyDenied:
          _showPermissionPermanentlyDeniedDialog();
          break;
        case LocationPermissionState.restricted:
          _showPermissionRestrictedDialog();
          break;
        default:
          _showPermissionErrorDialog();
      }
    } catch (e) {
      debugPrint('❌ LOCATION: Error requesting permission: $e');
      setState(() {
        _permissionState = LocationPermissionState.unknown;
        _isRequestingPermission = false;
      });
      _showPermissionErrorDialog();
    }
  }

  Future<void> _getCurrentLocation() async {
    if (_isGettingLocation) return;

    setState(() {
      _isGettingLocation = true;
      _locationState = LocationState.loading;
    });

    try {
      debugPrint('📍 LOCATION: Getting current location...');

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      setState(() {
        _currentPosition = position;
        _locationState = LocationState.success;
        _isGettingLocation = false;
      });

      debugPrint(
        '✅ LOCATION: Got position: ${position.latitude}, ${position.longitude}',
      );

      // Move map camera to current location (disabled for testing)
      // if (_mapController != null) {
      //   _mapController!.animateCamera(
      //     CameraUpdate.newLatLng(LatLng(position.latitude, position.longitude)),
      //   );
      // }

      // Get address (simplified for demo)
      setState(() {
        _currentAddress =
            'Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}';
      });
    } catch (e) {
      debugPrint('❌ LOCATION: Error getting location: $e');
      setState(() {
        _locationState = e.toString().contains('timeout')
            ? LocationState.timeout
            : LocationState.error;
        _isGettingLocation = false;
      });
      _showLocationErrorDialog();
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.location_off, color: Colors.orange),
            SizedBox(width: 8),
            Expanded(child: Text('Location Permission Denied')),
          ],
        ),
        content: const Text(
          'Location access is required to provide better service. You can grant permission by tapping "Try Again" or manually enable it in Settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _requestLocationPermission();
            },
            child: const Text('Try Again'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }

  void _showPermissionPermanentlyDeniedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.block, color: Colors.red),
            SizedBox(width: 8),
            Expanded(child: Text('Permission Permanently Denied')),
          ],
        ),
        content: const Text(
          'Location permission has been permanently denied. Please enable it manually in Settings to continue.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF218221),
              foregroundColor: Colors.white,
            ),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showPermissionRestrictedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.security, color: Colors.red),
            SizedBox(width: 8),
            Expanded(child: Text('Location Restricted')),
          ],
        ),
        content: const Text(
          'Location access is restricted on this device. This may be due to parental controls or device management policies.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPermissionErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error, color: Colors.red),
            SizedBox(width: 8),
            Expanded(child: Text('Permission Error')),
          ],
        ),
        content: const Text(
          'An error occurred while requesting location permission. Please try again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _requestLocationPermission();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showLocationErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Error'),
        content: const Text(
          'Unable to get your current location. Please check your GPS settings and try again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _getCurrentLocation();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Future<void> _storeLocation() async {
    if (_currentPosition == null || !_isConsentGiven) {
      return;
    }

    setState(() {
      _isStoringLocation = true;
    });

    try {
      debugPrint('💾 LOCATION: Storing location to backend...');

      final response = await http.post(
        Uri.parse('$_baseUrl/data/user/location'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${_token ?? 'mock_token'}',
        },
        body: json.encode({
          'latitude': _currentPosition!.latitude,
          'longitude': _currentPosition!.longitude,
          'accuracy': _currentPosition!.accuracy,
          'address': _currentAddress,
          'location_type': 'current',
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('✅ LOCATION: Location stored successfully');

        // Navigate to role-specific dashboard
        _navigateToRoleDashboard();
      } else {
        throw Exception('Failed to store location: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ LOCATION: Error storing location: $e');
      _showLocationStoreErrorDialog();
    } finally {
      setState(() {
        _isStoringLocation = false;
      });
    }
  }

  void _navigateToRoleDashboard() {
    switch (_roleId) {
      case 1:
        Get.offNamed('/field_executive/dashboard');
        break;
      case 2:
        Get.offNamed('/delivery_person/dashboard');
        break;
      case 3:
        Get.offNamed('/sales_person/dashboard');
        break;
      default:
        Get.offNamed('/');
    }
  }

  void _showLocationStoreErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Storage Error'),
        content: const Text('Unable to save your location. Please try again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _storeLocation();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  // Helper method to check if button should be enabled
  bool get _isButtonEnabled {
    return _permissionState == LocationPermissionState.granted &&
        _locationState == LocationState.success &&
        _currentPosition != null &&
        _isConsentGiven &&
        !_isStoringLocation;
  }

  @override
  Widget build(BuildContext context) {
    if (_isSchemaLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF218221)),
        ),
      );
    }

    final schema = _uiSchema ?? {};
    final welcomeText = schema['welcome_text'] ?? 'Hello, nice to\nmeet you!';
    final description =
        schema['description'] ??
        'We need your location to provide better service.';
    final consentText =
        schema['consent_text'] ??
        'I agree to share my location for service delivery';
    final buttonText = schema['button_text'] ?? 'Use Current Location';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(schema['title'] ?? 'Location Access'),
        backgroundColor: const Color(0xFF218221),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome text
                  Text(
                    welcomeText,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF666666),
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Map container
                  Container(
                    height: 300,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _buildMapWidget(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Location info
                  _buildLocationInfo(),
                ],
              ),

              // Bottom section
              Column(
                children: [
                  // Consent checkbox
                  _buildConsentCheckbox(consentText),
                  const SizedBox(height: 16),

                  // Use current location button
                  _buildLocationButton(buttonText),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMapWidget() {
    // Handle different permission states
    if (_permissionState != LocationPermissionState.granted) {
      return Container(
        color: Colors.grey.shade200,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildPermissionStateIcon(),
            const SizedBox(height: 16),
            Text(
              _getPermissionStateTitle(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _getPermissionStateMessage(),
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _buildPermissionActionButton(),
          ],
        ),
      );
    }

    if (_currentPosition == null) {
      return Container(
        color: Colors.grey.shade100,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Color(0xFF218221)),
            const SizedBox(height: 16),
            Text(
              'Getting your location...',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
            ),
          ],
        ),
      );
    }

    // Mock Google Maps widget for testing (bypasses API key requirement)
    return _buildMockMapWidget();
  }

  Widget _buildMockMapWidget() {
    return Container(
      color: Colors.green.shade50,
      child: Stack(
        children: [
          // Background pattern to simulate map
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.green.shade100,
                  Colors.green.shade200,
                  Colors.green.shade100,
                ],
              ),
            ),
          ),

          // Grid pattern to simulate map tiles
          CustomPaint(size: Size.infinite, painter: MapGridPainter()),

          // Location marker
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Text(
                    'Your Location',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Mock map controls
          Positioned(
            top: 16,
            right: 16,
            child: Column(
              children: [
                _buildMapButton(Icons.add, 'Zoom In'),
                const SizedBox(height: 8),
                _buildMapButton(Icons.remove, 'Zoom Out'),
              ],
            ),
          ),

          // Testing indicator
          Positioned(
            bottom: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'TESTING MODE - Mock Map',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapButton(IconData icon, String tooltip) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            // Mock button action
            debugPrint('🗺️ MOCK_MAP: $tooltip tapped');
          },
          child: Icon(icon, size: 20, color: Colors.grey.shade700),
        ),
      ),
    );
  }

  Widget _buildLocationInfo() {
    if (_currentPosition == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.location_searching, color: Colors.grey.shade600),
            const SizedBox(width: 12),
            const Text(
              'Searching for location...',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on, color: Colors.green.shade600, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Current Location',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _currentAddress ?? 'Location detected',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 4),
          Text(
            'Accuracy: ${_currentPosition!.accuracy.toStringAsFixed(0)}m',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildConsentCheckbox(String consentText) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Checkbox(
                value: _isConsentGiven,
                onChanged: (value) {
                  setState(() {
                    _isConsentGiven = value ?? false;
                  });
                },
                activeColor: const Color(0xFF218221),
              ),
              Expanded(
                child: Text(
                  consentText,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _uiSchema?['privacy_text'] ??
                'Your location data is used only for service delivery and will be kept secure.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // Helper methods for permission state UI
  Widget _buildPermissionStateIcon() {
    switch (_permissionState) {
      case LocationPermissionState.checking:
        return const SizedBox(
          width: 48,
          height: 48,
          child: CircularProgressIndicator(color: Color(0xFF218221)),
        );
      case LocationPermissionState.denied:
        return Icon(
          Icons.location_off,
          size: 48,
          color: Colors.orange.shade600,
        );
      case LocationPermissionState.permanentlyDenied:
        return Icon(Icons.block, size: 48, color: Colors.red.shade600);
      case LocationPermissionState.restricted:
        return Icon(Icons.security, size: 48, color: Colors.red.shade600);
      default:
        return Icon(Icons.location_off, size: 48, color: Colors.grey.shade600);
    }
  }

  String _getPermissionStateTitle() {
    switch (_permissionState) {
      case LocationPermissionState.checking:
        return 'Checking Permission...';
      case LocationPermissionState.denied:
        return 'Location Permission Denied';
      case LocationPermissionState.permanentlyDenied:
        return 'Permission Permanently Denied';
      case LocationPermissionState.restricted:
        return 'Location Access Restricted';
      default:
        return 'Location Permission Required';
    }
  }

  String _getPermissionStateMessage() {
    switch (_permissionState) {
      case LocationPermissionState.checking:
        return 'Please wait while we check location permission...';
      case LocationPermissionState.denied:
        return 'Grant location permission to continue';
      case LocationPermissionState.permanentlyDenied:
        return 'Please enable location permission in Settings';
      case LocationPermissionState.restricted:
        return 'Location access is restricted on this device';
      default:
        return 'We need location access to provide better service';
    }
  }

  Widget _buildPermissionActionButton() {
    if (_permissionState == LocationPermissionState.checking ||
        _isRequestingPermission) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(color: Color(0xFF218221)),
      );
    }

    switch (_permissionState) {
      case LocationPermissionState.denied:
        return ElevatedButton(
          onPressed: _requestLocationPermission,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF218221),
            foregroundColor: Colors.white,
          ),
          child: const Text('Grant Permission'),
        );
      case LocationPermissionState.permanentlyDenied:
        return ElevatedButton(
          onPressed: () => openAppSettings(),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
          ),
          child: const Text('Open Settings'),
        );
      case LocationPermissionState.restricted:
        return const SizedBox.shrink();
      default:
        return ElevatedButton(
          onPressed: _requestLocationPermission,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF218221),
            foregroundColor: Colors.white,
          ),
          child: const Text('Request Permission'),
        );
    }
  }

  Widget _buildLocationButton(String buttonText) {
    final isEnabled = _isButtonEnabled;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isEnabled ? _storeLocation : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF218221),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 2,
        ),
        child: _isStoringLocation
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Saving Location...',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              )
            : Text(
                buttonText,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}

// Custom painter for mock map grid pattern
class MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green.withOpacity(0.1)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const gridSize = 40.0;

    // Draw vertical lines
    for (double x = 0; x <= size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Draw horizontal lines
    for (double y = 0; y <= size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
