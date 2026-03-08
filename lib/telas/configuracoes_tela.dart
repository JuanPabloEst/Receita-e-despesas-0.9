import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart'; // Importa as variáveis globais que criamos

class ConfiguracoesTela extends StatelessWidget {
  const ConfiguracoesTela({super.key});

  @override
  Widget build(BuildContext context) {
   
    return ValueListenableBuilder<bool>(
      valueListenable: isEnglish,
      builder: (context, isEng, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(isEng ? "Settings" : "Configurações"),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // --- TEMA ESCURO ---
                ValueListenableBuilder<bool>(
                  valueListenable: isDarkMode,
                  builder: (context, isDark, _) {
                    return SwitchListTile(
                      // Agora o texto do tema também traduz na hora
                      title: Text(isEng ? "Dark Theme" : "Tema Escuro"), 
                      secondary: const Icon(Icons.dark_mode),
                      value: isDark,
                      onChanged: (valor) {
                        isDarkMode.value = valor; 
                      },
                    );
                  }
                ),
                const Divider(),

              
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(isEng ? "Language" : "Idioma"),
                  subtitle: Text(isEng ? "English" : "Português BR"), 
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    _mostrarDialogoIdioma(context);
                  },
                ),
                const Divider(),
                const SizedBox(height: 32),

                // --- BOTÃO DE SAIR ---
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.exit_to_app, color: Colors.white),
                    label: Text(
                      isEng ? "Exit Application" : "Sair da Aplicação",
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () {
                      SystemNavigator.pop(); 
                    },
                  ),
                )
              ],
            ),
          ),
        );
      }
    );
  }

  // --- FUNÇÃO QUE CRIA A CAIXA DE DIÁLOGO DE IDIOMA ---
  void _mostrarDialogoIdioma(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return ValueListenableBuilder<bool>(
          valueListenable: isEnglish,
          builder: (context, isEng, _) {
            return AlertDialog(
              title: Text(isEng ? "Select Language" : "Selecione o Idioma"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text("Português BR"),
                    trailing: !isEng ? const Icon(Icons.check, color: Colors.green) : null,
                    onTap: () {
                      isEnglish.value = false; 
                      Navigator.pop(dialogContext);
                    },
                  ),
                  ListTile(
                    title: const Text("English"),
                    trailing: isEng ? const Icon(Icons.check, color: Colors.green) : null,
                    onTap: () {
                      isEnglish.value = true; 
                      Navigator.pop(dialogContext); 
                    },
                  ),
                ],
              ),
            );
          }
        );
      }
    );
  }
}