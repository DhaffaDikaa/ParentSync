import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/task_provider.dart';

class TaskSwipeScreen extends StatefulWidget {
  const TaskSwipeScreen({super.key});

  @override
  State<TaskSwipeScreen> createState() => _TaskSwipeScreenState();
}

class _TaskSwipeScreenState extends State<TaskSwipeScreen> {
 
  final CardSwiperController _swiperController = CardSwiperController();

  final String _logoImagePath = 'assets/images/logo.png';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().loadUnassignedTasks();
    });
  }

  @override
  void dispose() {
    _swiperController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FA),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
  
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        taskProvider.unassignedTasks.isEmpty
                            ? "Kerja Bagus!" 
                            : "Bagi Tugas Hari Ini",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        taskProvider.unassignedTasks.isEmpty
                            ? "Semua tugas sudah terbagi."
                            : "Kiri untuk pasangan, Kanan untukmu",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFF5B9BAA),
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        _logoImagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.family_restroom,
                            color: Colors.white,
                            size: 24,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: taskProvider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFDA9E53),
                      ),
                    )
                  : taskProvider.unassignedTasks.isEmpty
                  ? _buildSuccessScreen(
                      context,
                    )
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 20.0),
                      child: CardSwiper(
                        controller: _swiperController,
                        isLoop: false,
                        onEnd: () {
                       
                          taskProvider.clearUnassignedTasks();
                        },
                        cardsCount: taskProvider.unassignedTasks.length,
                        numberOfCardsDisplayed:
                            taskProvider.unassignedTasks.length > 2
                            ? 3
                            : taskProvider.unassignedTasks.length,
                        backCardOffset: const Offset(0, 40),
                        padding: const EdgeInsets.all(24.0),

                        onUndo: (previousIndex, currentIndex, direction) {
                          taskProvider.undoSwipe(previousIndex!);
                          return true;
                        },

                        onSwipe: (previousIndex, currentIndex, direction) {
                          bool isRight = direction == CardSwiperDirection.right;
                          taskProvider.handleSwipe(previousIndex, isRight);
                          return true;
                        },
                        cardBuilder:
                            (
                              context,
                              index,
                              horizontalOffsetPercentage,
                              verticalOffsetPercentage,
                            ) {
                              final task = taskProvider.unassignedTasks[index];
                              return _buildTaskCard(task);
                            },
                      ),
                    ),
            ),

            if (taskProvider.unassignedTasks.isNotEmpty &&
                !taskProvider.isLoading)
              Padding(
                padding: const EdgeInsets.only(
                  bottom: 40.0,
                  left: 40,
                  right: 40,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSwipeIndicator(
                      Icons.arrow_back,
                      "Pasangan",
                      const Color(0xFF5B9BAA),
                    ),
                    GestureDetector(
                      onTap: () => _swiperController.undo(),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black12, blurRadius: 8),
                          ],
                        ),
                        child: const Icon(
                          Icons.undo,
                          color: Colors.grey,
                          size: 28,
                        ),
                      ),
                    ),

                    _buildSwipeIndicator(
                      Icons.arrow_forward,
                      "Saya",
                      const Color(0xFFDA9E53),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessScreen(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(), 
          Icon(Icons.check_circle, size: 80, color: Colors.green.shade400),
          const SizedBox(height: 24),
          const Text(
            "Semua tugas berhasil dibagikan! 🎉",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
         
          const Text(
            "(Untuk mengedit pembagian atau melihat detail tugas, silakan buka menu Activity)",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 14, height: 1.5),
          ),
          const Spacer(), 
     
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
              onPressed: () => context.go('/home'),
              child: const Text(
                "Selesai & Masuk Beranda",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task) {
    String priority = task['priority'] ?? 'Normal';
    Color priorityColor = priority == 'Urgent'
        ? Colors.redAccent
        : priority == 'Low'
        ? Colors.lightGreen
        : const Color(0xFFDA9E53);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 120,
              decoration: const BoxDecoration(
                color: Color(0xFFE6F0F4),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 10),
                    ],
                  ),
                  child: Icon(
                    Icons.cleaning_services_rounded,
                    size: 50,
                    color: priorityColor,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  task['title'] ?? 'Tugas',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F2EB),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 16,
                        color: Color(0xFFDA9E53),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        task['schedule_time'] ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFDA9E53),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: priorityColor),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    priority,
                    style: TextStyle(
                      color: priorityColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwipeIndicator(IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.5)),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
