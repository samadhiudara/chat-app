import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'blocs/chats/chat_event.dart';
import 'blocs/chats/chat_bloc.dart';
import 'pages/home_page.dart';
import 'repositories/chat_repository.dart';

class ThemeController {
  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);
  static void toggle() {
    themeMode.value = themeMode.value == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = ChatRepository();

    return RepositoryProvider.value(
      value: repo,
      child: BlocProvider(
        create: (_) => ChatBloc(repository: repo)..add(LoadChat()),
        child: ValueListenableBuilder<ThemeMode>(
          valueListenable: ThemeController.themeMode,
          builder: (_, mode, __) {
            return MaterialApp(
              title: 'ConversePro',
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
              ),
              darkTheme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.dark),
              ),
              themeMode: mode,
              home: const HomePage(),
            );
          },
        ),
      ),
    );
  }
}