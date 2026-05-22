import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';

class LoginController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Tidak memerlukan instansiasi GoogleSignIn() manual lagi untuk platform Web

  late TextEditingController emailController;
  late TextEditingController passwordController;

  final formKey = GlobalKey<FormState>();

  var isLoading = false.obs;
  var isObscure = true.obs;
  var isRegisterMode = false.obs;

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

  // ================= LOGIN / REGISTER =================
  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    isLoading.value = true;

    try {
      // REGISTER
      if (isRegisterMode.value) {
        await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        Get.snackbar(
          'Berhasil',
          'Akun berhasil dibuat',
          snackPosition: SnackPosition.BOTTOM,
        );

        Get.offAllNamed(Routes.HOME);
      }
      // LOGIN
      else {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        Get.offAllNamed(Routes.HOME);
      }
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Error',
        e.message ?? 'Terjadi kesalahan',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // ================= LOGIN GOOGLE (VERSI AMAN UNTUK FLUTTER WEB) =================
  Future<void> loginWithGoogle() async {
    isLoading.value = true;

    try {
      // 1. Buat provider autentikasi langsung dari Firebase Auth
      final GoogleAuthProvider googleProvider = GoogleAuthProvider();

      // 2. Tambahkan hak akses scope data yang dibutuhkan
      googleProvider.addScope('email');
      googleProvider.addScope('profile');

      // 3. Pemicu popup login Google yang sangat bersahabat untuk localhost browser
      final UserCredential userCredential = await _auth.signInWithPopup(
        googleProvider,
      );

      // 4. Jika data user berhasil didapatkan dari popup, pindah ke halaman Home
      if (userCredential.user != null) {
        Get.offAllNamed(Routes.HOME);
      }
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Error',
        e.message ?? 'Terjadi kesalahan saat masuk dengan Google',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // ================= FORGOT PASSWORD =================
  Future<void> forgotPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      Get.snackbar(
        'Error',
        'Masukkan email terlebih dahulu',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      await _auth.sendPasswordResetEmail(email: email);
      Get.snackbar(
        'Berhasil',
        'Link reset password dikirim ke email',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
