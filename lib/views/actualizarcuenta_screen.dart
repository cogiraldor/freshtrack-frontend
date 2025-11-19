import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

class ActualizarUsuarioScreen extends StatefulWidget {
  final String cedula;
  const ActualizarUsuarioScreen({super.key, required this.cedula});

  @override
  State<ActualizarUsuarioScreen> createState() =>
      _ActualizarUsuarioScreenState();
}

class _ActualizarUsuarioScreenState extends State<ActualizarUsuarioScreen> {
  final _formKey = GlobalKey<FormState>();

  // Campos editables
  final _nombresCtrl = TextEditingController();
  final _apellidosCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _direccionCtrl = TextEditingController();
  final _celularCtrl = TextEditingController();

  // Claves
  final _claveCtrl = TextEditingController();
  final _confirmarClaveCtrl = TextEditingController();

  bool _cargando = true;
  bool _guardando = false;
  bool _ocultaClave = true;
  bool _ocultaConfirmar = true;

  final _fmt = DateFormat('yyyy-MM-dd');
  final _claveReg = RegExp(r'^[^\s]{8}$'); // 8 caracteres sin espacios

  /* ---------- carga inicial ---------- */
  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    try {
      final res = await http.get(
        Uri.parse(
          'http://localhost:9098/api/freshtrack/consultarusuariobyid/${widget.cedula}',
        ),
      );
      if (!mounted) return;
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        _nombresCtrl.text = data['nombres'] ?? '';
        _apellidosCtrl.text = data['apellidos'] ?? '';
        _emailCtrl.text = data['email'] ?? '';
        _direccionCtrl.text = data['direccion'] ?? '';
        _celularCtrl.text = data['celular'] ?? '';
        // No cargamos la clave por seguridad
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar datos: ${res.body}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error red: $e')));
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  /* ---------- actualización ---------- */
  Future<void> _actualizar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _guardando = true);

    final body = {
      "nombres": _nombresCtrl.text.trim().toUpperCase(),
      "apellidos": _apellidosCtrl.text.trim().toUpperCase(),
      "clave": _claveCtrl.text.trim(),
      "email": _emailCtrl.text.trim(),
      "direccion": _direccionCtrl.text.trim().toUpperCase(),
      "celular": _celularCtrl.text.trim(),
      "fechamodificacion": _fmt.format(DateTime.now()),
    };

    try {
      final res = await http.put(
        Uri.parse(
          'http://localhost:9098/api/freshtrack/actualizarusuario/${widget.cedula}',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (!mounted) return;
      if (res.statusCode == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Datos actualizados ✅')));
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

  @override
  void dispose() {
    _nombresCtrl.dispose();
    _apellidosCtrl.dispose();
    _emailCtrl.dispose();
    _direccionCtrl.dispose();
    _celularCtrl.dispose();
    _claveCtrl.dispose();
    _confirmarClaveCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Actualizar datos')),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Cédula solo lectura
                    TextFormField(
                      initialValue: widget.cedula,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Cédula',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.badge),
                      ),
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
                            _ocultaClave
                                ? Icons.visibility
                                : Icons.visibility_off,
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
                          onPressed: () => setState(
                            () => _ocultaConfirmar = !_ocultaConfirmar,
                          ),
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
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Celular',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.phone),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Botón guardar
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save),
                        label: const Text('Guardar cambios'),
                        onPressed: _guardando ? null : _actualizar,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
