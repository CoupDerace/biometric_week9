import 'package:biometric_auth/services/biometric_exception.dart';
import 'package:biometric_auth/services/biometric_service.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

enum _AuthMethod { face, fingerprint, password }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {

  _AuthMethod? _activeMethod;

  bool _isLoading = false;

  String? _errorMessage;

  BiometricErrorCode? _errorCode;

  List<_AuthMethod> _availableMethods = [];

  final BiometricService _service = BiometricService();

  late final AnimationController _pulseController;

  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _init();
  }

  Future<void> _init() async {
    try {
      final bool available = await _service.isBiometricAvailable();

      final List<BiometricType> types = await _service.getAvailableBiometrics();

      final methods = <_AuthMethod>[];

      final bool hasFace =
          types.contains(BiometricType.face) ||
          types.contains(BiometricType.weak);

      final bool hasFingerprint =
          types.contains(BiometricType.fingerprint) ||
          types.contains(BiometricType.strong);

      if (available && hasFace) {
        methods.add(_AuthMethod.face);
      }

      if (available && hasFingerprint) {
        methods.add(_AuthMethod.fingerprint);
      }

      methods.add(_AuthMethod.password);

      if (!mounted) return;

      setState(() {
        _availableMethods = methods;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _availableMethods = [_AuthMethod.password];

        _errorMessage = 'Gagal memuat biometrik';
      });
    }
  }

  void _handleError(BiometricException e) {
    setState(() {
      _errorMessage = e.userMessage;

      _errorCode = e.code;

      if (e.requiresFallback) {
        _activeMethod = _AuthMethod.password;
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ScaleTransition(
          scale: _isLoading ? _pulseAnim : const AlwaysStoppedAnimation(1.0),

          child: Icon(Icons.fingerprint, size: 90),
        ),
      ),
    );
  }
}
