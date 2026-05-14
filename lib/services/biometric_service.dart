import 'package:biometric_auth/services/biometric_exception.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

class BiometricService {

  final LocalAuthentication _auth = LocalAuthentication();
  Future<bool> isBiometricAvailable() async {

    final bool canCheck =
        await _auth.canCheckBiometrics;

    final bool isSupported =
        await _auth.isDeviceSupported();

    return canCheck && isSupported;
  }

  Future<List<BiometricType>>
      getAvailableBiometrics() async {

    return await _auth.getAvailableBiometrics();
  }

  Future<bool> authenticate({
    String reason = 'Verifikasi identitas diperlukan',
  }) async {

    try {
      final bool available =
          await isBiometricAvailable();
      if (!available) {
        throw BiometricException(
          code:
              BiometricErrorCode.noBiometricHardware,
          message:
              'Biometric hardware not available',
          userMessage:
              'Perangkat tidak mendukung biometrik.',
        );
      }

      final List<BiometricType> types =
          await getAvailableBiometrics();
      if (types.isEmpty) {
        throw BiometricException(
          code: BiometricErrorCode.notEnrolled,
          message: 'No biometrics enrolled',
          userMessage:
              'Belum ada sidik jari atau wajah terdaftar.',
        );
      }

      final bool result =
          await _auth.authenticate(
        localizedReason: reason,
        authMessages: const [
          AndroidAuthMessages(
            signInTitle:
                'Verifikasi Diperlukan',
            cancelButton: 'Batal',
            signInHint:
                'Tempelkan jari atau arahkan wajah',
          ),
        ],

        biometricOnly: false,
        sensitiveTransaction: true,
        persistAcrossBackgrounding: true,
      );

      // 4. USER MENEKAN BATAL
      if (!result) {
        throw BiometricException(
          code:
              BiometricErrorCode.userCanceled,
          message:
              'Authentication canceled by user',
          userMessage:
              'Autentikasi dibatalkan.',
        );
      }
      return true;
    }
    on LocalAuthException catch (e) {
      throw BiometricException
          .fromLocalAuthException(e);
    }
    catch (e) {
      throw BiometricException(
        code: BiometricErrorCode.unknown,
        message: e.toString(),
        userMessage:
            'Terjadi kesalahan saat autentikasi.',
      );
    }
  }
}