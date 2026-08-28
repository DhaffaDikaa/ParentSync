import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/manage_task_provider.dart';

class EditTaskDetailScreen extends StatefulWidget {
  final Map<String, dynamic> taskData;
  const EditTaskDetailScreen({super.key, required this.taskData});

  @override
  State<EditTaskDetailScreen> createState() => _EditTaskDetailScreenState();
}

class _EditTaskDetailScreenState extends State<EditTaskDetailScreen> {
  late TextEditingController _titleController;
  TimeOfDay? _selectedTime;
  late String _selectedAssignee;
  late String _selectedPriority;
  late List<String> _selectedDays;
  bool _isRepetitive = true;

  final List<Map<String, dynamic>> _daysList = [
    {"label": "Senin", "value": "1"},
    {"label": "Selasa", "value": "2"},
    {"label": "Rabu", "value": "3"},
    {"label": "Kamis", "value": "4"},
    {"label": "Jumat", "value": "5"},
    {"label": "Sabtu", "value": "6"},
    {"label": "Minggu", "value": "7"},
  ];

  @override
  void initState() {
    super.initState();
    final task = widget.taskData;
    _titleController = TextEditingController(text: task['title'] ?? '');

    String timeStr = task['schedule_time'] ?? '07:15';
    try {
      final parts = timeStr.split(':');
      _selectedTime = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    } catch (_) {
      _selectedTime = const TimeOfDay(hour: 7, minute: 15);
    }

    _selectedAssignee = task['assigned_to'] ?? '';

    String rawPriority = task['priority'] ?? 'Normal';
    if (rawPriority == 'Prioritas Tinggi') {
      _selectedPriority = 'Urgent';
    } else if (['Low', 'Normal', 'Urgent'].contains(rawPriority)) {
      _selectedPriority = rawPriority;
    } else {
      _selectedPriority = 'Normal';
    }

    String daysStr = task['active_days'] ?? '1,2,3,4,5,6,7';
    _selectedDays = daysStr.split(',');
    _isRepetitive = _selectedDays.length > 1;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() => _selectedTime = picked);
    }
  }

  String get _formattedTime {
    if (_selectedTime == null) return "07:15";
    final dt = DateTime(2000, 1, 1, _selectedTime!.hour, _selectedTime!.minute);
    String hour = dt.hour.toString().padLeft(2, '0');
    String minute = dt.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }

  void _saveChanges() async {
    final provider = context.read<ManageTaskProvider>();
    String activeDaysStr = _isRepetitive
        ? _selectedDays.join(',')
        : _selectedDays.firstOrNull ?? '1';
    final taskId = widget.taskData['id'] ?? widget.taskData['task_id'];
    if (taskId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: ID Kegiatan tidak ditemukan.")),
      );
      return;
    }

    bool success = await provider.updateTask(
      taskId: taskId.toString(),
      title: _titleController.text.trim(),
      scheduleTime: _formattedTime,
      activeDays: activeDaysStr,
      assignedTo: _selectedAssignee,
      priority: _selectedPriority,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Kegiatan berhasil diperbarui!")),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal memperbarui kegiatan.")),
        );
      }
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Hapus Kegiatan"),
        content: const Text("Apakah Anda yakin ingin menghapus kegiatan ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context);

              final provider = context.read<ManageTaskProvider>();
 
              final taskId =
                  widget.taskData['id'] ?? widget.taskData['task_id'];

              if (taskId == null) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Gagal: ID Tugas tidak valid."),
                    ),
                  );
                }
                return;
              }

              bool success = await provider.deleteTask(taskId.toString());
              if (mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Kegiatan berhasil dihapus.")),
                  );
                  Navigator.pop(context); 
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Gagal menghapus kegiatan. Periksa koneksi atau izin database.",
                      ),
                    ),
                  );
                }
              }
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ManageTaskProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          "Detail & Edit Kegiatan",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildCardSection(
            title: "Nama Kegiatan",
            child: TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: "Contoh: Mengantar Anak",
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(height: 16),

          _buildCardSection(
            title: "Waktu",
            child: InkWell(
              onTap: () => _selectTime(context),
              child: Row(
                children: [
                  const Icon(Icons.access_time, color: Colors.grey, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    _formattedTime,
                    style: const TextStyle(color: Colors.black87, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          _buildCardSection(
            title: "Dikerjakan Oleh",
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        setState(() => _selectedAssignee = provider.myId),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedAssignee == provider.myId
                            ? const Color(0xFFDA9E53)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        "Saya (${provider.myName.split(' ')[0]})",
                        style: TextStyle(
                          color: _selectedAssignee == provider.myId
                              ? Colors.white
                              : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        setState(() => _selectedAssignee = provider.partnerId),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedAssignee == provider.partnerId
                            ? const Color(0xFFDA9E53)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        "Pasangan (${provider.partnerName.split(' ')[0]})",
                        style: TextStyle(
                          color: _selectedAssignee == provider.partnerId
                              ? Colors.white
                              : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _buildCardSection(
            title: "Prioritas",
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFFE6F0F4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _buildPriorityOption("Low", Icons.low_priority),
                  _buildPriorityOption("Normal", Icons.remove),
                  _buildPriorityOption("Urgent", Icons.error_outline),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          _buildCardSection(
            title: "Jadwal & Pengulangan",
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Jadikan Rutinitas (Ulangi)",
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                    Switch(
                      value: _isRepetitive,
                      activeColor: const Color(0xFFDA9E53),
                      onChanged: (val) => setState(() => _isRepetitive = val),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  "Pilih hari pelaksanaan:",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: _daysList.map((day) {
                    bool isSelected = _selectedDays.contains(day["value"]);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (_isRepetitive) {
                            if (isSelected) {
                              if (_selectedDays.length > 1) {
                                _selectedDays.remove(day["value"]!);
                              }
                            } else {
                              _selectedDays.add(day["value"]!);
                            }
                          } else {
                            _selectedDays = [day["value"]!];
                          }
                          _selectedDays.sort();
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF5B9BAA)
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          day["label"],
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: provider.isLoading ? null : _saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDA9E53),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: provider.isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "Simpan Perubahan",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: provider.isLoading ? null : _confirmDelete,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: const BorderSide(color: Colors.redAccent),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Hapus Kegiatan",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildCardSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _buildPriorityOption(String label, IconData icon) {
    bool isSelected = _selectedPriority == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPriority = label),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [const BoxShadow(color: Colors.black12, blurRadius: 4)]
                : [],
          ),
          margin: const EdgeInsets.all(4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.black : Colors.grey,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? Colors.black : Colors.grey,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
