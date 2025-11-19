import 'package:flutter/material.dart';
import 'package:freshtrack_application/views/actualizarcuenta_screen.dart';
import 'package:freshtrack_application/views/consultaralimentos_screen.dart';
import 'package:freshtrack_application/views/login_screen.dart';
import 'package:freshtrack_application/views/registroalimentos_screen.dart';

class MenuScreen extends StatelessWidget {
  final String cedula; // cédula del usuario logueado
  const MenuScreen({super.key, required this.cedula});

  /*void _cerrarSesion(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }*/

  void _cerrarSesion(BuildContext context) {
    // Cierra el Drawer primero
    Navigator.pop(context);

    // Elimina toda la pila y va al Login
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Menú principal')),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Theme.of(context).primaryColor),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'FreshTrack',
                    style: TextStyle(color: Colors.white, fontSize: 24),
                  ),
                  Text(
                    'Cédula: $cedula',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('Registrar alimentos'),
              onTap: () {
                Navigator.pop(context); // cierra drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RegistroAlimentosScreen(cedula: cedula),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('Consultar alimentos'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ConsultarAlimentosScreen(cedula: cedula),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Actualizar cuenta'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ActualizarUsuarioScreen(cedula: cedula),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Cerrar sesión',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () => _cerrarSesion(context),
            ),
          ],
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const FlutterLogo(size: 100),
              const SizedBox(height: 20),
              const Text(
                'Bienvenido a FreshTrack',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Registrar alimentos'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RegistroAlimentosScreen(cedula: cedula),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.list),
                  label: const Text('Consultar alimentos'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConsultarAlimentosScreen(cedula: cedula),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.edit),
                  label: const Text('Actualizar cuenta'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ActualizarUsuarioScreen(cedula: cedula),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              TextButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar sesión'),
                onPressed: () => _cerrarSesion(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
