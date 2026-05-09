import 'package:local_auth/local_auth.dart';

enum BiometricErrorCode {
  noBiometricHardware, // Tidak ada sensor biometrik di perangkat
  notEnrolled, // Sensor ada, tapi belum ada data sidik jari/wajah terdaftar
  temporaryLockout, // Terkunci sementara (terlalu banyak percobaan gagal)
  biometricLockout, // Terkunci permanen (butuh buka kunci perangkat dengan PIN dulu)
  userCanceled, // User menekan tombol Batal
  systemCanceled, // Sistem membatalkan (mis. ada telepon masuk)
  unknown,
}

class BiometricException implements Exception {
  final BiometricErrorCode code;
  final String message;
  final String userMessage;

  BiometricException({
    required this.code,
    required this.message,
    required this.userMessage,
  });

  factory BiometricException.fromLocalAuthException(LocalAuthException e) {
    switch (e.code) {
      case LocalAuthExceptionCode.noBiometricHardware:
        return BiometricException(
          code: BiometricErrorCode.noBiometricHardware,
          message: e.toString(),
          userMessage: 'Perangkat tidak memiliki sensor biometrik.',
        );

      case LocalAuthExceptionCode.noBiometricsEnrolled:
        return BiometricException(
          code: BiometricErrorCode.notEnrolled,
          message: e.toString(),
          userMessage:
              'Belum ada sidik jari tersimpan. Daftarkan di Pengaturan.',
        );

      default:
        return BiometricException(
          code: BiometricErrorCode.unknown,
          message: e.toString(),
          userMessage: 'Terjadi kesalahan biometrik.',
        );
    }
  }

  bool get isRetryable =>
      code == BiometricErrorCode.userCanceled ||
      code == BiometricErrorCode.systemCanceled ||
      code == BiometricErrorCode.unknown;

  bool get requiresSettings => code == BiometricErrorCode.notEnrolled;

  bool get requiresFallback =>
      code == BiometricErrorCode.noBiometricHardware ||
      code == BiometricErrorCode.biometricLockout;
}
