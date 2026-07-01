import 'package:flutter/material.dart';
import '../../data/services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';
import 'formulario_screen.dart';
import 'resultados_screen.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});
  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  final _authService = AuthService();
  String _nombrePersonero = '';

  @override
  void initState() {
    super.initState();
    _authService.obtenerNombrePersonero().then((n) => setState(() => _nombrePersonero = n ?? ''));
  }

  @override
  Widget build(BuildContext context) {
    // [CAPTURA X - Pantalla de inicio]
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            GradientHeader(
              titulo: 'Hola, $_nombrePersonero',
              subtitulo: 'Mesa simulada · Lima Metropolitana',
              icono: Icons.dashboard_customize_outlined,
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _MenuCard(
                    icono: Icons.how_to_vote_outlined,
                    color: kPrimary,
                    titulo: 'Registrar conteo',
                    subtitulo: 'Ingresar votos de la mesa',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FormularioScreen())),
                  ),
                  const SizedBox(height: 16),
                  _MenuCard(
                    icono: Icons.bar_chart_rounded,
                    color: kSecondary,
                    titulo: 'Ver resultados',
                    subtitulo: 'Consultar y administrar registros',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ResultadosScreen())),
                  ),
                  const SizedBox(height: 32),
                  TextButton.icon(
                    onPressed: () async {
                      await _authService.logout();
                      if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
                    },
                    icon: const Icon(Icons.logout, color: Colors.redAccent),
                    label: const Text('Cerrar sesión', style: TextStyle(color: Colors.redAccent)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icono;
  final Color color;
  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;
  const _MenuCard({required this.icono, required this.color, required this.titulo, required this.subtitulo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(radius: 26, backgroundColor: color.withOpacity(0.12), child: Icon(icono, color: color)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(subtitulo, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
