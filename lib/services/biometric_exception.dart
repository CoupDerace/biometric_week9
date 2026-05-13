import 'package:local_auth/error_codes.dart';
import 'package:local_auth/local_auth.dart';

enum BiometricErrorCode {
  noBiometricHardware, // Tidak ada sensor biometrik
  notEnrolled,         // Belum ada sidik jari / face terdaftar
  temporaryLockout,    // Terkunci sementara
  biometricLockout,    // Terkunci permanen
  userCanceled,        // User membatalkan
  systemCanceled,      // Sistem membatalkan
  unknown,             // Error tidak diketahui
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

  factory BiometricException.fromLocalAuthException(
    LocalAuthException e,
  ) {

    switch (e.code) {

      case LocalAuthExceptionCode.noBiometricHardware:
        return BiometricException(
          code: BiometricErrorCode.noBiometricHardware,
          message: e.message ?? 'No biometric hardware',
          userMessage:
              'Perangkat tidak memiliki sensor biometrik.',
        );

\      case LocalAuthExceptionCode.noBiometricsEnrolled:
        return BiometricException(
          code: BiometricErrorCode.notEnrolled,
          message: e.message ?? 'No biometrics enrolled',
          userMessage:
              'Belum ada sidik jari tersimpan. Daftarkan di Pengaturan.',
        );

      case LocalAuthExceptionCode.temporaryLockout:
        return BiometricException(
          code: BiometricErrorCode.temporaryLockout,
          message: e.message ?? 'Temporary lockout',
          userMessage:
              'Terlalu banyak percobaan gagal. Coba lagi nanti.',
        );

      case LocalAuthExceptionCode.biometricLockout:
        return BiometricException(
          code: BiometricErrorCode.biometricLockout,
          message: e.message ?? 'Biometric lockout',
          userMessage:
              'Biometrik terkunci. Buka perangkat dengan PIN terlebih dahulu.',
        );

      case LocalAuthExceptionCode.userCanceled:
        return BiometricException(
          code: BiometricErrorCode.userCanceled,
          message: e.message ?? 'User canceled',
          userMessage: 'Autentikasi dibatalkan.',
        );

      case LocalAuthExceptionCode.systemCanceled:
        return BiometricException(
          code: BiometricErrorCode.systemCanceled,
          message: e.message ?? 'System canceled',
          userMessage:
              'Autentikasi dibatalkan oleh sistem.',
        );

      default:
        return BiometricException(
          code: BiometricErrorCode.unknown,
          message: e.message ?? 'Unknown error',
          userMessage:
              'Terjadi kesalahan biometrik.',
        );
    }
  }

  bool get isRetryable =>
      code == BiometricErrorCode.userCanceled ||
      code == BiometricErrorCode.systemCanceled ||
      code == BiometricErrorCode.unknown;

  bool get requiresSettings =>
      code == BiometricErrorCode.notEnrolled;

  bool get requiresFallback =>
      code == BiometricErrorCode.noBiometricHardware ||
      code == BiometricErrorCode.biometricLockout;
}