import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0FF),
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  // ─── SIDEBAR ───────────────────────────────────────────────
  Widget _buildSidebar() {
    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Color(0x11000000), blurRadius: 20)],
      ),
      child: Column(
        children: [
          const SizedBox(height: 40),

          // Avatar + nama
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF9575CD), Color(0xFF7E57C2)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7E57C2).withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.person_rounded,
              size: 38,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => Text(
              controller.userName.value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF311B92),
              ),
            ),
          ),
          Obx(
            () => Text(
              controller.userEmail.value,
              style: const TextStyle(fontSize: 11, color: Color(0xFF9E9E9E)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 32),

          // Menu
          Obx(
            () => Column(
              children: [
                _menuItem(Icons.dashboard_rounded, 'Dashboard'),
                _menuItem(Icons.task_alt_rounded, 'Tugas'),
                _menuItem(Icons.calendar_month_rounded, 'Kalender'),
                _menuItem(Icons.settings_rounded, 'Pengaturan'),
              ],
            ),
          ),

          const Spacer(),

          // TOMBOL KELUAR DI SIDEBAR
          Padding(
            padding: const EdgeInsets.all(16),
            child: InkWell(
              onTap: () => controller.logout(),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF7E57C2),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      color: Color(0xFF7E57C2),
                      size: 20,
                    ),
                    Spacer(),
                    SizedBox(width: 8),
                    Text(
                      'Keluar',
                      style: TextStyle(
                        color: Color(0xFF7E57C2),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String title) {
    final isActive = controller.selectedMenu.value == title;
    return GestureDetector(
      onTap: () => controller.selectedMenu.value = title,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF7E57C2) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isActive ? Colors.white : const Color(0xFF9E9E9E),
              size: 22,
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                color: isActive ? Colors.white : const Color(0xFF9E9E9E),
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── CONTENT ───────────────────────────────────────────────
  Widget _buildContent() {
    return Obx(() {
      switch (controller.selectedMenu.value) {
        case 'Tugas':
          return _buildTaskPage();
        case 'Kalender':
          return _buildCalendarPage();
        case 'Pengaturan':
          return _buildSettingsPage();
        default:
          return _buildDashboardPage();
      }
    });
  }

  // ─── DASHBOARD ─────────────────────────────────────────────
  Widget _buildDashboardPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(
                    () => Text(
                      'Halo, ${controller.userName.value}! 👋',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF311B92),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat(
                      'EEEE, dd MMMM yyyy',
                      'id_ID',
                    ).format(DateTime.now()),
                    style: const TextStyle(
                      color: Color(0xFF9E9E9E),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: controller.showAddDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7E57C2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 4,
                  shadowColor: const Color(0xFF7E57C2).withOpacity(0.4),
                ),
                icon: const Icon(Icons.add),
                label: const Text(
                  'Tambah Tugas',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Stat Cards
          Obx(
            () => Row(
              children: [
                Expanded(
                  child: _statCard(
                    'Total Tugas',
                    controller.totalTasks.value.toString(),
                    Icons.task_alt_rounded,
                    const Color(0xFF7E57C2),
                    const Color(0xFF9575CD),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _statCard(
                    'Selesai',
                    controller.completedTasks.value.toString(),
                    Icons.check_circle_rounded,
                    const Color(0xFF2E7D32),
                    const Color(0xFF43A047),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _statCard(
                    'Belum Selesai',
                    controller.pendingTasks.value.toString(),
                    Icons.pending_actions_rounded,
                    const Color(0xFFE65100),
                    const Color(0xFFFB8C00),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Progress bar
          Obx(() {
            final total = controller.totalTasks.value;
            final done = controller.completedTasks.value;
            final pct = total == 0 ? 0.0 : done / total;
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7E57C2).withOpacity(0.08),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Progress Hari Ini',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF311B92),
                        ),
                      ),
                      Text(
                        '${(pct * 100).toInt()}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF7E57C2),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: pct,
                      minHeight: 10,
                      backgroundColor: const Color(0xFFF5F0FF),
                      valueColor: const AlwaysStoppedAnimation(
                        Color(0xFF7E57C2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$done dari $total tugas selesai',
                    style: const TextStyle(
                      color: Color(0xFF9E9E9E),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 32),

          // Tugas Hari Ini
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tugas Hari Ini',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF311B92),
                ),
              ),
              TextButton(
                onPressed: () => controller.selectedMenu.value = 'Tugas',
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(color: Color(0xFF7E57C2)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Obx(() {
            final tasks = controller.todayTasks;
            if (tasks.isEmpty) {
              return _emptyState(
                'Belum ada tugas hari ini',
                Icons.task_alt_rounded,
              );
            }
            return Column(
              children: tasks.map((task) => _taskCard(task)).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color dark,
    Color light,
  ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [dark, light]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: dark.withOpacity(0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                title,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── PERBAIKAN UTAMA: KARTU TUGAS MENDUKUNG FITUR BARU ───────
  Widget _taskCard(Map<String, dynamic> task) {
    final isDone = task['completed'] == true;

    // Membaca data baru dari controller (menggunakan nilai default jika kosong)
    final priority = task['priority'] ?? 'Normal';
    final taskType = task['taskType'] ?? 'Tugas Individu';
    final deadlineDate = task['deadlineDate'] ?? '';
    final isNotificationOn = task['isNotificationOn'] == true;

    final priorityColor = priority == 'Tinggi'
        ? Colors.red
        : priority == 'Rendah'
        ? Colors.green
        : const Color(0xFF7E57C2);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7E57C2).withOpacity(0.07),
            blurRadius: 16,
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => controller.toggleComplete(task['id'], isDone),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone ? const Color(0xFF7E57C2) : Colors.transparent,
                border: Border.all(
                  color: isDone
                      ? const Color(0xFF7E57C2)
                      : const Color(0xFFBDBDBD),
                  width: 2,
                ),
              ),
              child: isDone
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task['title'],
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDone ? Colors.grey : const Color(0xFF311B92),
                    decoration: isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 6),

                // Responsif Info Bar (Waktu, Tanggal, Jenis Tugas, Notifikasi)
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Tanggal & Waktu Deadline
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 14,
                          color: Color(0xFF9E9E9E),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          deadlineDate.isNotEmpty
                              ? "$deadlineDate, ${task['time']}"
                              : task['time'],
                          style: const TextStyle(
                            color: Color(0xFF9E9E9E),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                    // Badge Jenis Tugas (Individu / Kelompok)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          taskType == 'Tugas Kelompok'
                              ? Icons.people_outline_rounded
                              : Icons.person_outline_rounded,
                          size: 14,
                          color: const Color(0xFF7E57C2),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          taskType,
                          style: const TextStyle(
                            color: Color(0xFF7E57C2),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    // Indikator Notifikasi Lonceng (Jika Aktif)
                    if (isNotificationOn)
                      const Icon(
                        Icons.notifications_active_rounded,
                        size: 14,
                        color: Colors.amber,
                      ),

                    // Badge Prioritas Utama
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: priorityColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        priority,
                        style: TextStyle(
                          color: priorityColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => controller.showEditDialog(task),
            icon: const Icon(
              Icons.edit_rounded,
              color: Color(0xFF9575CD),
              size: 20,
            ),
          ),
          IconButton(
            onPressed: () => controller.deleteTask(task['id']),
            icon: const Icon(
              Icons.delete_rounded,
              color: Colors.redAccent,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  // ─── HALAMAN TUGAS ─────────────────────────────────────────
  Widget _buildTaskPage() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Semua Tugas',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF311B92),
                ),
              ),
              ElevatedButton.icon(
                onPressed: controller.showAddDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7E57C2),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
                icon: const Icon(Icons.add),
                label: const Text(
                  'Tambah',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Obx(() {
              final tasks = controller.allTasks;
              if (tasks.isEmpty) {
                return _emptyState('Belum ada tugas', Icons.task_alt_rounded);
              }
              return ListView.builder(
                itemCount: tasks.length,
                itemBuilder: (_, i) => _taskCard(tasks[i]),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ─── HALAMAN KALENDER ──────────────────────────────────────
  Widget _buildCalendarPage() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kalender',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF311B92),
            ),
          ),
          const SizedBox(height: 24),
          Obx(
            () => Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7E57C2).withOpacity(0.08),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: CalendarDatePicker(
                initialDate: controller.selectedDate.value,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                onDateChanged: (date) => controller.selectedDate.value = date,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Obx(
            () => Text(
              'Tugas tanggal ${DateFormat('dd MMMM yyyy', 'id').format(controller.selectedDate.value)}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF311B92),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Obx(() {
              final tasks = controller.todayTasks;
              if (tasks.isEmpty) {
                return _emptyState(
                  'Tidak ada tugas di tanggal ini',
                  Icons.event_available,
                );
              }
              return ListView.builder(
                itemCount: tasks.length,
                itemBuilder: (_, i) => _taskCard(tasks[i]),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ─── HALAMAN PENGATURAN ────────────────────────────────────
  Widget _buildSettingsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengaturan',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF311B92),
            ),
          ),
          const SizedBox(height: 32),

          // Profil card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7E57C2).withOpacity(0.08),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF9575CD), Color(0xFF7E57C2)],
                    ),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(
                        () => Text(
                          controller.userName.value,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Color(0xFF311B92),
                          ),
                        ),
                      ),
                      Obx(
                        () => Text(
                          controller.userEmail.value,
                          style: const TextStyle(color: Color(0xFF9E9E9E)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          _settingTile(
            Icons.notifications_rounded,
            'Notifikasi',
            'Kelola notifikasi tugas',
          ),
          _settingTile(
            Icons.color_lens_rounded,
            'Tema',
            'Ubah tampilan aplikasi',
          ),
          _settingTile(Icons.language_rounded, 'Bahasa', 'Bahasa Indonesia'),
          _settingTile(
            Icons.info_outline_rounded,
            'Tentang Aplikasi',
            'Versi 1.0.0',
          ),
        ],
      ),
    );
  }

  Widget _settingTile(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7E57C2).withOpacity(0.06),
            blurRadius: 16,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F0FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF7E57C2), size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF311B92),
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF9E9E9E),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF9E9E9E)),
        ],
      ),
    );
  }

  Widget _emptyState(String text, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: const Color(0xFFD1C4E9)),
          const SizedBox(height: 16),
          Text(
            text,
            style: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 16),
          ),
        ],
      ),
    );
  }
}
