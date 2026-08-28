
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/task_provider.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _nameController = TextEditingController();
  TimeOfDay? _selectedTime;
  String _selectedPriority = 'Normal';
  bool _isRepeat = false;
  List<int> _selectedDays = [];

  final List<Map<String, dynamic>> _days = [
    {"label": "Senin", "value": 1},
    {"label": "Selasa", "value": 2},
    {"label": "Rabu", "value": 3},
    {"label": "Kamis", "value": 4},
    {"label": "Jumat", "value": 5},
    {"label": "Sabtu", "value": 6},
    {"label": "Minggu", "value": 7},
  ];

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() => _selectedTime = picked);
    }
  }

  String get _formattedTime {
    if (_selectedTime == null) return "Pilih Waktu";
    final dt = DateTime(2000, 1, 1, _selectedTime!.hour, _selectedTime!.minute);
    String hour = dt.hour.toString().padLeft(2, '0');
    String minute = dt.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }

  void _toggleDay(int dayValue) {
    setState(() {
      if (_selectedDays.contains(dayValue)) {
        _selectedDays.remove(dayValue);
      } else {
        _selectedDays.add(dayValue);
      }
      _selectedDays.sort();
    });
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Tambah Kegiatan",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              _buildInputContainer(
                title: "Nama Kegiatan",
                child: TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    hintText: "Contoh: Mengantar Anak",
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildInputContainer(
                title: "Waktu",
                child: InkWell(
                  onTap: () => _selectTime(context),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        color: Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _selectedTime == null ? "07:15" : _formattedTime,
                        style: TextStyle(
                          color: _selectedTime == null
                              ? Colors.grey
                              : Colors.black,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildInputContainer(
                title: "Prioritas",
                child: Container(
                  height: 50,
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
              _buildInputContainer(
                title: "Jadwal & Pengulangan",
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Jadikan Rutinitas (Ulangi)"),
                        Switch(
                          activeColor: const Color(0xFFDA9E53),
                          value: _isRepeat,
                          onChanged: (val) => setState(() => _isRepeat = val),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Pilih hari pelaksanaan:",
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: _days.map((day) {
                        bool isSelected = _selectedDays.contains(day["value"]);
                        return GestureDetector(
                          onTap: () => _toggleDay(day["value"]),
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
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDA9E53),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: taskProvider.isLoading
                      ? null
                      : () async {
                          if (_nameController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Nama kegiatan tidak boleh kosong',
                                ),
                              ),
                            );
                            return;
                          }
                          if (_formattedTime == "Pilih Waktu") {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Pilih waktu kegiatan terlebih dahulu',
                                ),
                              ),
                            );
                            return;
                          }
                          if (_selectedDays.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Pilih minimal 1 hari pelaksanaan',
                                ),
                              ),
                            );
                            return;
                          }

                          final success = await taskProvider.saveTask(
                            title: _nameController.text.trim(),
                            scheduleTime: _formattedTime,
                            priority: _selectedPriority,
                            isRepeat: _isRepeat,
                            activeDays: _selectedDays,
                          );
                          if (success && mounted) {
                            context.pop();
                          } else if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  taskProvider.errorMessage ?? "Gagal",
                                ),
                              ),
                            );
                          }
                        },
                  child: taskProvider.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Simpan Kegiatan",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputContainer({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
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
