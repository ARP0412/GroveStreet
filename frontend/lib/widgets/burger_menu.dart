import 'package:flutter/material.dart';
import '../utils/session_manager.dart';
//import '../screens/profile.dart';
//import '../screens/login.dart';
import '../screens/inicio.dart';

class BurgerMenu extends StatelessWidget {
  final String userName;

  const BurgerMenu({super.key, required this.userName});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ENCABEZADO 
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              decoration: const BoxDecoration(
                color: Color(0xFFE7E7E7), 
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.grey.shade400,
                    child: const Icon(Icons.person, color: Colors.white, size: 30),
                  ),

                  const SizedBox(width: 15),

                  // NOMBRE + Mi perfil >
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      GestureDetector(
                        onTap: () {
                          SessionManager.getUser().then((user) {
                            if (user == null) {
                              Navigator.pushNamed(context, '/login');
                            } else {
                              Navigator.pushNamed(context, '/profile');
                            }
                          });
                        },

                        child: const Text(
                          "Mi perfil >",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  
                  // ITEMS CON ACCIONES PERSONALIZADAS
                  ListTile(
                    leading: const Icon(Icons.home_outlined, color: Colors.black87),
                    title: const Text("Inicio"),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const Inicio()),
                      );
                    },
                  ),

                  menuItem(Icons.search, "Buscar"),
                  menuItem(Icons.notifications_none, "Notificaciones"),
                  menuItem(Icons.store_mall_directory_outlined, "Tiendas que sigo"),
                  menuItem(Icons.help_outline, "Ayuda / PQR"),
                  menuItem(Icons.shopping_bag_outlined, "Mis compras"),
                  menuItem(Icons.local_offer_outlined, "Ofertas"),
                  menuItem(Icons.verified, "Tiendas oficiales"),
                  menuItem(Icons.category_outlined, "Categorías"),

                  const SizedBox(height: 10),
                  divider(),
                  const SizedBox(height: 10),

                  menuItem(Icons.sell_outlined, "Vender"),
                  menuItem(Icons.checklist_outlined, "Publicaciones"),

                  const SizedBox(height: 20),
                  divider(),
                  const SizedBox(height: 20),

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Text(
                      "Términos y condiciones",
                      style: TextStyle(fontSize: 15, color: Colors.black87),
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Text(
                      "Promociones vigentes",
                      style: TextStyle(fontSize: 15, color: Colors.black87),
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Text(
                      "Superintendencia de Industria y Comercio",
                      style: TextStyle(fontSize: 15, color: Colors.black87),
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Text(
                      "Acerca de Grove Street",
                      style: TextStyle(fontSize: 15, color: Colors.black87),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // BOTÓN CERRAR SESIÓN
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade200,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () async {
                        await SessionManager.logout();

                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const Inicio()),
                          (route) => false,
                        );
                      },
                      child: const Text(
                        "Cerrar sesión",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ELEMENTOS REUTILIZABLES --------------------------------

  Widget menuItem(IconData icon, String text) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(text),
      onTap: () {
        // Por ahora sin acciones, solo los que pediste arriba
      },
    );
  }

  Widget divider() {
    return const Divider(
      thickness: 1,
      color: Colors.black12,
      indent: 20,
      endIndent: 20,
    );
  }

  Widget centerText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
      ),
    );
  }
}
