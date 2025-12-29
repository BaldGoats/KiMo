import 'package:flutter/material.dart';
import 'package:kimo2/core/constants/route_names.dart';
import 'package:kimo2/presentation/screens/home/home_screen.dart';
import 'package:kimo2/presentation/screens/note/moment_edit_screen.dart';
import 'package:kimo2/presentation/screens/note/record_edit_screen.dart';
import 'package:kimo2/presentation/screens/note/article_edit_screen.dart';
import 'package:kimo2/presentation/screens/note/anniversary_edit_screen.dart';
import 'package:kimo2/presentation/screens/user/user_menu_screen.dart';
import 'package:kimo2/presentation/screens/user/login_screen.dart';
import 'package:kimo2/presentation/screens/user/register_screen.dart';
import 'package:kimo2/presentation/screens/user/profile_screen.dart';
import 'package:kimo2/presentation/screens/settings/settings_screen.dart';
import 'package:kimo2/presentation/screens/settings/appearance_settings_screen.dart';
import 'package:kimo2/presentation/screens/settings/ai_settings_screen.dart';
import 'package:kimo2/presentation/screens/settings/data_settings_screen.dart';
import 'package:kimo2/presentation/screens/search/search_screen.dart';
import 'package:kimo2/presentation/screens/trash/trash_screen.dart';

/// 应用路由配置
class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );
      
      case RouteNames.momentEdit:
        final noteId = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => MomentEditScreen(noteId: noteId),
          settings: settings,
        );
      
      case RouteNames.recordEdit:
        final noteId = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => RecordEditScreen(noteId: noteId),
          settings: settings,
        );
      
      case RouteNames.userMenu:
        return MaterialPageRoute(
          builder: (_) => const UserMenuScreen(),
          settings: settings,
        );
      
      case RouteNames.login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      
      case RouteNames.register:
        return MaterialPageRoute(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );
      
      case RouteNames.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );
      
      case RouteNames.search:
        return MaterialPageRoute(
          builder: (_) => const SearchScreen(),
          settings: settings,
        );
      
      case RouteNames.anniversaryEdit:
        final noteId = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => AnniversaryEditScreen(noteId: noteId),
          settings: settings,
        );
      
      case RouteNames.articleEdit:
        final noteId = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => ArticleEditScreen(noteId: noteId),
          settings: settings,
        );
      
      case RouteNames.profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
          settings: settings,
        );
      
      case RouteNames.trash:
        return MaterialPageRoute(
          builder: (_) => const TrashScreen(),
          settings: settings,
        );
      
      case RouteNames.appearanceSettings:
        return MaterialPageRoute(
          builder: (_) => const AppearanceSettingsScreen(),
          settings: settings,
        );
      
      case RouteNames.aiSettings:
        return MaterialPageRoute(
          builder: (_) => const AISettingsScreen(),
          settings: settings,
        );
      
      case RouteNames.dataSettings:
        return MaterialPageRoute(
          builder: (_) => const DataSettingsScreen(),
          settings: settings,
        );
      
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('页面未找到: ${settings.name}'),
            ),
          ),
        );
    }
  }
}

