class GanhosModelo {
  String id; 
  String name; 
  String tipo; 
  double valor; 
  bool isRecorrente; // Atualizado
  DateTime data; 

  GanhosModelo({
    required this.id,
    required this.name,
    required this.tipo,
    required this.valor,
    required this.data, 
    this.isRecorrente = false,
  });
}