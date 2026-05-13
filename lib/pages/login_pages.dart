// Enum internal untuk mode tampilan
enum _AuthMethod { face, fingerprint, password }

class _LoginPageState extends State<LoginPage> {
  _AuthMethod? _activeMethod;  // null = halaman pemilihan metode
  bool _isLoading = false;
  String? _errorMessage;
  BiometricErrorCode? _errorCode;
  List<_AuthMethod> _availableMethods = [];  // diisi saat initState
}

@override
void initState() {
  super.initState();
  _init();  // Panggil async, jangan await di initState
}

Future<void> _init() async {
  final available = await _service.isBiometricAvailable();
  final types = await _service.getAvailableBiometrics();

  // Tentukan metode yang tersedia berdasarkan BiometricType
  // Android face  → BiometricType.weak
  // iOS Face ID   → BiometricType.face
  // Fingerprint   → BiometricType.fingerprint atau BiometricType.strong
  final hasFace = types.contains(BiometricType.face) || types.contains(BiometricType.weak);
  final hasFingerprint = types.contains(BiometricType.fingerprint) ||
      types.contains(BiometricType.strong);

  // Password selalu tersedia
  setState(() { _availableMethods = [..., _AuthMethod.password]; });
}
// Animasi 'berdenyut' saat menunggu respons biometrik
late final AnimationController _pulseController = AnimationController(
  vsync: this,
  duration: const Duration(milliseconds: 900),
)..repeat(reverse: true);  // otomatis bolak-balik

late final Animation<double> _pulseAnim = Tween(begin: 1.0, end: 1.12).animate(
  CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
);

// Digunakan di widget:
ScaleTransition(
  scale: _isLoading ? _pulseAnim : const AlwaysStoppedAnimation(1.0),
  child: /* ikon biometrik */,
)

void _handleError(BiometricException e) {
  setState(() {
    _errorMessage = e.userMessage;
    _errorCode = e.code;
    // Jika error membutuhkan fallback (lockout permanen / tidak ada hardware),
    // otomatis pindah ke form password
    if (e.requiresFallback) _activeMethod = _AuthMethod.password;
  });
}
