import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:freshtrack_application/utilities/TipoDocumento.dart';
import 'package:freshtrack_application/views/login_screen.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

class CrearCuentaScreen extends StatefulWidget {
  const CrearCuentaScreen({super.key});

  @override
  State<CrearCuentaScreen> createState() => _CrearCuentaScreenState();
}

class _CrearCuentaScreenState extends State<CrearCuentaScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controladores
  final _cedulaCtrl = TextEditingController();
  final _nombresCtrl = TextEditingController();
  final _apellidosCtrl = TextEditingController();
  final _claveCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _direccionCtrl = TextEditingController();
  final _celularCtrl = TextEditingController();
  final _confirmarClaveCtrl = TextEditingController();

  List<TipoDocumento> _tiposDoc = []; // ← vacía al inicio
  int? _tipoSeleccionadoId;
  //String?  _tipoSeleccionado;

  bool _guardando = false;
  bool _ocultaClave = true;
  bool _ocultaConfirmar = true;

  // Formato de las fechas
  final _fmt = DateFormat('yyyy-MM-dd');
  final _claveReg = RegExp(r'^[^\s]{8}$'); // 8 caracteres sin espacios

  /* ---------- validación cédula CO 8 o 11 dígitos ---------- */
  bool _cedulaColombianaOK(String c) {
    // Solo permite números
    if (!RegExp(r'^\d+$').hasMatch(c)) return false;

    // Cédula de 8 dígitos: sin DV, válida
    if (c.length == 8) return true;

    // Cédula de 10 dígitos: validar DV
    if (c.length == 10) {
      final coef = [3, 7, 13, 17, 19, 23, 29, 31, 37, 41];
      int suma = 0;
      for (int i = 0; i < 9; i++) {
        suma += int.parse(c[i]) * coef[i];
      }
      int dv = (suma % 11) > 1 ? 11 - (suma % 11) : 0;
      return dv == int.parse(c[9]);
    }

    // Cédula de 11 dígitos: sin DV, válida (por ahora)
    if (c.length == 11) return true;

    // Cualquier otro caso: inválido
    return false;
  }

  /* ---------- registro ---------- */
  Future<void> _crearCuenta() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _guardando = true);

    final body = {
      "id": _cedulaCtrl.text.trim(),
      "idtipodocumento": _tipoSeleccionadoId,
      "nombres": _nombresCtrl.text.trim().toUpperCase(),
      "apellidos": _apellidosCtrl.text.trim().toUpperCase(),
      "clave": _claveCtrl.text.trim(),
      "email": _emailCtrl.text.trim().toLowerCase(),
      "direccion": _direccionCtrl.text.trim().toUpperCase(),
      "celular": _celularCtrl.text.trim(),
      "fecharegistro": _fmt.format(DateTime.now()),
      "fechamodificacion": _fmt.format(DateTime.now()),
    };

    try {
      final res = await http.post(
        Uri.parse('http://localhost:9098/api/freshtrack/crearusuario'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (!mounted) return;
      if (res.statusCode == 201 || res.statusCode == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Cuenta creada ✅')));
        Navigator.pop(context);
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

  /* ---------- navegar a login ---------- */
  void _irALogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _cedulaCtrl.dispose();
    _nombresCtrl.dispose();
    _apellidosCtrl.dispose();
    _claveCtrl.dispose();
    _emailCtrl.dispose();
    _direccionCtrl.dispose();
    _celularCtrl.dispose();
    super.dispose();
  }

  //------ Bloque que obtiene el tipo de documento-----
  @override
  void initState() {
    super.initState();
    _cargarTiposDocumento();
  }

  Future<void> _cargarTiposDocumento() async {
    try {
      final res = await http.get(
        Uri.parse(
          'http://localhost:9098/api/freshtrack/consultartipodocumentos',
        ),
      );
      if (res.statusCode == 200) {
        final List<dynamic> body = jsonDecode(res.body);
        setState(() {
          _tiposDoc = body.map((e) => TipoDocumento.fromJson(e)).toList();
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
  // -----  Fin bloque tipo documento

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Tipo documento
              DropdownButtonFormField<int>(
                // ← tipo int
                decoration: const InputDecoration(
                  labelText: 'Tipo documento *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge),
                ),
                //Como estaba antes
                // value: _tipoSeleccionadoId,
                initialValue: _tipoSeleccionadoId,
                items: _tiposDoc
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
              const SizedBox(height: 16),

              // Cédula / TI
              TextFormField(
                controller: _cedulaCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: const InputDecoration(
                  labelText: 'Documento',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Requerido';
                  if (![8, 10].contains(v.length)) return '8 o 10 dígitos';
                  if (!_cedulaColombianaOK(v)) return 'Documento inválido';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Nombres
              TextFormField(
                controller: _nombresCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombres *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (v) => v!.trim().isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),

              // Apellidos
              TextFormField(
                controller: _apellidosCtrl,
                decoration: const InputDecoration(
                  labelText: 'Apellidos *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => v!.trim().isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),

              // Clave
              TextFormField(
                controller: _claveCtrl,
                obscureText: _ocultaClave,
                decoration: InputDecoration(
                  labelText: 'Clave * (8 alfanuméricos)',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _ocultaClave ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () =>
                        setState(() => _ocultaClave = !_ocultaClave),
                  ),
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'\s')),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Requerido';
                  if (!_claveReg.hasMatch(v)) {
                    return '8 caracteres sin espacios';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Confirmar clave
              TextFormField(
                controller: _confirmarClaveCtrl,
                obscureText: _ocultaConfirmar,
                decoration: InputDecoration(
                  labelText: 'Confirmar clave *',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _ocultaConfirmar
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () =>
                        setState(() => _ocultaConfirmar = !_ocultaConfirmar),
                  ),
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'\s')),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Requerido';
                  if (v != _claveCtrl.text) {
                    return 'Las claves no coinciden';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Email
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Requerido';
                  if (!v.contains('@')) return 'Email inválido';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Dirección
              TextFormField(
                controller: _direccionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.home),
                ),
              ),
              const SizedBox(height: 16),

              // Celular
              TextFormField(
                controller: _celularCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: const InputDecoration(
                  labelText: 'Celular',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Requerido';
                  if (![10].contains(v.length)) return 'Debe tener 10 dígitos';
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Botón crear
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.app_registration),
                  label: const Text('Crear cuenta'),
                  onPressed: _guardando ? null : _crearCuenta,
                ),
              ),
              const SizedBox(height: 16),

              // Botón ir a Login
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.login),
                  label: const Text('Ingresar'),
                  onPressed: _irALogin,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
