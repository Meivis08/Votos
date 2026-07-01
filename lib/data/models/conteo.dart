class Conteo {
  final String? idConteo;
  final String mesa;
  final String distrito;
  final String usuario;
  final String fechaHora;
  final int votosA;
  final int votosB;
  final int votosC;
  final int blancos;
  final int nulos;
  final int total;

  Conteo({
    this.idConteo,
    required this.mesa,
    required this.distrito,
    required this.usuario,
    required this.fechaHora,
    required this.votosA,
    required this.votosB,
    required this.votosC,
    required this.blancos,
    required this.nulos,
    required this.total,
  });

  Map<String, dynamic> toJson() => {
        'mesa': mesa,
        'distrito': distrito,
        'usuario': usuario,
        'fechaHora': fechaHora,
        'votosA': votosA,
        'votosB': votosB,
        'votosC': votosC,
        'blancos': blancos,
        'nulos': nulos,
        'total': total,
      };

  factory Conteo.fromJson(String id, Map<String, dynamic> json) => Conteo(
        idConteo: id,
        mesa: json['mesa'] ?? '',
        distrito: json['distrito'] ?? '',
        usuario: json['usuario'] ?? '',
        fechaHora: json['fechaHora'] ?? '',
        votosA: json['votosA'] ?? 0,
        votosB: json['votosB'] ?? 0,
        votosC: json['votosC'] ?? 0,
        blancos: json['blancos'] ?? 0,
        nulos: json['nulos'] ?? 0,
        total: json['total'] ?? 0,
      );

  Conteo copyWith({
    String? mesa,
    String? distrito,
    int? votosA,
    int? votosB,
    int? votosC,
    int? blancos,
    int? nulos,
    int? total,
  }) =>
      Conteo(
        idConteo: idConteo,
        mesa: mesa ?? this.mesa,
        distrito: distrito ?? this.distrito,
        usuario: usuario,
        fechaHora: fechaHora,
        votosA: votosA ?? this.votosA,
        votosB: votosB ?? this.votosB,
        votosC: votosC ?? this.votosC,
        blancos: blancos ?? this.blancos,
        nulos: nulos ?? this.nulos,
        total: total ?? this.total,
      );
}
