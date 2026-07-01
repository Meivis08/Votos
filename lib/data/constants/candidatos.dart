class Candidato {
  final String codigo;
  final String nombreLista;
  final int colorValue;
  const Candidato(this.codigo, this.nombreLista, this.colorValue);
}

const List<Candidato> candidatos = [
  Candidato('votosA', 'Lista 1 - Movimiento Ciudad Nueva', 0xFF3A5A7C),
  Candidato('votosB', 'Lista 2 - Alianza Vecinal Unidos', 0xFF2E8B7A),
  Candidato('votosC', 'Lista 3 - Frente Progreso Local', 0xFFB8860B),
];
