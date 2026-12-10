import 'package:flutter/material.dart';
import '../widgets/bottom_nav.dart';
import '../features/home/home_screen.dart';
import '../features/learn/learn_screen.dart';
import '../features/practice/practice_screen.dart';
import '../features/quiz/quiz_screen.dart';
import '../features/helper/helper_screen.dart';
import '../core/audio/audio_controller.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(
        onNavigate: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      const LearnScreen(),
      const PracticeScreen(),
      const QuizScreen(),
      const HelperScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentIndex != 0) {
          setState(() {
            _currentIndex = 0;
          });
        }
      },
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: AtomixBottomNav(
          currentIndex: _currentIndex,
          onTap: (index) {
            if (_currentIndex != index) {
              AudioController.instance.playSfx(SfxType.navigation);
              setState(() {
                _currentIndex = index;
              });
            }
          },
        ),
      ),
    );
  }
}
