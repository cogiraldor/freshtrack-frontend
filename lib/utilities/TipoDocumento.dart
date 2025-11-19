class TipoDocumento {
  final int id;
  final String nombre;

  TipoDocumento({required this.id, required this.nombre});

  factory TipoDocumento.fromJson(Map<String, dynamic> json) =>
      TipoDocumento(id: json['id'], nombre: json['nombre']);
}
