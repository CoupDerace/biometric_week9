Future<bool> isBiometricAvailable() async {
  final bool canCheck = await _auth.canCheckBiometrics;  // Ada sensor?
  final bool isSupported = await _auth.isDeviceSupported(); // Device mendukung?
  return canCheck && isSupported;
}

Future<List<BiometricType>> getAvailableBiometrics() async {
  return await _auth.getAvailableBiometrics();
  // Mengembalikan list: [BiometricType.fingerprint, BiometricType.face, ...]
  // BiometricType.weak = face Android (2D), BiometricType.strong = fingerprint/iris
}

