import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Pantalla que permite elegir
/// 1) Alimentos por vencer
/// 2) Todos los alimentos
/// y muestra la información que devuelve el API.
class ConsultarAlimentosScreen extends StatefulWidget {
  final String cedula; // ← nueva

  const ConsultarAlimentosScreen({super.key, required this.cedula});

  @override
  State<ConsultarAlimentosScreen> createState() =>
      _ConsultarAlimentosScreenState();
}

class _ConsultarAlimentosScreenState extends State<ConsultarAlimentosScreen> {
  /* ---------- Estado ---------- */
  String? _tipoBusqueda; // "AVENCER"  o  "TODOS"
  bool _cargando = false;
  List<dynamic> _filas = []; // json decodificado

  /* ---------- URLs ---------- */
  String get _urlAvencer =>
      'http://localhost:9098/api/freshtrack/consultaralimentosporvencer/${widget.cedula}';
  String get _urlTodos =>
      'http://localhost:9098/api/freshtrack/consultartodosalimentos/${widget.cedula}';

  /* ---------- Logica de consulta ---------- */
  Future<void> _consultar() async {
    if (_tipoBusqueda == null) return;

    setState(() => _cargando = true);

    final uri = Uri.parse(_tipoBusqueda == 'AVENCER' ? _urlAvencer : _urlTodos);
    //final String path = _tipoBusqueda == 'AVENCER'
    //    ? 'consultaralimentosavencer'
    //   : 'consultartodosalimentos';

    /*final uri = Uri.http(
      'localhost:9098',
      '/api/freshtrack/$path',
      {'id': widget.cedula}, // query-parameters
    );*/

    try {
      final res = await http.get(uri);
      if (!mounted) return;

      if (res.statusCode == 200) {
        setState(() => _filas = jsonDecode(res.body));
      } else {
        throw 'Código ${res.statusCode}';
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al consultar: $e')));
      setState(() => _filas = []);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  /* ---------- UI ---------- */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consultar alimentos')),
      body: Column(
        children: [
          /* Selector Tipo búsqueda */
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Tipo búsqueda',
                border: OutlineInputBorder(),
              ),
              initialValue: _tipoBusqueda,
              items: const [
                DropdownMenuItem(
                  value: 'AVENCER',
                  child: Text('Alimentos por vencer'),
                ),
                DropdownMenuItem(
                  value: 'TODOS',
                  child: Text('Todos los alimentos'),
                ),
              ],
              onChanged: (val) => setState(() => _tipoBusqueda = val),
            ),
          ),

          /* Botón consultar */
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.search),
                label: const Text('Consultar'),
                onPressed: _cargando ? null : _consultar,
              ),
            ),
          ),

          const SizedBox(height: 8),

          /* Lista de resultados */
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _filas.isEmpty
                ? const Center(child: Text('Sin datos'))
                : ListView.builder(
                    itemCount: _filas.length,
                    itemBuilder: (_, i) {
                      final f = _filas[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ListTile(
                          title: Text('${f['alimento']}'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tipo: ${f['tipo_alimento']}'),
                              Text('Compra: ${f['fechacompra']}'),
                              Text('Caduca: ${f['fechacaducidad']}'),
                              if (_tipoBusqueda == 'AVENCER') ...[
                                Text(
                                  'Días para vencer: ${f['dias_para_vencerse']}',
                                ),
                              ] else ...[
                                Text('Vencido: ${f['vencido']}'),
                                Text('Días vencido: ${f['dias_vencido']}'),
                                Text(
                                  'Días para vencer: ${f['dias_para_vencerse']}',
                                ),
                              ],
                              Text('Usuario: ${f['usuario_registro']}'),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
