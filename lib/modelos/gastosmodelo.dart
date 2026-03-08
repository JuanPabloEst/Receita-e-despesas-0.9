class GastosModelo {
  String id; 
  String name;
  String tipo;
  double valor;
  bool isRecorrente;
  DateTime data;
  List<String> mesesPagos; // Nova lista para guardar o histórico de pagamentos

  GastosModelo({
    required this.id,
    required this.name,
    required this.tipo,
    required this.valor,
    required this.data,
    this.isRecorrente = false,
    List<String>? mesesPagos,
  }) : mesesPagos = mesesPagos ?? []; // Se não passar nada, inicia a lista vazia

  // Retorna a "chave" do mês (ex: 2026-3 para Março de 2026)
  String _chaveMes(DateTime mes) => "${mes.year}-${mes.month}";

  // Verifica se a conta está paga no mês informado
  bool isPagoNoMes(DateTime mes) {
    return mesesPagos.contains(_chaveMes(mes));
  }

  // Marca ou desmarca a conta como paga no mês informado
  void alternarPagamentoNoMes(DateTime mes, bool pago) {
    String chave = _chaveMes(mes);
    if (pago && !mesesPagos.contains(chave)) {
      mesesPagos.add(chave); // Adiciona na lista de pagos
    } else if (!pago) {
      mesesPagos.remove(chave); // Remove da lista de pagos
    }
  }
}