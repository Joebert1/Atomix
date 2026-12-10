import 'package:flutter/material.dart';
import '../features/splash/splash_screen.dart';
import 'main_screen.dart';
import '../features/learn/learn_screen.dart';
import '../features/practice/practice_screen.dart';
import '../features/quiz/quiz_screen.dart';
import '../features/balance_game/balance_game_screen.dart';
import '../features/mini_games/mini_games_screen.dart';
import '../features/periodic_table/screens/periodic_table_screen.dart';
import '../features/helper/helper_screen.dart';
import '../features/progress/progress_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String home = '/home';
  static const String learn = '/learn';
  static const String practice = '/practice';
  static const String balanceGame = '/balance-game';
  static const String miniGames = '/mini-games';
  static const String quiz = '/quiz';
  static const String periodicTable = '/periodic-table';
  static const String helper = '/helper';
  static const String progress = '/progress';

  static Map<String, WidgetBuilder> get routes {
    return {
      splash: (context) => const SplashScreen(),
      home: (context) => const MainScreen(),
      learn: (context) => const LearnScreen(),
      practice: (context) => const PracticeScreen(),
      balanceGame: (context) => const BalanceGameScreen(),
      miniGames: (context) => const MiniGamesScreen(),
      quiz: (context) => const QuizScreen(),
      periodicTable: (context) => const PeriodicTableScreen(),
      helper: (context) => const HelperScreen(),
      progress: (context) => const ProgressScreen(),
    };
  }
}
