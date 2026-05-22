import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class HomeController extends GetxController {
  // ─── STATE MANAGEMENT MENUS & USER ─────────────────────────
  var selectedMenu = 'Dashboard'.obs;
  var userName = 'hitam'.obs;
  var userEmail = 'hitam@gmail.com'.obs;

  // ─── TASK COUNTERS (STATE) ──────────────────────────────────
  var totalTasks = 0.obs;
  var completedTasks = 0.obs;
  var pendingTasks = 0.obs;

  // ─── LIST DATA TUGAS (MOCK/FIREBASE STATE) ──────────────────
  var allTasks = <Map<String, dynamic>>[].obs;
  var todayTasks = <Map<String, dynamic>>[].obs;
  var selectedDate = DateTime.now().obs;

  // ─── FORM INPUT CONTROLLERS & STATE ─────────────────────────
  final titleController = TextEditingController();
  var selectedDeadlineDate = DateTime.now().obs;
  var selectedDeadlineTime = '08:00 AM'.obs;
  var selectedTaskType = 'Tugas Individu'.obs;
  var isNotificationOn = false.obs;

  // ─── NOTIFICATION ENGINE OBJECTS ────────────────────────────
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Timer? _deadlineCheckTimer;
  var notifiedTaskIds = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadSampleTasks();

    // 1. Jalankan inisialisasi system pop-up notification
    _initSystemNotifications();

    // 2. Jalankan pengecekan background perkala tiap 1 menit
    _startDeadlineChecker();
  }

  @override
  void onClose() {
    _deadlineCheckTimer?.cancel();
    super.onClose();
  }

  // ─── INIT SYSTEM NOTIFIKASI POP-UP LOKAL ────────────────────
  Future<void> _initSystemNotifications() async {
    // Pengaturan untuk Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Pengaturan untuk iOS / MacOS
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
          macOS: initializationSettingsDarwin,
        );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Logika aksi jika pop-up notifikasi diklik oleh user
        selectedMenu.value = 'Tugas';
      },
    );
  }

  void _loadSampleTasks() {
    allTasks.assignAll([
      {
        'id': '1',
        'title': 'pweb',
        'time': '11:59 PM',
        'deadlineDate': DateFormat(
          'dd MMM yyyy',
          'id_ID',
        ).format(DateTime.now()),
        'taskType': 'Tugas Individu',
        'isNotificationOn': true,
        'completed': false,
        'priority': 'Tinggi',
      },
    ]);
    _updateTaskCounters();
  }

  void _updateTaskCounters() {
    totalTasks.value = allTasks.length;
    completedTasks.value = allTasks
        .where((task) => task['completed'] == true)
        .length;
    pendingTasks.value = totalTasks.value - completedTasks.value;
    todayTasks.assignAll(allTasks);
  }

  // ─── LOGIKA UTAMA: PENGECEK DEADLINE BERKALA ────────────────
  void _startDeadlineChecker() {
    _deadlineCheckTimer = Timer.periodic(const Duration(seconds: 60), (timer) {
      _checkApproachingDeadlines();
    });
  }

  void _checkApproachingDeadlines() {
    DateTime sekarang = DateTime.now();

    for (var task in allTasks) {
      if (task['completed'] == true || task['isNotificationOn'] != true)
        continue;
      if (notifiedTaskIds.contains(task['id'])) continue;

      try {
        String dateString = task['deadlineDate'];
        String timeString = task['time'];

        DateTime deadlineDateTime = _parseDateTime(dateString, timeString);
        Duration selisih = deadlineDateTime.difference(sekarang);

        // Jika sisa waktu deadline kurang dari 60 menit dan belum terlewat
        if (selisih.inMinutes <= 60 && selisih.inMinutes > 0) {
          notifiedTaskIds.add(task['id']);

          // MEMANGGIL POP-UP NOTIFIKASI SISTEM (SESUAI PERMINTAAN)
          _triggerSystemPopUpNotification(
            id: int.parse(task['id']),
            taskTitle: task['title'],
            remainingMinutes: selisih.inMinutes,
          );
        }
      } catch (e) {
        debugPrint('Gagal memproses data waktu: $e');
      }
    }
  }

  DateTime _parseDateTime(String dateStr, String timeStr) {
    DateFormat inputFormat = DateFormat("dd MMM yyyy hh:mm a", "id_ID");
    return inputFormat.parse("$dateStr $timeStr");
  }

  // ─── PROSES TRIGGER POP-UP SYSTEM NOTIFICATION ──────────────
  Future<void> _triggerSystemPopUpNotification({
    required int id,
    required String taskTitle,
    required int remainingMinutes,
  }) async {
    // Channel setting wajib untuk OS Android agar pop-up melayang muncul
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'deadline_channel_id',
          'Pemberitahuan Tugas',
          channelDescription: 'Notifikasi pengingat batas waktu deadline tugas',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
          playSound: true,
        );

    const DarwinNotificationDetails darwinPlatformChannelSpecifics =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: darwinPlatformChannelSpecifics,
      macOS: darwinPlatformChannelSpecifics,
    );

    // Menampilkan Notifikasi Sistem luar aplikasi dengan teks kustom Anda
    await flutterLocalNotificationsPlugin.show(
      id,
      'Deadline Tugas $taskTitle Sebentar Lagi!', // Judul Utama Pop-up Anda
      'Tugas ini harus dikumpulkan dalam waktu $remainingMinutes menit lagi.', // Sub-deskripsi teks
      platformChannelSpecifics,
    );
  }

  // ─── DATE & TIME PICKERS ────────────────────────────────────
  Future<void> chooseDeadlineDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDeadlineDate.value,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF7E57C2),
              onPrimary: Colors.white,
              onSurface: Color(0xFF311B92),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      selectedDeadlineDate.value = picked;
    }
  }

  Future<void> chooseDeadlineTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      if (context.mounted) {
        selectedDeadlineTime.value = picked.format(context);
      }
    }
  }

  // ─── DIALOG MODAL TAMBAH TUGAS BARU ────────────────────────
  void showAddDialog() {
    titleController.clear();
    selectedDeadlineDate.value = DateTime.now();
    selectedDeadlineTime.value = '08:00 AM';
    selectedTaskType.value = 'Tugas Individu';
    isNotificationOn.value = false;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFFF5F0FF),
        child: Container(
          width: 600,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tambah Tugas Baru',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF311B92),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    hintText: 'Judul Tugas (cth: pweb)',
                    prefixIcon: Icon(
                      Icons.check_circle_outline_rounded,
                      color: Color(0xFF7E57C2),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => InkWell(
                        onTap: () => chooseDeadlineDate(Get.context!),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_month_rounded,
                                color: Color(0xFF7E57C2),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                DateFormat(
                                  'dd MMM yyyy',
                                  'id_ID',
                                ).format(selectedDeadlineDate.value),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Obx(
                      () => InkWell(
                        onTap: () => chooseDeadlineTime(Get.context!),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                color: Color(0xFF7E57C2),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                selectedDeadlineTime.value,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Obx(
                  () => DropdownButtonFormField<String>(
                    value: selectedTaskType.value,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      prefixIcon: Icon(
                        Icons.people_outline_rounded,
                        color: Color(0xFF7E57C2),
                      ),
                      prefixIconConstraints: BoxConstraints(minWidth: 40),
                    ),
                    icon: const Icon(
                      Icons.arrow_drop_down_rounded,
                      color: Color(0xFF7E57C2),
                      size: 30,
                    ),
                    items: ['Tugas Individu', 'Tugas Kelompok'].map((
                      String value,
                    ) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(
                          value,
                          style: const TextStyle(fontSize: 14),
                        ),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue != null) selectedTaskType.value = newValue;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          color: Color(0xFF7E57C2),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Hidupkan Notifikasi',
                          style: TextStyle(fontSize: 14, color: Colors.black87),
                        ),
                      ],
                    ),
                    Obx(
                      () => Switch(
                        value: isNotificationOn.value,
                        activeColor: const Color(0xFF7E57C2),
                        onChanged: (bool value) {
                          isNotificationOn.value = value;
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(
                          color: Color(0xFF7E57C2),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                          color: Color(0xFF7E57C2),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => saveTask(),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFF7E57C2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Tambah',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  // ─── SIMPAN DATA ────────────────────────────────────────────
  void saveTask() {
    if (titleController.text.trim().isEmpty) {
      Get.snackbar(
        'Peringatan',
        'Judul tugas tidak boleh kosong!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    String formattedDate = DateFormat(
      'dd MMM yyyy',
      'id_ID',
    ).format(selectedDeadlineDate.value);

    Map<String, dynamic> newTask = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': titleController.text.trim(),
      'time': selectedDeadlineTime.value,
      'deadlineDate': formattedDate,
      'taskType': selectedTaskType.value,
      'isNotificationOn': isNotificationOn.value,
      'completed': false,
      'priority': 'Normal',
    };

    allTasks.add(newTask);
    _updateTaskCounters();

    Get.back();
    Get.snackbar(
      'Berhasil',
      'Tugas baru berhasil ditambahkan!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF7E57C2),
      colorText: Colors.white,
    );
  }

  void toggleComplete(String id, bool currentStatus) {
    int index = allTasks.indexWhere((task) => task['id'] == id);
    if (index != -1) {
      allTasks[index]['completed'] = !currentStatus;
      allTasks.refresh();
      _updateTaskCounters();
    }
  }

  void deleteTask(String id) {
    allTasks.removeWhere((task) => task['id'] == id);
    _updateTaskCounters();
  }

  void showEditDialog(Map<String, dynamic> task) {}
  void logout() {}
}
