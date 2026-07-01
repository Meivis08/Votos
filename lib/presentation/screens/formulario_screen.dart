import 'package:flutter/material.dart';
import '../../data/models/conteo.dart';
import '../../data/services/firebase_service.dart';
import '../../data/constants/candidatos.dart';
import '../../data/constants/ubigeo.dart';
import '../theme/app_theme.dart';

class FormularioScreen extends StatefulWidget {
  final Conteo? conteoEditar; // si viene, es modo edicion (UPDATE)
  const FormularioScreen({super.key, this.conteoEditar});
  @override
  State<FormularioScreen> createState() => _FormularioScreenState();
}

class _FormularioScreenState extends State<FormularioScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _mesaCtrl;
  String? _distritoSeleccionado;
  late Map<String, TextEditingController> _votosCtrl;
  late TextEditingController _blancosCtrl;
  late TextEditingController _nulosCtrl;
  final _firebaseService = FirebaseService();
  bool _cargando = false;
  bool get _esEdicion => widget.conteoEditar != null;

  @override
  void initState() {
    super.initState();
    final c = widget.conteoEditar;
    _mesaCtrl = TextEditingController(text: c?.mesa ?? '');
    _distritoSeleccionado = c?.distrito;
    _votosCtrl = {
      'votosA': TextEditingController(text: c?.votosA.toString() ?? ''),
      'votosB': TextEditingController(text: c?.votosB.toString() ?? ''),
      'votosC': TextEditingController(text: c?.votosC.toString() ?? ''),
    };
    _blancosCtrl = TextEditingController(text: c?.blancos.toString() ?? '');
    _nulosCtrl = TextEditingController(text: c?.nulos.toString() ?? '');
  }

  String? _validarEntero(String? v) {
    if (v == null || v.isEmpty) return 'Obligatorio';
    final n = int.tryParse(v);
    if (n == null) return 'Debe ser entero';
    if (n < 0) return 'No negativo';
    return null;
  }

  int _calcularTotal() {
    final votosCandidatos = _votosCtrl.values.fold<int>(0, (a, c) => a + (int.tryParse(c.text) ?? 0));
    return votosCandidatos + (int.tryParse(_blancosCtrl.text) ?? 0) + (int.tryParse(_nulosCtrl.text) ?? 0);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate() || _distritoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete todos los campos correctamente'), backgroundColor: Colors.redAccent),
      );
      return;
    }
    setState(() => _cargando = true);
    final total = _calcularTotal();
    final conteo = Conteo(
      idConteo: widget.conteoEditar?.idConteo,
      mesa: _mesaCtrl.text.trim(),
      distrito: _distritoSeleccionado!,
      usuario: widget.conteoEditar?.usuario ?? 'personero',
      fechaHora: widget.conteoEditar?.fechaHora ?? DateTime.now().toIso8601String(),
      votosA: int.tryParse(_votosCtrl['votosA']!.text) ?? 0,
      votosB: int.tryParse(_votosCtrl['votosB']!.text) ?? 0,
      votosC: int.tryParse(_votosCtrl['votosC']!.text) ?? 0,
      blancos: int.tryParse(_blancosCtrl.text) ?? 0,
      nulos: int.tryParse(_nulosCtrl.text) ?? 0,
      total: total,
    );

    final ok = _esEdicion
        ? await _firebaseService.actualizarConteo(conteo.idConteo!, conteo)
        : await _firebaseService.crearConteo(conteo);

    if (!mounted) return;
    setState(() => _cargando = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? (_esEdicion ? 'Registro actualizado correctamente' : 'Registro guardado correctamente')
            : 'Error al guardar el registro'),
        backgroundColor: ok ? kSecondary : Colors.redAccent,
      ),
    );
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    // [CAPTURA X - Formulario de conteo]
    return Scaffold(
      appBar: AppBar(title: Text(_esEdicion ? 'Editar Conteo' : 'Nuevo Conteo')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _mesaCtrl,
                        decoration: const InputDecoration(labelText: 'Mesa (ej. M-001)', prefixIcon: Icon(Icons.table_bar_outlined)),
                        validator: (v) => (v == null || v.isEmpty) ? 'Campo obligatorio' : null,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        value: _distritoSeleccionado,
                        decoration: const InputDecoration(labelText: 'Distrito', prefixIcon: Icon(Icons.location_on_outlined)),
                        items: distritosLima.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                        onChanged: (v) => setState(() => _distritoSeleccionado = v),
                        validator: (v) => v == null ? 'Seleccione un distrito' : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Votos por lista', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 10),
              for (final c in candidatos) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: TextFormField(
                      controller: _votosCtrl[c.codigo],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: c.nombreLista,
                        prefixIcon: Icon(Icons.circle, size: 14, color: Color(c.colorValue)),
                        border: InputBorder.none,
                      ),
                      validator: _validarEntero,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: TextFormField(
                          controller: _blancosCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Blancos', border: InputBorder.none),
                          validator: _validarEntero,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: TextFormField(
                          controller: _nulosCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Nulos', border: InputBorder.none),
                          validator: _validarEntero,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Card(
                color: kPrimary,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total general', style: TextStyle(color: Colors.white70)),
                      Text('${_calcularTotal()}',
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _cargando
                  ? const Center(child: CircularProgressIndicator())
                  : FilledButton.icon(
                      onPressed: _guardar,
                      icon: Icon(_esEdicion ? Icons.save_outlined : Icons.check_circle_outline),
                      label: Text(_esEdicion ? 'Actualizar conteo' : 'Guardar conteo'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
