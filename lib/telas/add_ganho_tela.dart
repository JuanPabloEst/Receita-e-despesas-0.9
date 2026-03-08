import 'package:flutter/material.dart';
import 'package:flutter_gastosapp/modelos/ganhosmodelo.dart';
import '../main.dart'; 

class AddGanhoTela extends StatefulWidget {
  final DateTime dataInicial;
  final GanhosModelo? receitaExistente;

  const AddGanhoTela({super.key, required this.dataInicial, this.receitaExistente});

  @override
  State<AddGanhoTela> createState() => _AddGanhoTelaState();
}

class _AddGanhoTelaState extends State<AddGanhoTela> {
  final _nomeController = TextEditingController();
  final _tipoController = TextEditingController();
  final _valorController = TextEditingController();
  bool _isRecorrente = false;
  late DateTime _dataSelecionada; 

  @override
  void initState() {
    super.initState();
    if (widget.receitaExistente != null) {
      _nomeController.text = widget.receitaExistente!.name;
      _tipoController.text = widget.receitaExistente!.tipo;
      _valorController.text = widget.receitaExistente!.valor.toStringAsFixed(2);
      _isRecorrente = widget.receitaExistente!.isRecorrente;
      _dataSelecionada = widget.receitaExistente!.data;
    } else {
      _dataSelecionada = widget.dataInicial;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEng = isEnglish.value;
    bool isEditando = widget.receitaExistente != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEng ? (isEditando ? "Edit Income" : "Add Income") : (isEditando ? "Editar Receita" : "Adicionar Receita")),
        backgroundColor: Colors.blue, 
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _nomeController,
                decoration: InputDecoration(labelText: isEng ? "Income Name (e.g. Salary)" : "Nome da Receita (ex: Salário)"),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _tipoController,
                decoration: InputDecoration(labelText: isEng ? "Category (e.g. Fixed)" : "Tipo (ex: Fixo)"),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _valorController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: "Valor",
                  prefixText: "R\$ ",
                ),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: Text(isEng ? "Is this recurring?" : "Esta receita é recorrente?"),
                value: _isRecorrente,
                onChanged: (bool valor) {
                  setState(() {
                    _isRecorrente = valor;
                  });
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(isEng ? "Date" : "Data da Receita"),
                subtitle: Text("${_dataSelecionada.day}/${_dataSelecionada.month}/${_dataSelecionada.year}"),
                trailing: const Icon(Icons.edit),
                onTap: () async {
                  final dataEscolhida = await showDatePicker(
                    context: context,
                    initialDate: _dataSelecionada,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (dataEscolhida != null) {
                    setState(() {
                      _dataSelecionada = dataEscolhida;
                    });
                  }
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  double valorDigitado = double.tryParse(_valorController.text.replaceAll(',', '.')) ?? 0.0;

                  final novaReceita = GanhosModelo(
                    id: widget.receitaExistente?.id ?? DateTime.now().toString(),
                    name: _nomeController.text,
                    tipo: _tipoController.text,
                    valor: valorDigitado,
                    isRecorrente: _isRecorrente,
                    data: _dataSelecionada, 
                  );
                  
                  Navigator.pop(context, novaReceita);
                },
                child: Text(isEng ? "Save Income" : "Salvar Receita"),
              )
            ],
          ),
        ),
      ),
    );
  }
}