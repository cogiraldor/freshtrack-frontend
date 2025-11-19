class TipoAlimento {
  final int id;
  final String nombre;

  TipoAlimento({required this.id, required this.nombre});

  factory TipoAlimento.fromJson(Map<String, dynamic> json) =>
      TipoAlimento(id: json['id'], nombre: json['nombre']);
}
