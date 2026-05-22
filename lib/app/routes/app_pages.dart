import 'package:flutter/material.dart'; // Tambahkan jika belum ada
import 'package:get/get.dart';

import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
// Import LoginController agar bisa dibaca di BindingsBuilder
import '../modules/login/controllers/login_controller.dart';
import '../modules/login/views/login_view.dart';

import '../modules/register/bindings/register_binding.dart';
import '../modules/register/views/register_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static final routes = [
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginView(),
      // MENGUBAH LoginBinding() menjadi BindingsBuilder dengan fenix: true
      binding: BindingsBuilder(() {
        Get.lazyPut<LoginController>(() => LoginController(), fenix: true);
      }),
    ),

    GetPage(
      name: Routes.REGISTER,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
    ),

    GetPage(
      name: Routes.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
  ];
}
