import 'package:flutter/material.dart';
import '../utils/session_manager.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  Map<String, dynamic>? user;

  @override
  void initState() {
    super.initState();
    SessionManager.getUser().then((u) {
      setState(() => user = u);
    });
  }

  void _goBackToInicio() {
    Navigator.pushReplacementNamed(context, '/inicio');
  }

  Widget _buildOption(IconData icon, String title, String subtitle, {VoidCallback? onTap,}) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle,
          style: const TextStyle(fontSize: 13, color: Colors.black54)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black45),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = user?['name'] ?? user?['username'] ?? 'Usuario';
    final email = user?['email'] ?? 'correo@ejemplo.com';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: _goBackToInicio,
        ),
        title: const Text(
          'Mi perfil',
          style: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          children: [
            const SizedBox(height: 10),
            const CircleAvatar(
              radius: 45,
              backgroundColor: Color(0xFFBDBDBD),
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 15),
            Text(
              name,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),
            const SizedBox(height: 5),
            Text(
              email,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 25),
            const Divider(thickness: 0.7),

            // Opciones del perfil
            _buildOption(Icons.person_outline, 'Información personal',
                'Información de tu documento de identidad y ocupación.'),
            
            


            _buildOption(
              Icons.account_circle_outlined,
              'Datos de tu cuenta',
              'Datos que representan tu cuenta en la app.',
              onTap: () {
                Navigator.pushNamed(context, '/account_data');
              },
            ),

            
            
            
            
            _buildOption(Icons.lock_outline, 'Seguridad',
                'Tienes configurada la seguridad de tu cuenta.'),
            _buildOption(Icons.credit_card_outlined, 'Tarjetas',
                'Tarjetas guardadas en tu cuenta.'),
            _buildOption(Icons.location_on_outlined, 'Direcciones',
                'Direcciones guardadas en tu cuenta.'),
            _buildOption(Icons.privacy_tip_outlined, 'Privacidad',
                'Preferencias y control sobre el uso de tus datos.'),
            const Divider(thickness: 0.7),

            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                
              },
              child: const Text(
                'Puedes cancelar tu cuenta siempre que lo desees.',
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 13,
                  decoration: TextDecoration.underline,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}








