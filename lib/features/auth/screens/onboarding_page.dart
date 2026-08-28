import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<Map<String, String>> _onboardingData = [
    {
      "image":
          "assets/images/onboarding/onboarding_1.png",
      "title": "Berbagi tugas, bukan berbagi beban.",
      "description":
          "ParentSync membantu kamu dan pasangan mengelola tugas bersama, agar tidak ada tanggung jawab yang terlewat.",
    },
    {
      "image":
          "assets/images/onboarding/onboarding_2.png",
      "title": "Tetap teratur, setiap hari.",
      "description":
          "Lihat apa yang perlu dilakukan, pantau progres, dan rayakan hal-hal kecil yang kalian selesaikan bersama.",
    },
    {
      "image":
          "assets/images/onboarding/onboarding_3.png",
      "title": "Lebih kompak, rumah lebih nyaman.",
      "description":
          "ParentSync membantu mendukung kerja sama dan menciptakan keseimbangan dalam kehidupan keluarga.",
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToLogin() {
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
  
                  _currentIndex > 0
                      ? IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.black87,
                          ),
                          onPressed: () {
                            _pageController.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },
                        )
                      : const SizedBox(
                          width: 48,
                        ), 
                  TextButton(
                    onPressed: _goToLogin,
                    child: const Text(
                      "Lewati",
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _onboardingData.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return Column(
                    children: [
     
                      Expanded(
                        flex: 10,
                        child: SizedBox(
                          width: double.infinity,
                          child: Image.asset(
                            _onboardingData[index]["image"]!,
                            fit: BoxFit
                                .cover, 
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                  
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          children: [
                            Text(
                              _onboardingData[index]["title"]!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF5D9EB9),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _onboardingData[index]["description"]!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Colors.black87,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Expanded(
                        flex: 1,
                        child: SizedBox(),
                      ), 
                    ],
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(
                      0xFFE0A96D,
                    ), 
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    if (_currentIndex == _onboardingData.length - 1) {
                      _goToLogin();
                    } else {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: Text(
                    _currentIndex == _onboardingData.length - 1
                        ? "Mulai Sekarang"
                        : "Selanjutnya",
                    style: const TextStyle(
                      color: Colors.black87, 
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
