import 'package:flutter/material.dart';
import 'package:flutter_gastosapp/modelos/gastosmodelo.dart';
import '../main.dart'; 

class AddGastoTela extends StatefulWidget {
  final DateTime dataInicial; 
  final GastosModelo? despesaExistente; 

  const AddGastoTela({super.key, required this.dataInicial, this.despesaExistente});

  @override
  State<AddGastoTela> createState() => _AddGastoTelaState();
}

class _AddGastoTelaState extends State<AddGastoTela> {
  final _nomeController = TextEditingController();
  final _tipoController = TextEditingController();
  final _valorController = TextEditingController();
  bool _isRecorrente = false;
  bool _isPago = false; // Controle do novo botão "Já está pago?"
  late DateTime _dataSelecionada; 

  @override
  void initState() {
    super.initState();
    if (widget.despesaExistente != null) {
      _nomeController.text = widget.despesaExistente!.name;
      _tipoController.text = widget.despesaExistente!.tipo;
      _valorController.text = widget.despesaExistente!.valor.toStringAsFixed(2);
      _isRecorrente = widget.despesaExistente!.isRecorrente;
      _dataSelecionada = widget.despesaExistente!.data;
      // Lê se já estava pago no mês que estamos olhando
      _isPago = widget.despesaExistente!.isPagoNoMes(widget.dataInicial);
    } else {
      _dataSelecionada = widget.dataInicial;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEng = isEnglish.value; 
    bool isEditando = widget.despesaExistente != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEng ? (isEditando ? "Edit Expense" : "Add Expense") : (isEditando ? "Editar Despesa" : "Adicionar Despesa")),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView( 
          child: Column(
            children: [
              TextField(
                controller: _nomeController,
                decoration: InputDecoration(labelText: isEng ? "Expense Name (e.g. Energy Bill)" : "Nome da Despesa (ex: Conta de Luz)"),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _tipoController,
                decoration: InputDecoration(labelText: isEng ? "Category (e.g. Utilities)" : "Tipo (ex: Energia)"),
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
                title: Text(isEng ? "Is this recurring?" : "Este valor é recorrente?"),
                value: _isRecorrente,
                onChanged: (bool valor) {
                  setState(() {
                    _isRecorrente = valor;
                  });
                },
              ),
              // --- NOVO BOTÃO: JÁ ESTÁ PAGO? ---
              const Divider(),
              SwitchListTile(
                title: Text(isEng ? "Already paid?" : "Já está pago?"),
                value: _isPago,
                activeColor: Colors.green, // Cor verde para indicar pagamento
                onChanged: (bool valor) {
                  setState(() {
                    _isPago = valor;
                  });
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(isEng ? "Date" : "Data da Despesa"),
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

                  final novaDespesa = GastosModelo(
                    id: widget.despesaExistente?.id ?? DateTime.now().toString(),
                    name: _nomeController.text,
                    tipo: _tipoController.text,
                    valor: valorDigitado,
                    isRecorrente: _isRecorrente,
                    data: _dataSelecionada, 
                    // Preserva os meses que já foram pagos anteriormente
                    mesesPagos: widget.despesaExistente?.mesesPagos,
                  );
                  
                  // Aplica a escolha do switch (pago/não pago) para o mês que o usuário está visualizando
                  novaDespesa.alternarPagamentoNoMes(widget.dataInicial, _isPago);

                  Navigator.pop(context, novaDespesa);
                },
                child: Text(isEng ? "Save Expense" : "Salvar Despesa"),
              )
            ],
          ),
        ),
      ),
    );
  }
}