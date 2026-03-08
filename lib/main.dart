import 'package:flutter/material.dart';
import 'package:flutter_gastosapp/telas/newtelas.dart';

// Variáveis globais para controlar o estado no app inteiro
final ValueNotifier<bool> isDarkMode = ValueNotifier(false);
final ValueNotifier<bool> isEnglish = ValueNotifier(false);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder escuta a variável e refaz o app quando ela muda
    return ValueListenableBuilder<bool>(
      valueListenable: isDarkMode,
      builder: (context, isDark, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: isEnglish,
          builder: (context, isEng, _) {
            return MaterialApp(
              debugShowCheckedModeBanner: false, // Tira a faixa de debug se quiser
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