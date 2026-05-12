// Enum internal untuk mode tampilan
enum _AuthMethod { face, fingerprint, password }

class _LoginPageState extends State<LoginPage> {
  _AuthMethod? _activeMethod;  // null = halaman pemilihan metode
  bool _isLoading = false;
  String? _errorMessage;
  BiometricErrorCode? _errorCode;
  List<_AuthMethod> _availableMethods = [];  // diisi saat initState
}

