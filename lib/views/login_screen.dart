import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:freshtrack_application/views/crearcuenta_screen.dart';
import 'package:freshtrack_application/views/menu_screen.dart';
import 'package:http/http.dart' as http;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cedulaCtrl = TextEditingController();
  final _claveCtrl = TextEditingController();
  bool _loading = false;
  bool _oculta = true;

  /* ---------- validación cédula CO ---------- */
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

  /* ---------- llamada REST ---------- */
  Future<void> _login() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);

    final url = Uri.parse(
      'http://localhost:9098/api/freshtrack/login',
    ); // <-- cambiar
    final body = jsonEncode({
      'id': _cedulaCtrl.text.trim(),
      'clave': _claveCtrl.text.trim(),
    });

    try {
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (!mounted) return;
      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Autenticación exitosa')),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            //builder: (_) => RegistroAlimentosScreen(cedula: _cedulaCtrl.text.trim()),
            builder: (_) => MenuScreen(cedula: _cedulaCtrl.text.trim()),
          ),
        );
        // navegar a home...
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('❌ ${res.body}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error red: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const FlutterLogo(size: 100),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _cedulaCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Identificacion',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Requerido';
                    if (![8, 10].contains(v.length)) return '8 ó 10 dígitos';
                    if (!_cedulaColombianaOK(v)) return 'Cédula inválida';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _claveCtrl,
                  obscureText: _oculta,
                  decoration: InputDecoration(
                    labelText: 'Clave',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _oculta ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () => setState(() => _oculta = !_oculta),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Requerido';
                    if (v.length != 8 || !RegExp(r'^').hasMatch(v)) {
                      return 'Debe tener 8 caracteres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.login),
                    label: const Text('Ingresar'),
                    onPressed: _loading ? null : _login,
                  ),
                ),

                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.app_registration),
                    label: const Text('Crear cuenta'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CrearCuentaScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
