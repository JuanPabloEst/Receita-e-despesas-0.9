class GastosModelo {
  String id; 
  String name;
  String tipo;
  double valor;
  bool isRecorrente;
  DateTime data;
  List<String> mesesPagos;

  GastosModelo({
    required this.id,
    required this.name,
    required this.tipo,
    required this.valor,
    required this.data,
    this.isRecorrente = false,
    List<String>? mesesPagos,
  }) : mesesPagos = mesesPagos ?? []; 

  String _chaveMes(DateTime mes) => "${mes.year}-${mes.month}";

  bool isPagoNoMes(DateTime mes) {
    return mesesPagos.contains(_chaveMes(mes));
  }

  void alternarPagamentoNoMes(DateTime mes, bool pago) {
    String chave = _chaveMes(mes);
    if (pago && !mesesPagos.contains(chave)) {
      mesesPagos.add(chave); 
    } else if (!pago) {
      mesesPagos.remove(chave); 
    }
  }
}