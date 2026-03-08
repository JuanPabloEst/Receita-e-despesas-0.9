import 'package:flutter/material.dart';
import 'package:flutter_gastosapp/telas/newtelas.dart';


final ValueNotifier<bool> isDarkMode = ValueNotifier(false);
final ValueNotifier<bool> isEnglish = ValueNotifier(false);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    
    return ValueListenableBuilder<bool>(
      valueListenable: isDarkMode,
      builder: (context, isDark, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: isEnglish,
          builder: (context, isEng, _) {
            return MaterialApp(
              
              themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
              theme: ThemeData.light(),
              darkTheme: ThemeData.dark(),
              
              home: const NewTelas(),
            );
          }
        );
      }
    );
  }
}