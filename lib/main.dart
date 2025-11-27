import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:jotter/theme.dart';
import 'package:jotter/services/note_service.dart';
import 'package:jotter/services/folder_service.dart';
import 'package:jotter/services/theme_service.dart';
import 'package:jotter/screens/home_screen.dart';
import 'package:jotter/screens/note_editor_screen.dart';
import 'package:jotter/screens/folder_screen.dart';
import 'package:jotter/screens/folder_editor_screen.dart';
import 'package:jotter/screens/settings_screen.dart';
import 'package:jotter/screens/splash_screen.dart';
import 'package:jotter/models/note.dart';
import 'package:jotter/models/folder.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NoteService()..initialize()),
        ChangeNotifierProvider(create: (_) => FolderService()..initialize()),
        ChangeNotifierProvider(create: (_) => ThemeService()..initialize()),
      ],
      child: Builder(
        builder: (context) => MaterialApp.router(
          title: 'Jotter',
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: context.watch<ThemeService>().themeMode,
          routerConfig: GoRouter(
            initialLocation: '/splash',
            routes: [
              GoRoute(
                path: '/splash',
                name: 'splash',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: SplashScreen(),
                ),
              ),
            GoRoute(
              path: '/',
              name: 'home',
              pageBuilder: (context, state) => NoTransitionPage(
                child: const HomeScreen(),
              ),
            ),
            GoRoute(
              path: '/note-editor',
              name: 'note-editor',
              pageBuilder: (context, state) {
                final note = state.extra as Note?;
                return MaterialPage(
                  child: NoteEditorScreen(note: note),
                );
              },
            ),
            GoRoute(
              path: '/folder/:id',
              name: 'folder',
              pageBuilder: (context, state) {
                final id = state.pathParameters['id']!;
                return MaterialPage(
                  child: FolderScreen(folderId: id),
                );
              },
            ),
            GoRoute(
              path: '/folder-editor',
              name: 'folder-editor',
              pageBuilder: (context, state) {
                final folder = state.extra as Folder?;
                return MaterialPage(
                  child: FolderEditorScreen(folder: folder),
                );
              },
            ),
            GoRoute(
              path: '/settings',
              name: 'settings',
              pageBuilder: (context, state) => MaterialPage(
                child: const SettingsScreen(),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
