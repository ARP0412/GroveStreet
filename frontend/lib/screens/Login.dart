import 'package:flutter/material.dart';
//import 'package:frontend/screens/Inicio.dart';
import '../services/api_service.dart';
import '../utils/session_manager.dart';



class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();

  bool loading = false;

  Future<void> _login() async {
    setState(() => loading = true);

    final email = emailCtrl.text.trim();
    final pass = passCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      _showMsg('Completa todos los campos');
      setState(() => loading = false);
      return;
    }

    final resp = await ApiService.loginUser(email, pass);

    if (resp['status'] == 200) {
      _showMsg('Inicio de sesión exitoso');

      await SessionManager.saveUser(resp['data']['user']);

      if (context.mounted) {
        Navigator.pushReplacementNamed(context, '/inicio');
      }
      } else {
      _showMsg(resp['message'] ?? 'Credenciales incorrectas');
    }


    setState(() => loading = false);
  }
  

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      backgroundColor: Colors.white, 
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: MediaQuery.of(context).size.height * 0.25, 
              width: double.infinity,
              color: Colors.white,
              child: Stack(
                children: [
                  const Center(
                    child: Text(
                      "GROVE STREET",
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        height: 1.0,
                        width: MediaQuery.of(context).size.width * 0.8,
                        color: Colors.grey.withOpacity(0.5),
                      ),
                    ),
                  ),
                  // Botón de retroceso
                  Positioned(
                    left: 10,
                    top: 10,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),

            // Formulario
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 500,
                      maxHeight: 550,
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(30, 25, 30, 0),
                      color: Colors.white,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Titulo
                          const Text(
                            "INICIAR SESIÓN",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.black45,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Escribe tu correo y contraseña para iniciar sesión",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 30),

                          // Correo
                          TextField(
                            controller: emailCtrl,
                            decoration: InputDecoration(
                              labelStyle: TextStyle(
                                color: Colors.black.withOpacity(0.6),
                              ),
                              labelText: "Correo Electrónico",
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 20.0, horizontal: 15.0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                          ),
                          const SizedBox(height: 25),

                          // Contraseña
                          TextField(
                            controller: passCtrl,
                            obscureText: true,
                            decoration: InputDecoration(
                              labelStyle: TextStyle(
                                color: Colors.black.withOpacity(0.6),
                              ),
                              labelText: "Contraseña",
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 20.0, horizontal: 15.0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),

                          // Botón iniciar sesion
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color.fromARGB(255, 145, 144, 144),
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            onPressed: loading ? null : _login,
                            child: loading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                                    'Iniciar Sesión',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 15),
                          
                          // Crear usuario
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                "¿No tienes una cuenta?",
                                style: TextStyle(fontSize: 14, color: Colors.black),
                              ),
                              TextButton(
                                style: ButtonStyle(
                                  overlayColor:
                                      WidgetStateProperty.all(Colors.transparent),
                                ),
                                onPressed: () {
                                  Navigator.pushNamed(context, '/signup');
                                },
                                child: const Text(
                                  'Regístrate Aquí',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          // Recordar contraseña
                          TextButton(
                            onPressed: () {},
                            child: const Text(
                              '¿Olvidaste tu contraseña?',
                              style: TextStyle(color: Colors.black54),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );





  }
}
