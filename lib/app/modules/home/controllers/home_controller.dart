import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../routes/app_pages.dart'; // Menggunakan import rute terpusat aplikasi

class HomeController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // User info
  var userName = ''.obs;
  var userEmail = ''.obs;

  // Stats
  var totalTasks = 0.obs;
  var completedTasks = 0.obs;
  var pendingTasks = 0.obs;

  // Task list
  var taskList = <Map<String, dynamic>>[].obs;

  // UI state
  var selectedMenu = 'Dashboard'.obs;
  var selectedDate = DateTime.now().obs;
  var isLoading = false.obs;

  // For add/edit dialog
  final titleController = TextEditingController();
  final timeController = TextEditingController();
  var selectedPriority = 'Normal'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUser();
    _listenTasks();
  }

  void _loadUser() {
    final user = _auth.currentUser;
    if (user != null) {
      userName.value =
          user.displayName ?? user.email?.split('@')[0] ?? 'Pengguna';
      userEmail.value = user.email ?? '';
    }
  }

  void _listenTasks() {
    final user = _auth.currentUser;
    if (user == null) return;

    _firestore
        .collection('users')
        .doc(user.uid)
        .collection('tasks')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .listen((snapshot) {
          taskList.value = snapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'id': doc.id,
              'title': data['title'] ?? '',
              'time': data['time'] ?? '',
              'completed': data['completed'] ?? false,
              'priority': data['priority'] ?? 'Normal',
              'date':
                  data['date'] ??
                  DateFormat('yyyy-MM-dd').format(DateTime.now()),
            };
          }).toList();

          totalTasks.value = taskList.length;
          completedTasks.value = taskList
              .where((t) => t['completed'] == true)
              .length;
          pendingTasks.value = taskList
              .where((t) => t['completed'] == false)
              .length;
        });
  }

  List<Map<String, dynamic>> get todayTasks {
    final today = DateFormat('yyyy-MM-dd').format(selectedDate.value);
    return taskList.where((t) => t['date'] == today).toList();
  }

  List<Map<String, dynamic>> get allTasks => taskList;

  Future<void> addTask() async {
    if (titleController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Judul tugas wajib diisi',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final user = _auth.currentUser;
    if (user == null) return;

    isLoading.value = true;
    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('tasks')
          .add({
            'title': titleController.text.trim(),
            'time': timeController.text.trim().isEmpty
                ? '-'
                : timeController.text.trim(),
            'completed': false,
            'priority': selectedPriority.value,
            'date': DateFormat('yyyy-MM-dd').format(selectedDate.value),
            'createdAt': FieldValue.serverTimestamp(),
          });

      titleController.clear();
      timeController.clear();
      selectedPriority.value = 'Normal';
      Get.back();
      Get.snackbar(
        'Berhasil',
        'Tugas berhasil ditambahkan',
        backgroundColor: const Color(0xFF7E57C2),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateTask(String id) async {
    if (titleController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Judul tugas wajib diisi',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final user = _auth.currentUser;
    if (user == null) return;

    isLoading.value = true;
    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('tasks')
          .doc(id)
          .update({
            'title': titleController.text.trim(),
            'time': timeController.text.trim().isEmpty
                ? '-'
                : timeController.text.trim(),
            'priority': selectedPriority.value,
          });

      titleController.clear();
      timeController.clear();
      Get.back();
      Get.snackbar(
        'Berhasil',
        'Tugas berhasil diperbarui',
        backgroundColor: const Color(0xFF7E57C2),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleComplete(String id, bool current) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('tasks')
        .doc(id)
        .update({'completed': !current});
  }

  Future<void> deleteTask(String id) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final confirm = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Tugas'),
        content: const Text('Apakah kamu yakin ingin menghapus tugas ini?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('tasks')
          .doc(id)
          .delete();

      Get.snackbar(
        'Berhasil',
        'Tugas berhasil dihapus',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void showAddDialog() {
    titleController.clear();
    timeController.clear();
    selectedPriority.value = 'Normal';
    _showTaskDialog(isEdit: false);
  }

  void showEditDialog(Map<String, dynamic> task) {
    titleController.text = task['title'];
    timeController.text = task['time'];
    selectedPriority.value = task['priority'] ?? 'Normal';
    _showTaskDialog(isEdit: true, taskId: task['id']);
  }

  void _showTaskDialog({required bool isEdit, String? taskId}) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEdit ? 'Edit Tugas' : 'Tambah Tugas Baru',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF311B92),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  hintText: 'Judul tugas...',
                  prefixIcon: const Icon(
                    Icons.task_alt,
                    color: Color(0xFF7E57C2),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF5F0FF),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: timeController,
                decoration: InputDecoration(
                  hintText: 'Waktu (cth: 08:00 AM)',
                  prefixIcon: const Icon(
                    Icons.access_time,
                    color: Color(0xFF7E57C2),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF5F0FF),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Obx(
                () => DropdownButtonFormField<String>(
                  value: selectedPriority.value,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(
                      Icons.flag,
                      color: Color(0xFF7E57C2),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF5F0FF),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: ['Rendah', 'Normal', 'Tinggi']
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) => selectedPriority.value = v!,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(
                      () => ElevatedButton(
                        onPressed: isLoading.value
                            ? null
                            : () => isEdit ? updateTask(taskId!) : addTask(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7E57C2),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isLoading.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(isEdit ? 'Simpan' : 'Tambah'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= PERBAIKAN LOGOUT VIA NAMED ROUTE =================
  Future<void> logout() async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar'),
        content: const Text('Apakah kamu yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7E57C2),
            ),
            onPressed: () => Get.back(result: true),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _auth.signOut();
      // PERBAIKAN: Menggunakan Named Route agar siklus binding halaman login ikut terpicu ulang
      Get.offAllNamed(Routes.LOGIN);
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    timeController.dispose();
    super.onClose();
  }
}
