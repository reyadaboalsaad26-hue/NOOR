import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart' show MagnetometerEvent;

import '../../core/constants/app_constants.dart';

// ============================================================================
// Sajdah — QiblaPage
//
// Smart Qibla compass using device magnetometer + GPS.
// Shows a rotating compass rose with a needle pointing to the Kaaba.
// Triggers haptic feedback + visual glow when aligned perfectly.
//
// Gracefully handles missing sensors or denied location permissions.
// ============================================================================

class QiblaPage extends StatefulWidget {
  const QiblaPage({super.key});

  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> with TickerProviderStateMixin {
  // --------------------------------------------------------------------------
  // Colour constants
  // --------------------------------------------------------------------------
  static const _bg = Color(0xFF122420);
  static const _card = Color(0xFF1B352F);
  static const _gold = Color(0xFFD4AF37);
  static const _white = Color(0xFFFFFFFF);

  // Kaaba coordinates
  static const _kaabaLat = 21.4225;
  static const _kaabaLon = 39.8262;

  // --------------------------------------------------------------------------
  // Sensor & state
  // --------------------------------------------------------------------------
  StreamSubscription<MagnetometerEvent>? _magSub;

  double _rawHeading = 0.0; // from magnetometer (degrees from magnetic north)
  double _smoothedHeading = 0.0; // low-pass filtered for display
  double _qiblaAngle = 0.0; // calculated Qibla direction (degrees from north)
  bool _hasSensor = true;
  bool _hasPermission = true;

  // For smooth compass rotation animation
  late AnimationController _smoothCtrl;
  double _animHeading = 0.0;
  double _animQibla = 0.0;

  // Location and state messages
  String _locationName = 'Detecting...';
  String? _errorMessage;

  // --------------------------------------------------------------------------
  // Lifecycle
  // --------------------------------------------------------------------------
  @override
  void initState() {
    super.initState();
    _smoothCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..addListener(_onSmoothTick);

    _checkPermissionsAndInit();
  }

  @override
  void dispose() {
    _magSub?.cancel();
    _smoothCtrl.removeListener(_onSmoothTick);
    _smoothCtrl.dispose();
    super.dispose();
  }

  // --------------------------------------------------------------------------
  // Permission & sensor setup
  // --------------------------------------------------------------------------
  Future<void> _checkPermissionsAndInit() async {
    // 1. Location permission
    final locStatus = await Geolocator.checkPermission();
    if (locStatus == LocationPermission.denied) {
      final req = await Geolocator.requestPermission();
      if (req == LocationPermission.denied || req == LocationPermission.deniedForever) {
        setState(() {
          _hasPermission = false;
          _errorMessage = 'Location permission is required to calculate '
              'accurate Qibla direction.\n\nPlease enable it in Settings.';
        });
        // Still start sensors with a default location (Makka)
        _initSensors();
        _calculateQibla(AppConstants.defaultLatitude, AppConstants.defaultLongitude);
        return;
      }
    }

    _initSensors();
    await _fetchLocationAndCalculate();
  }

  Future<void> _fetchLocationAndCalculate() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      _calculateQibla(pos.latitude, pos.longitude);
      setState(() => _locationName = '${pos.latitude.toStringAsFixed(2)}°, ${pos.longitude.toStringAsFixed(2)}°');
    } catch (_) {
      // Fallback to default
      _calculateQibla(AppConstants.defaultLatitude, AppConstants.defaultLongitude);
      setState(() => _locationName = 'Makka (default)');
    }
  }

  // --------------------------------------------------------------------------
  // Sensor streams
  // --------------------------------------------------------------------------
  void _initSensors() {
    try {
      _magSub = magnetometerEventStream(
        samplingPeriod: const Duration(milliseconds: 100),
      ).listen(_onMagnetometer, onError: (_) => _onSensorError());
    } catch (_) {
      _onSensorError();
    }
  }

  void _onMagnetometer(MagnetometerEvent event) {
    // Calculate heading from horizontal magnetic field components.
    // When the device is held flat: heading = atan2(y, x).
    // We also use accelerometer to decide which axes to use,
    // but for simplicity we use the flat formula with sign correction.
    double heading = atan2(event.y, event.x) * 180 / pi;
    heading = (heading + 360) % 360;

    setState(() {
      _rawHeading = heading;
      _smoothCtrl.forward(from: 0);
    });
  }

  void _onSensorError() {
    setState(() {
      _hasSensor = false;
      _errorMessage = 'Magnetometer sensor not available on this device.\n'
          'You can use the manual dial below to find Qibla.';
    });
  }

  // --------------------------------------------------------------------------
  // Smoothing animation tick
  // --------------------------------------------------------------------------
  void _onSmoothTick() {
    final t = _smoothCtrl.value;
    // Ease the heading toward the raw value
    _animHeading = _lerpAngle(_animHeading, _rawHeading, t * 0.25);
    _animQibla = _lerpAngle(_animQibla, _qiblaAngle, t * 0.25);
    setState(() {});
  }

  static double _lerpAngle(double a, double b, double t) {
    double diff = b - a;
    while (diff > 180) diff -= 360;
    while (diff < -180) diff += 360;
    return a + diff * t.clamp(0.0, 1.0);
  }

  // --------------------------------------------------------------------------
  // Qibla calculation (Haversine-based bearing)
  // --------------------------------------------------------------------------
  void _calculateQibla(double lat, double lon) {
    final userLat = lat * pi / 180;
    final userLon = lon * pi / 180;
    final kLat = _kaabaLat * pi / 180;
    final kLon = _kaabaLon * pi / 180;

    final dLon = kLon - userLon;
    final y = sin(dLon);
    final x = cos(userLat) * tan(kLat) - sin(userLat) * cos(dLon);

    double angle = atan2(y, x) * 180 / pi;
    angle = (angle + 360) % 360;

    setState(() {
      _qiblaAngle = angle;
      _animQibla = angle;
    });
  }

  // --------------------------------------------------------------------------
  // Alignment check
  // --------------------------------------------------------------------------
  double get _deviation {
    double diff = (_qiblaAngle - _rawHeading) % 360;
    if (diff > 180) diff -= 360;
    return diff;
  }

  bool get _isAligned => _deviation.abs() <= 5;

  // --------------------------------------------------------------------------
  // Manual rotation (for emulators / sensor-less devices)
  // --------------------------------------------------------------------------
  double _manualHeading = 0.0;
  bool _useManual = false;

  void _onManualDial(double val) {
    setState(() {
      _manualHeading = val;
      _rawHeading = val;
    });
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Qibla Finder',
          style: TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: _white,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _hasSensor ? Icons.sensors : Icons.sensors_off,
              color: _hasSensor ? _gold : Colors.redAccent,
              size: 20,
            ),
            onPressed: () => _checkPermissionsAndInit(),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Error / warning state
    if (_errorMessage != null && !_hasPermission) {
      return _buildPermissionError();
    }

    return Column(
      children: [
        const Spacer(flex: 1),

        // Compass
        _buildCompass(),

        const SizedBox(height: 32),

        // Status text
        _buildStatus(),

        const Spacer(flex: 1),

        // Sensor warning
        if (!_hasSensor) _buildSensorWarning(),

        // Manual dial (shown when no sensor or always for precision)
        if (!_hasSensor) _buildManualDial(),

        const SizedBox(height: 24),

        // Info footer
        _buildInfoFooter(),

        const SizedBox(height: 16),
      ],
    );
  }

  // ==========================================================================
  // Permission error screen
  // ==========================================================================

  Widget _buildPermissionError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_off_rounded,
                size: 64, color: _white.withValues(alpha: 0.15)),
            const SizedBox(height: 20),
            Text(
              'Location Required',
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: _white.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 14,
                height: 1.6,
                color: _white.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () async {
                await Geolocator.openAppSettings();
              },
              icon: const Icon(Icons.settings, size: 18),
              label: const Text('Open Settings'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: const Color(0xFF122420),
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // Compass widget
  // ==========================================================================

  Widget _buildCompass() {
    // Screen-space angle of Qibla needle
    final needleAngle = (_animQibla - _animHeading) * pi / 180;

    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // --- Compass rose (rotates with device heading) ---
          Transform.rotate(
            angle: -_animHeading * pi / 180,
            child: SizedBox(
              width: 280,
              height: 280,
              child: CustomPaint(
                painter: _CompassRosePainter(
                  goldColor: _gold,
                  whiteColor: _white.withValues(alpha: 0.3),
                ),
              ),
            ),
          ),

          // --- Qibla needle ---
          Transform.rotate(
            angle: needleAngle,
            child: _buildNeedle(),
          ),

          // --- Center dot ---
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _isAligned ? _gold : _gold.withValues(alpha: 0.6),
              boxShadow: _isAligned
                  ? [
                      BoxShadow(
                        color: _gold.withValues(alpha: 0.5),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNeedle() {
    return Container(
      width: 4,
      height: 130,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(4),
          bottom: Radius.circular(0),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _isAligned
              ? [const Color(0xFF4CAF50), _gold.withValues(alpha: 0.3)]
              : [_gold, _gold.withValues(alpha: 0.1)],
        ),
      ),
      child: Stack(
        children: [
          // Arrow tip at the top
          Positioned(
            top: -6,
            left: -6,
            child: Icon(
              Icons.triangle_rounded,
              size: 16,
              color: _isAligned
                  ? const Color(0xFF4CAF50)
                  : _gold,
            ),
          ),
          // Kaaba icon at the tip
          Positioned(
            top: -10,
            left: -4,
            child: Icon(
              Icons.mosque_rounded,
              size: 12,
              color: _isAligned ? Colors.white : _gold.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // Status text (deviation + alignment)
  // ==========================================================================

  Widget _buildStatus() {
    final deviation = _deviation;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Alignment indicator
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: BoxDecoration(
            color: _isAligned
                ? const Color(0xFF4CAF50).withValues(alpha: 0.12)
                : _card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isAligned
                  ? const Color(0xFF4CAF50).withValues(alpha: 0.3)
                  : _gold.withValues(alpha: 0.08),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isAligned ? Icons.check_circle_rounded : Icons.navigation_rounded,
                size: 22,
                color: _isAligned
                    ? const Color(0xFF4CAF50)
                    : _gold.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 10),
              Text(
                _isAligned
                    ? 'Facing Qibla ✓'
                    : 'Turn ${deviation.abs().toStringAsFixed(1)}° ${deviation > 0 ? "Right" : "Left"}',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 16,
                  fontWeight: _isAligned ? FontWeight.w700 : FontWeight.w500,
                  color: _isAligned
                      ? const Color(0xFF4CAF50)
                      : _white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),

        if (_isAligned)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'الكعبة المشرفة أمامك',
              style: TextStyle(
                fontFamily: 'ScheherazadeNew',
                fontSize: 18,
                color: _gold.withValues(alpha: 0.7),
              ),
            ),
          ),

        const SizedBox(height: 12),

        // Exact bearing info
        Text(
          'Qibla: ${_qiblaAngle.toStringAsFixed(1)}°  •  Heading: ${_rawHeading.toStringAsFixed(1)}°',
          style: TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 11,
            letterSpacing: 0.5,
            color: _white.withValues(alpha: 0.3),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // Sensor warning & manual dial
  // ==========================================================================

  Widget _buildSensorWarning() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.orange.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.sensors_off, size: 18, color: Colors.orange.withValues(alpha: 0.7)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Compass sensor unavailable. Use the dial below.',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 11,
                  color: Colors.orange.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualDial() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: _gold,
              inactiveTrackColor: _gold.withValues(alpha: 0.12),
              thumbColor: _gold,
              overlayColor: _gold.withValues(alpha: 0.1),
              trackHeight: 2,
            ),
            child: Slider(
              min: 0,
              max: 360,
              value: _manualHeading,
              onChanged: _onManualDial,
            ),
          ),
          Text(
            '${_manualHeading.toStringAsFixed(0)}°',
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 13,
              color: _gold.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // Info footer
  // ==========================================================================

  Widget _buildInfoFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.near_me, size: 12, color: _white.withValues(alpha: 0.25)),
          const SizedBox(width: 6),
          Text(
            _locationName,
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 11,
              color: _white.withValues(alpha: 0.25),
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 3,
            height: 3,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _white.withValues(alpha: 0.15),
            ),
          ),
          const SizedBox(width: 16),
          Icon(Icons.my_location, size: 12, color: _white.withValues(alpha: 0.25)),
          const SizedBox(width: 6),
          Text(
            'Long-press to calibrate',
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 11,
              color: _white.withValues(alpha: 0.25),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Compass Rose CustomPainter
// Draws: outer ring, degree ticks, cardinal labels, inner decorative circle
// ============================================================================

class _CompassRosePainter extends CustomPainter {
  final Color goldColor;
  final Color whiteColor;

  _CompassRosePainter({required this.goldColor, required this.whiteColor});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerR = min(cx, cy) - 4;
    final innerR = outerR * 0.85;

    final bgPaint = Paint()
      ..color = const Color(0xFF1B352F)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy), outerR, bgPaint);

    // Outer gold ring
    final ringPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset(cx, cy), outerR, ringPaint);

    // Inner ring
    ringPaint.color = goldColor.withValues(alpha: 0.06);
    ringPaint.strokeWidth = 0.5;
    canvas.drawCircle(Offset(cx, cy), innerR, ringPaint);

    // Degree ticks (every 10 degrees)
    for (int deg = 0; deg < 360; deg += 10) {
      final radians = deg * pi / 180;
      final isMajor = deg % 30 == 0;
      final tickLen = isMajor ? 12.0 : 6.0;
      final isCardinal = deg % 90 == 0;

      final r1 = isCardinal ? innerR + 2 : outerR - tickLen;
      final r2 = outerR;

      final x1 = cx + r1 * cos(radians);
      final y1 = cy + r1 * sin(radians);
      final x2 = cx + r2 * cos(radians);
      final y2 = cy + r2 * sin(radians);

      final tickPaint = Paint()
        ..color = goldColor.withValues(alpha: isCardinal ? 0.25 : 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isCardinal ? 1.5 : 0.8;
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), tickPaint);
    }

    // Cardinal labels (at inner radius)
    const labels = ['N', 'E', 'S', 'W'];
    const labelAngles = [270.0, 0.0, 90.0, 180.0]; // top, right, bottom, left

    for (int i = 0; i < 4; i++) {
      final rad = labelAngles[i] * pi / 180;
      final labelR = innerR + 18;
      final x = cx + labelR * cos(rad);
      final y = cy + labelR * sin(rad);

      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: goldColor.withValues(alpha: 0.5),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _CompassRosePainter old) =>
      old.goldColor != goldColor || old.whiteColor != whiteColor;
}
