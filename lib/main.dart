import 'package:flutter/material.dart';
import 'package:flutter_todo_app/data/db/app_database.dart';
import 'package:flutter_todo_app/data/db/task_repository.dart';
import 'package:flutter_todo_app/data/db/task_dao.dart';
import 'package:flutter_todo_app/controller/task_controller.dart';
import 'package:flutter_todo_app/controller/settings_controller.dart';
import 'package:flutter_todo_app/data/services/preferences_service.dart';
import 'package:flutter_todo_app/views/list_task.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'dart:io';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    databaseFactory = databaseFactoryFfi;
  }

  try {
    await AppDatabase().init();
  } catch (e) {
    if (kDebugMode) {
      print('Database initialization failed: $e');
    }
  }

  final repo = TaskRepository(TaskDao());
  final preferencesService = PreferencesService();

  final settingsController = SettingsController(preferencesService);
  await settingsController.loadSettings();

  runApp(MainApp(taskRepository: repo, settingsController: settingsController));
}

class MainApp extends StatelessWidget {
  final TaskRepository taskRepository;
  final SettingsController settingsController;

  const MainApp({
    super.key,
    required this.taskRepository,
    required this.settingsController,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskController(taskRepository)),
        ChangeNotifierProvider.value(value: settingsController),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settings, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Todo App',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.light,
              ),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            themeMode: settings.themeMode,
            home: const TaskView(),
          );
        },
      ),
    );
  }
}
