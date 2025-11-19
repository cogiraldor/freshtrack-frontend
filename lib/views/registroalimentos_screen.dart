import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:freshtrack_application/utilities/TipoAlimento.dart';
import 'package:freshtrack_application/utilities/formatos.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class RegistroAlimentosScreen extends StatefulWidget {
  final String cedula;
  const RegistroAlimentosScreen({super.key, required this.cedula});

  @override
  State<RegistroAlimentosScreen> createState() =>
      _RegistroAlimentosScreenState();
}

class _RegistroAlimentosScreenState extends State<RegistroAlimentosScreen> {
  List<TipoAlimento> _tiposAlimentos = []; // ← vacía al inicio
  int? _tipoSeleccionadoId;

  final _nombreCtrl = TextEditingController();
  final _valorCtrl = TextEditingController();
  DateTime? _fechaCaducidad;
  DateTime? _fechaCompra;

  final _fmtMostrar = DateFormat('dd/MM/yyyy');
  final _fmtEnviar = DateFormat('yyyy-MM-dd');
  bool _guardando = false;

  /* ---------- registro ---------- */
  Future<void> _registrar() async {
    if (_tipoSeleccionadoId == null ||
        _nombreCtrl.text.trim().isEmpty ||
        _fechaCaducidad == null ||
        _fechaCompra == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete todos los campos')),
      );
      return;
    }

    // Quita puntos y envía solo números
    final valorLimpio = _valorCtrl.text.replaceAll(RegExp(r'[^\d]'), '');

    final body = {
      "id_usuario": widget.cedula,
      "idtipoalimento": _tipoSeleccionadoId,
      "nombre": _nombreCtrl.text.trim().toUpperCase(),
      "fechacaducidad": _fmtEnviar.format(_fechaCaducidad!),
      "fechacompra": _fmtEnviar.format(_fechaCompra!),
      "fecharegistro": _fmtEnviar.format(DateTime.now()),
      "valor": valorLimpio,
    };

    setState(() => _guardando = true);

    try {
      final res = await http.post(
        Uri.parse('http://localhost:9098/api/freshtrack/registroalimentos'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (!mounted) return;
      if (res.statusCode == 200 || res.statusCode == 201) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Alimento registrado ✅')));
        _limpiarFormulario();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${res.body}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error red: $e')));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  void _limpiarFormulario() {
    setState(() {
      _tipoSeleccionadoId = null;
      _nombreCtrl.clear();
      _valorCtrl.clear();
      _fechaCaducidad = null;
      _fechaCompra = null;
    });
  }

  Future<void> _selectDate(BuildContext context, bool esCaducidad) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (esCaducidad) {
          _fechaCaducidad = picked;
        } else {
          _fechaCompra = picked;
        }
      });
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _valorCtrl.dispose();
    super.dispose();
  }

  //------ Bloque que obtiene el tipo de alimento-----
  @override
  void initState() {
    super.initState();
    _cargarTiposDocumento();
  }

  Future<void> _cargarTiposDocumento() async {
    try {
      final res = await http.get(
        Uri.parse(
          'http://localhost:9098/api/freshtrack/consultartipoalimentos',
        ),
      );
      if (res.statusCode == 200) {
        final List<dynamic> body = jsonDecode(res.body);
        setState(() {
          _tiposAlimentos = body.map((e) => TipoAlimento.fromJson(e)).toList();
        });
      } else {
        throw 'Error ${res.statusCode}';
      }
    } catch (e) {
      //Como estaba antes
      //ScaffoldMessenger.of(context).showSnackBar(
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudieron cargar los tipos: $e')),
      );
    }
  }
  // -----  Fin bloque tipo alimento

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de alimentos')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Tipo alimento
            DropdownButtonFormField<int>(
              // ← tipo int
              decoration: const InputDecoration(
                labelText: 'Tipo Alimento *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge),
              ),
              //Como estaba antes
              // value: _tipoSeleccionadoId,
              initialValue: _tipoSeleccionadoId,
              items: _tiposAlimentos
                  .map(
                    (t) => DropdownMenuItem<int>(
                      value: t.id,
                      child: Text(t.nombre),
                    ),
                  )
                  .toList(),
              onChanged: (val) => setState(() => _tipoSeleccionadoId = val),
              validator: (v) => v == null ? 'Seleccione tipo' : null,
            ),
            const SizedBox(height: 20),

            // Nombre alimento
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre alimento',
                border: OutlineInputBorder(),
              ),
              validator: (val) => val!.trim().isEmpty ? 'Ingrese nombre' : null,
            ),
            const SizedBox(height: 20),

            // Fecha caducidad
            ListTile(
              title: Text(
                _fechaCaducidad == null
                    ? 'Fecha de caducidad'
                    : 'Caducidad: ${_fmtMostrar.format(_fechaCaducidad!)}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(context, true),
              shape: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            const SizedBox(height: 20),

            // Fecha compra
            ListTile(
              title: Text(
                _fechaCompra == null
                    ? 'Fecha de compra'
                    : 'Compra: ${_fmtMostrar.format(_fechaCompra!)}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(context, false),
              shape: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            const SizedBox(height: 20),

            // Valor con máscara de miles
            TextFormField(
              controller: _valorCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                FormatosEntradaUtilities(), // <-- máscara de miles
              ],
              decoration: const InputDecoration(
                labelText: 'Valor',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 30),

            // Botón Registrar
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _guardando ? null : _registrar,
                child: _guardando
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Registrar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
