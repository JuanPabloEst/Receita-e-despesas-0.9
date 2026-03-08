import 'package:flutter/material.dart';
import 'package:flutter_gastosapp/modelos/gastosmodelo.dart';
import 'package:flutter_gastosapp/modelos/ganhosmodelo.dart';
import 'package:flutter_gastosapp/telas/add_gasto_tela.dart';
import 'package:flutter_gastosapp/telas/add_ganho_tela.dart';
import 'package:flutter_gastosapp/telas/configuracoes_tela.dart';
import '../main.dart'; 

import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class NewTelas extends StatefulWidget {
  const NewTelas({super.key});

  @override
  State<NewTelas> createState() => _NewTelasState();
}

class _NewTelasState extends State<NewTelas> {
  List<GastosModelo> listaDeGastos = [];
  List<GanhosModelo> listaDeGanhos = [];
  bool isModoComparacao = false;
  
  DateTime _mesAtual = DateTime.now(); 
  
  DateTime _mesComp1 = DateTime(DateTime.now().year, DateTime.now().month - 1, 1);
  DateTime _mesComp2 = DateTime.now();

  String obterNomeMes(int mes, bool isEng) {
    const mesesPt = ['', 'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho', 'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'];
    const mesesEn = ['', 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return isEng ? mesesEn[mes] : mesesPt[mes];
  }

  bool _deveAparecerNoMes(DateTime dataItem, bool isRecorrente) {
    return _deveAparecerNoMesEspecifico(dataItem, isRecorrente, _mesAtual);
  }

  bool _deveAparecerNoMesEspecifico(DateTime dataItem, bool isRecorrente, DateTime mesReferencia) {
    int valorMesItem = dataItem.year * 12 + dataItem.month;
    int valorMesRef = mesReferencia.year * 12 + mesReferencia.month;

    if (isRecorrente) {
      return valorMesRef >= valorMesItem;
    } else {
      return valorMesRef == valorMesItem;
    }
  }

  void _mostrarSeletorDeMesAno(BuildContext context, bool isEng) {
    int anoTemporario = _mesAtual.year;
    
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder( 
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    onPressed: () => setDialogState(() => anoTemporario--),
                  ),
                  Text("$anoTemporario", style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios),
                    onPressed: () => setDialogState(() => anoTemporario++),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: 12,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, 
                    childAspectRatio: 1.5,
                  ),
                  itemBuilder: (context, index) {
                    return TextButton(
                      onPressed: () {
                        setState(() {
                          _mesAtual = DateTime(anoTemporario, index + 1, 1);
                        });
                        Navigator.pop(dialogContext); 
                      },
                      child: Text(
                        obterNomeMes(index + 1, isEng).substring(0, 3), 
                        style: TextStyle(
                          fontWeight: (_mesAtual.month == index + 1 && _mesAtual.year == anoTemporario) 
                            ? FontWeight.bold : FontWeight.normal,
                          color: (_mesAtual.month == index + 1 && _mesAtual.year == anoTemporario) 
                            ? Colors.blue : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isModoComparacao) {
      return _buildTelaComparacao();
    }

    bool isEng = isEnglish.value;

    final gastosDoMes = listaDeGastos.where((g) => _deveAparecerNoMes(g.data, g.isRecorrente)).toList();
    final ganhosDoMes = listaDeGanhos.where((g) => _deveAparecerNoMes(g.data, g.isRecorrente)).toList();

    // A MÁGICA ACONTECE AQUI: Verificamos se está pago NO MÊS ATUAL
    final contasAPagar = gastosDoMes.where((g) => !g.isPagoNoMes(_mesAtual)).toList();
    final contasPagas = gastosDoMes.where((g) => g.isPagoNoMes(_mesAtual)).toList();

    final double totalAPagar = contasAPagar.fold(0, (soma, item) => soma + item.valor);
    final double totalPago = contasPagas.fold(0, (soma, item) => soma + item.valor);
    final double totalGanhos = ganhosDoMes.fold(0, (soma, item) => soma + item.valor);
    
    final double totalGastos = totalAPagar + totalPago;
    final double saldoDoMes = totalGanhos - totalGastos;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEng ? "Expense Management" : "Gestão Financeira"),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: isEng ? "Month Comparison" : "Comparação de Meses",
            onPressed: () {
              setState(() {
                isModoComparacao = true;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: isEng ? "Settings" : "Configurações",
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ConfiguracoesTela()));
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarOpcoesAdicionar(context),
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios),
                  onPressed: () {
                    setState(() {
                      _mesAtual = DateTime(_mesAtual.year, _mesAtual.month - 1);
                    });
                  },
                ),
                TextButton(
                  onPressed: () => _mostrarSeletorDeMesAno(context, isEng),
                  child: Row(
                    children: [
                      Text(
                        "${obterNomeMes(_mesAtual.month, isEng)} ${_mesAtual.year}",
                        style: TextStyle(
                          fontSize: 20, 
                          fontWeight: FontWeight.bold,
                          color: isDarkMode.value ? Colors.white : Colors.black, 
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down), 
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios),
                  onPressed: () {
                    setState(() {
                      _mesAtual = DateTime(_mesAtual.year, _mesAtual.month + 1);
                    });
                  },
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 16),

            Text(
              isEng ? "Monthly Income" : "Receitas Mensais",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue),
            ),
            if (ganhosDoMes.isEmpty) 
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(isEng ? "No income recorded for this month." : "Nenhuma receita registrada neste mês."),
              ),
            ...ganhosDoMes.map((ganho) => ListTile(
              title: Text(ganho.name),
              subtitle: Text("${ganho.tipo} ${ganho.isRecorrente ? (isEng ? '(Recurring)' : '(Recorrente)') : ''}\nR\$ ${ganho.valor.toStringAsFixed(2)}"),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _navegarParaAdicionarOuEditarReceita(context, receita: ganho),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        listaDeGanhos.removeWhere((g) => g.id == ganho.id);
                      });
                    },
                  ),
                ],
              ),
            )),
            
            Align(
              alignment: Alignment.centerRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    isEng ? "Total Income: R\$ ${totalGanhos.toStringAsFixed(2)}" : "Total de Receitas: R\$ ${totalGanhos.toStringAsFixed(2)}", 
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                  ),
                  Text(
                    isEng ? "Total Expenses: R\$ ${totalGastos.toStringAsFixed(2)}" : "Total de Despesas: R\$ ${totalGastos.toStringAsFixed(2)}", 
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.red) 
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isEng ? "Month Balance: R\$ ${saldoDoMes.toStringAsFixed(2)}" : "Saldo do Mês: R\$ ${saldoDoMes.toStringAsFixed(2)}", 
                    style: TextStyle(
                      fontWeight: FontWeight.bold, 
                      fontSize: 18,
                      color: saldoDoMes >= 0 ? Colors.green : Colors.red, 
                    )
                  ),
                ],
              ),
            ),
            const Divider(thickness: 2),
            const SizedBox(height: 16),

            Text(
              isEng ? "Monthly Expenses" : "Despesas Mensais",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            
            Text(isEng ? "Bills to pay" : "Contas a pagar", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
            if (contasAPagar.isEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(isEng ? "No pending bills." : "Nenhuma despesa pendente."),
              ),
            ...contasAPagar.map((gasto) => _construirItemDespesa(gasto)),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
                child: Text(
                  isEng ? "Total to Pay: R\$ ${totalAPagar.toStringAsFixed(2)}" : "Total a Pagar: R\$ ${totalAPagar.toStringAsFixed(2)}", 
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)
                ),
              ),
            ),

            const Divider(),

            Text(isEng ? "Paid Bills" : "Contas Pagas", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
            if (contasPagas.isEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(isEng ? "No paid bills yet." : "Nenhuma conta paga ainda."),
              ),
            ...contasPagas.map((gasto) => _construirItemDespesa(gasto)),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  isEng ? "Total Paid: R\$ ${totalPago.toStringAsFixed(2)}" : "Total Pago: R\$ ${totalPago.toStringAsFixed(2)}", 
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirItemDespesa(GastosModelo gasto) {
    bool isEng = isEnglish.value;
    return CheckboxListTile(
      title: Text(gasto.name),
      subtitle: Text("${gasto.tipo} ${gasto.isRecorrente ? (isEng ? '(Recurring)' : '(Recorrente)') : ''} - R\$ ${gasto.valor.toStringAsFixed(2)}\n${isEng ? 'Since' : 'Desde'}: ${gasto.data.day}/${gasto.data.month}/${gasto.data.year}"),
      // Lê o status baseado no mês atual
      value: gasto.isPagoNoMes(_mesAtual),
      onChanged: (bool? valor) {
        setState(() {
          // Salva o status de pago SOMENTE para o mês atual
          gasto.alternarPagamentoNoMes(_mesAtual, valor ?? false);
        });
      },
      controlAffinity: ListTileControlAffinity.leading,
      secondary: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.blue),
            onPressed: () => _navegarParaAdicionarOuEditarDespesa(context, despesa: gasto),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              setState(() {
                listaDeGastos.removeWhere((g) => g.id == gasto.id);
              });
            },
          ),
        ],
      ),
    );
  }

  void _mostrarOpcoesAdicionar(BuildContext context) {
    bool isEng = isEnglish.value;
    
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(
            isEng ? "What do you want to add?" : "O que deseja adicionar?", 
            textAlign: TextAlign.center,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), 
          content: Column(
            mainAxisSize: MainAxisSize.min, 
            children: [
              ListTile(
                leading: const Icon(Icons.money_off, color: Colors.red, size: 32),
                title: Text(isEng ? "Add Expense" : "Adicionar Despesa", style: const TextStyle(fontSize: 18)),
                onTap: () {
                  Navigator.pop(dialogContext);
                  _navegarParaAdicionarOuEditarDespesa(context);
                },
              ),
              const Divider(), 
              ListTile(
                leading: const Icon(Icons.attach_money, color: Colors.green, size: 32),
                title: Text(isEng ? "Add Income" : "Adicionar Receita", style: const TextStyle(fontSize: 18)),
                onTap: () {
                  Navigator.pop(dialogContext);
                  _navegarParaAdicionarOuEditarReceita(context);
                },
              ),
            ],
          ),
        );
      }
    );
  }

  Future<void> _navegarParaAdicionarOuEditarDespesa(BuildContext context, {GastosModelo? despesa}) async {
    final despesaRetornada = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddGastoTela(dataInicial: _mesAtual, despesaExistente: despesa)), 
    );

    if (despesaRetornada != null && despesaRetornada is GastosModelo) {
      setState(() {
        if (despesa != null) {
          int index = listaDeGastos.indexWhere((g) => g.id == despesa.id);
          if (index != -1) listaDeGastos[index] = despesaRetornada;
        } else {
          listaDeGastos.add(despesaRetornada);
        }
      });
    }
  }

  Future<void> _navegarParaAdicionarOuEditarReceita(BuildContext context, {GanhosModelo? receita}) async {
    final receitaRetornada = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddGanhoTela(dataInicial: _mesAtual, receitaExistente: receita)),
    );

    if (receitaRetornada != null && receitaRetornada is GanhosModelo) {
      setState(() {
        if (receita != null) {
          int index = listaDeGanhos.indexWhere((g) => g.id == receita.id);
          if (index != -1) listaDeGanhos[index] = receitaRetornada;
        } else {
          listaDeGanhos.add(receitaRetornada);
        }
      });
    }
  }

  void _mostrarSeletorParaComparacao(BuildContext context, bool isEng, bool isMes1) {
    int anoTemporario = isMes1 ? _mesComp1.year : _mesComp2.year;
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder( 
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    onPressed: () => setDialogState(() => anoTemporario--),
                  ),
                  Text("$anoTemporario", style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios),
                    onPressed: () => setDialogState(() => anoTemporario++),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: 12,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, 
                    childAspectRatio: 1.5,
                  ),
                  itemBuilder: (context, index) {
                    return TextButton(
                      onPressed: () {
                        setState(() {
                          if (isMes1) {
                            _mesComp1 = DateTime(anoTemporario, index + 1, 1);
                          } else {
                            _mesComp2 = DateTime(anoTemporario, index + 1, 1);
                          }
                        });
                        Navigator.pop(dialogContext); 
                      },
                      child: Text(
                        obterNomeMes(index + 1, isEng).substring(0, 3), 
                      ),
                    );
                  },
                ),
              ),
            );
          }
        );
      }
    );
  }

  Future<void> _gerarECompartilharPDF(bool isEng) async {
    final ganhosMes1 = listaDeGanhos.where((g) => _deveAparecerNoMesEspecifico(g.data, g.isRecorrente, _mesComp1)).fold(0.0, (s, g) => s + g.valor);
    final gastosMes1 = listaDeGastos.where((g) => _deveAparecerNoMesEspecifico(g.data, g.isRecorrente, _mesComp1)).fold(0.0, (s, g) => s + g.valor);
    final saldoMes1 = ganhosMes1 - gastosMes1;

    final ganhosMes2 = listaDeGanhos.where((g) => _deveAparecerNoMesEspecifico(g.data, g.isRecorrente, _mesComp2)).fold(0.0, (s, g) => s + g.valor);
    final gastosMes2 = listaDeGastos.where((g) => _deveAparecerNoMesEspecifico(g.data, g.isRecorrente, _mesComp2)).fold(0.0, (s, g) => s + g.valor);
    final saldoMes2 = ganhosMes2 - gastosMes2;

    // Para o PDF, Contas Acumuladas = Contas que não foram pagas no mês real atual
    final mesRealAtual = DateTime.now();
    final contasAcumuladas = listaDeGastos.where((g) => _deveAparecerNoMesEspecifico(g.data, g.isRecorrente, mesRealAtual) && !g.isPagoNoMes(mesRealAtual)).toList();
    final double totalAcumulado = contasAcumuladas.fold(0.0, (s, g) => s + g.valor);

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(isEng ? "Financial Report" : "Relatorio Financeiro", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              
              pw.Text(isEng ? "Month 1:" : "Mes de Referencia 1:", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Text(isEng ? "Income: R\$ ${ganhosMes1.toStringAsFixed(2)}" : "Receitas: R\$ ${ganhosMes1.toStringAsFixed(2)}"),
              pw.Text(isEng ? "Expenses: R\$ ${gastosMes1.toStringAsFixed(2)}" : "Despesas: R\$ ${gastosMes1.toStringAsFixed(2)}"),
              pw.Text("Saldo: R\$ ${saldoMes1.toStringAsFixed(2)}"),
              
              pw.SizedBox(height: 20),
              
              pw.Text(isEng ? "Month 2:" : "Mes de Referencia 2:", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Text(isEng ? "Income: R\$ ${ganhosMes2.toStringAsFixed(2)}" : "Receitas: R\$ ${ganhosMes2.toStringAsFixed(2)}"),
              pw.Text(isEng ? "Expenses: R\$ ${gastosMes2.toStringAsFixed(2)}" : "Despesas: R\$ ${gastosMes2.toStringAsFixed(2)}"),
              pw.Text("Saldo: R\$ ${saldoMes2.toStringAsFixed(2)}"),
              
              pw.SizedBox(height: 20),
              
              pw.Text(isEng ? "Accumulated Unpaid Bills:" : "Contas Acumuladas (Nao Pagas):", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Text("Total pendente global: R\$ ${totalAcumulado.toStringAsFixed(2)}"),
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(bytes: await pdf.save(), filename: 'relatorio_comparacao.pdf');
  }

  Widget _buildTelaComparacao() {
    bool isEng = isEnglish.value;

    final ganhosMes1 = listaDeGanhos.where((g) => _deveAparecerNoMesEspecifico(g.data, g.isRecorrente, _mesComp1)).fold(0.0, (s, g) => s + g.valor);
    final gastosMes1 = listaDeGastos.where((g) => _deveAparecerNoMesEspecifico(g.data, g.isRecorrente, _mesComp1)).fold(0.0, (s, g) => s + g.valor);
    final saldoMes1 = ganhosMes1 - gastosMes1;

    final ganhosMes2 = listaDeGanhos.where((g) => _deveAparecerNoMesEspecifico(g.data, g.isRecorrente, _mesComp2)).fold(0.0, (s, g) => s + g.valor);
    final gastosMes2 = listaDeGastos.where((g) => _deveAparecerNoMesEspecifico(g.data, g.isRecorrente, _mesComp2)).fold(0.0, (s, g) => s + g.valor);
    final saldoMes2 = ganhosMes2 - gastosMes2;

    // Contas acumuladas checam com base no mês real em que estamos
    final mesRealAtual = DateTime.now();
    final contasAcumuladas = listaDeGastos.where((g) => _deveAparecerNoMesEspecifico(g.data, g.isRecorrente, mesRealAtual) && !g.isPagoNoMes(mesRealAtual)).toList();
    final double totalAcumulado = contasAcumuladas.fold(0.0, (s, g) => s + g.valor);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEng ? "Reports" : "Relatórios"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            setState(() {
              isModoComparacao = false;
            });
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: isEng ? "Export PDF" : "Exportar PDF",
            onPressed: () {
              _gerarECompartilharPDF(isEng);
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_month),
                    label: Text("${obterNomeMes(_mesComp1.month, isEng).substring(0,3)} ${_mesComp1.year}"),
                    onPressed: () => _mostrarSeletorParaComparacao(context, isEng, true),
                  ),
                  const Text("VS", style: TextStyle(fontWeight: FontWeight.bold)),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_month),
                    label: Text("${obterNomeMes(_mesComp2.month, isEng).substring(0,3)} ${_mesComp2.year}"),
                    onPressed: () => _mostrarSeletorParaComparacao(context, isEng, false),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(child: _buildComparisonCard(isEng ? "Income" : "Receitas", ganhosMes1, ganhosMes2, Colors.blue)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildComparisonCard(isEng ? "Expenses" : "Despesas", gastosMes1, gastosMes2, Colors.red)),
                ],
              ),
              const SizedBox(height: 16),
              
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(isEng ? "Balance / Remaining" : "Saldo / Sobras", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              Text(obterNomeMes(_mesComp1.month, isEng), style: const TextStyle(color: Colors.grey)),
                              Text("R\$ ${saldoMes1.toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: saldoMes1 >= 0 ? Colors.green : Colors.red)),
                            ],
                          ),
                          const Icon(Icons.compare_arrows, color: Colors.grey),
                          Column(
                            children: [
                              Text(obterNomeMes(_mesComp2.month, isEng), style: const TextStyle(color: Colors.grey)),
                              Text("R\$ ${saldoMes2.toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: saldoMes2 >= 0 ? Colors.green : Colors.red)),
                            ],
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              Text(
                isEng ? "Accumulated Unpaid Bills" : "Contas Acumuladas (Não Pagas)",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.orange)
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEng 
                        ? "You have ${contasAcumuladas.length} unpaid bill(s) accumulating."
                        : "Você possui ${contasAcumuladas.length} conta(s) pendente(s) acumulando.",
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Total: R\$ ${totalAcumulado.toStringAsFixed(2)}",
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComparisonCard(String titulo, double val1, double val2, Color cor) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(titulo, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: cor)),
            const Divider(),
            Text("R\$ ${val1.toStringAsFixed(2)}", style: const TextStyle(fontSize: 14)),
            const Icon(Icons.arrow_downward, size: 16, color: Colors.grey),
            Text("R\$ ${val2.toStringAsFixed(2)}", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}