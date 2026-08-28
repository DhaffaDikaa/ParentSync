import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/manage_task_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/notification_service.dart';

class AddAssignedTaskScreen extends StatefulWidget {
  const AddAssignedTaskScreen({super.key});

  @override
  State<AddAssignedTaskScreen> createState() => _AddAssignedTaskScreenState();
}

class _AddAssignedTaskScreenState extends State<AddAssignedTaskScreen> {
  final _nameController = TextEditingController();
  TimeOfDay? _selectedTime;
  String _selectedPriority = 'Normal';
  String _selectedAssignee = '';
  bool _isRepetitive = true;
  bool _isSaving = false;
  List<String> _selectedDays = ["1", "2", "3", "4", "5", "6", "7"];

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ManageTaskProvider>();
      provider.fetchAllTasks().then((_) {
        if (mounted) {
          setState(() {
            _selectedAssignee = provider.myId;
          });
        }
      });
    });
  }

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
    if (_selectedTime == null) return "07:15";
    final dt = DateTime(2000, 1, 1, _selectedTime!.hour, _selectedTime!.minute);
    String hour = dt.hour.toString().padLeft(2, '0');
    String minute = dt.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ManageTaskProvider>();
    final bool hasPartner = provider.partnerId.isNotEmpty;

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
          "Tambah Kegiatan Baru",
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
              controller: _nameController,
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
                    onTap: hasPartner
                        ? () => setState(
                            () => _selectedAssignee = provider.partnerId,
                          )
                        : () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Pasangan belum bergabung ke room ini.',
                                ),
                              ),
                            );
                          },
                    child: Opacity(
                      opacity: hasPartner ? 1.0 : 0.4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color:
                              _selectedAssignee == provider.partnerId &&
                                  hasPartner
                              ? const Color(0xFFDA9E53)
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          hasPartner
                              ? "Pasangan (${provider.partnerName.split(' ')[0]})"
                              : "Pasangan (belum ada)",
                          style: TextStyle(
                            color:
                                _selectedAssignee == provider.partnerId &&
                                    hasPartner
                                ? Colors.white
                                : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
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
              onPressed: (provider.isLoading || _isSaving)
                  ? null
                  : () async {
                      if (_nameController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Nama kegiatan tidak boleh kosong'),
                          ),
                        );
                        return;
                      }

                      setState(() => _isSaving = true);

                      try {
                        String activeDaysStr = _isRepetitive
                            ? _selectedDays.join(',')
                            : _selectedDays.firstOrNull ?? '1';

                        final supabase = Supabase.instance.client;
                        final room = await supabase
                            .from('rooms')
                            .select('id')
                            .or(
                              'creator_id.eq.${provider.myId},partner_id.eq.${provider.myId}',
                            )
                            .maybeSingle();

                        if (room == null) return;

                        final assignedTo = _selectedAssignee.isEmpty
                            ? null
                            : _selectedAssignee;

                        final inserted = await supabase
                            .from('tasks')
                            .insert({
                              'room_id': room['id'],
                              'title': _nameController.text.trim(),
                              'schedule_time': _formattedTime,
                              'active_days': activeDaysStr,
                              'assigned_to': assignedTo,
                              'priority': _selectedPriority,
                              'is_repeat': _isRepetitive,
                            })
                            .select()
                            .single();

                        final timeParts = _formattedTime.split(':');
                        final activeDaysInt = activeDaysStr
                            .split(',')
                            .map((d) => int.parse(d))
                            .toList();

                        await NotificationService.scheduleTaskNotifications(
                          taskId: inserted['id'].toString(),
                          taskTitle: _nameController.text.trim(),
                          priority: _selectedPriority,
                          hour: int.parse(timeParts[0]),
                          minute: int.parse(timeParts[1]),
                          activeDays: activeDaysInt,
                        );

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Kegiatan berhasil ditambahkan!"),
                            ),
                          );
                          context.pop();
                        }
                      } catch (e) {
                        debugPrint("Error saving assigned task: $e");
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Gagal menyimpan kegiatan."),
                            ),
                          );
                        }
                      } finally {
                        if (mounted) setState(() => _isSaving = false);
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDA9E53),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      "Simpan Kegiatan",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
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
