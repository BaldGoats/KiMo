import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kimo2/core/theme/app_theme.dart';
import 'package:kimo2/presentation/routes/app_router.dart';
import 'package:kimo2/domain/providers/note_provider.dart';
import 'package:kimo2/domain/providers/space_provider.dart';
import 'package:kimo2/domain/providers/user_provider.dart';
import 'package:kimo2/domain/providers/settings_provider.dart';
import 'package:kimo2/data/datasources/local/local_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化数据库
  await LocalDatabase.init();
  
  // 添加全局错误处理
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter错误: ${details.exception}');
  };
  
  runApp(const KiMoApp());
}

class KiMoApp extends StatelessWidget {
  const KiMoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final provider = NoteProvider();
            // 延迟加载笔记，避免阻塞UI
            WidgetsBinding.instance.addPostFrameCallback((_) {
              provider.loadNotes();
            });
            return provider;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final provider = SpaceProvider();
            // 延迟加载空间，避免阻塞UI
            WidgetsBinding.instance.addPostFrameCallback((_) {
              provider.loadSpaces();
            });
            return provider;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final provider = UserProvider();
            // 延迟初始化，避免阻塞UI
            WidgetsBinding.instance.addPostFrameCallback((_) {
              provider.init();
            });
            return provider;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final provider = SettingsProvider();
            // 延迟初始化，避免阻塞UI
            WidgetsBinding.instance.addPostFrameCallback((_) {
              provider.init();
            });
            return provider;
          },
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, _) {
          final settings = settingsProvider.settings;
          return MaterialApp(
            title: 'KiMo',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getThemeByMode(settings.themeMode, atmosphere: settings.atmosphere),
            darkTheme: AppTheme.getDarkTheme(atmosphere: settings.atmosphere),
            themeMode: AppTheme.getThemeMode(settings.themeMode),
            onGenerateRoute: AppRouter.generateRoute,
            initialRoute: '/',
          );
        },
      ),
    );
  }
}
