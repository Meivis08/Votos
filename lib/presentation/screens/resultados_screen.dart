import 'package:flutter/material.dart';
import '../../data/models/conteo.dart';
import '../../data/services/firebase_service.dart';
import '../../data/constants/candidatos.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';
import 'formulario_screen.dart';

class ResultadosScreen extends StatefulWidget {
  const ResultadosScreen({super.key});
  @override
  State<ResultadosScreen> createState() => _ResultadosScreenState();
}

class _ResultadosScreenState extends State<ResultadosScreen> {
  final _firebaseService = FirebaseService();
  List<Conteo> _conteos = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _cargando = true);
    final datos = await _firebaseService.listarConteos();
    if (!mounted) return;
    setState(() {
      _conteos = datos;
      _cargando = false;
    });
  }

  Future<void> _eliminar(Conteo c) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar registro'),
        content: Text('¿Eliminar el conteo de la mesa ${c.mesa}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirmar != true) return;
    final ok = await _firebaseService.eliminarConteo(c.idConteo!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Registro eliminado' : 'Error al eliminar'), backgroundColor: ok ? kSecondary : Colors.redAccent),
    );
    if (ok) _cargarDatos();
  }

  Map<String, int> _resumenTotales() {
    final resumen = {for (final c in candidatos) c.codigo: 0, 'blancos': 0, 'nulos': 0, 'total': 0};
    for (final c in _conteos) {
      resumen['votosA'] = resumen['votosA']! + c.votosA;
      resumen['votosB'] = resumen['votosB']! + c.votosB;
      resumen['votosC'] = resumen['votosC']! + c.votosC;
      resumen['blancos'] = resumen['blancos']! + c.blancos;
      resumen['nulos'] = resumen['nulos']! + c.nulos;
      resumen['total'] = resumen['total']! + c.total;
    }
    return resumen;
  }

  @override
  Widget build(BuildContext context) {
    final resumen = _resumenTotales();
    // [CAPTURA X - Pantalla de resultados con CRUD]
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _cargarDatos,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: GradientHeader(
                titulo: 'Resultados',
                subtitulo: '${_conteos.length} mesas registradas',
                icono: Icons.query_stats_rounded,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Resumen general', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 12),
                          for (final c in candidatos)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Icon(Icons.circle, size: 12, color: Color(c.colorValue)),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(c.nombreLista, style: const TextStyle(fontSize: 13))),
                                  Text('${resumen[c.codigo]}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          const Divider(height: 20),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            const Text('Blancos'), Text('${resumen['blancos']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ]),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            const Text('Nulos'), Text('${resumen['nulos']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ]),
                          const Divider(height: 20),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Text('Total general', style: Theme.of(context).textTheme.titleSmall),
                            Text('${resumen['total']}',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: kPrimary, fontSize: 18)),
                          ]),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Registros por mesa', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  if (_cargando) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
                  if (!_cargando && _conteos.isEmpty)
                    const Padding(padding: EdgeInsets.all(16), child: Text('Aún no hay registros guardados.')),
                  if (!_cargando)
                    for (final c in _conteos)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Mesa ${c.mesa}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    Text(c.distrito, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('Total: ${c.total}  ·  ${c.fechaHora.split("T").first}',
                                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, color: kPrimary),
                                      onPressed: () async {
                                        final actualizado = await Navigator.push(context,
                                            MaterialPageRoute(builder: (_) => FormularioScreen(conteoEditar: c)));
                                        if (actualizado == true) _cargarDatos();
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                      onPressed: () => _eliminar(c),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                ]),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kSecondary,
        onPressed: () async {
          final creado = await Navigator.push(context, MaterialPageRoute(builder: (_) => const FormularioScreen()));
          if (creado == true) _cargarDatos();
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
    );
  }
}