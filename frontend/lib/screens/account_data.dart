import 'package:flutter/material.dart';
import 'package:frontend/services/api_service.dart';
import '../utils/session_manager.dart';

class AccountData extends StatefulWidget {
  const AccountData({super.key});

  @override
  State<AccountData> createState() => _AccountDataState();
}

class _AccountDataState extends State<AccountData> {
  bool editingName = false;
  bool editingEmail = false;

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();

  String initialName = "";
  String initialEmail = "";

  

  @override
  void initState() {
    super.initState();

    loadUser();
  }

  void loadUser() async {
    final user = await SessionManager.getUser();

    if (user != null) {
      nameController.text = user["name"] ?? "";
      emailController.text = user["email"] ?? "";

      initialName = nameController.text;
      initialEmail = emailController.text;

      nameController.addListener(_onFieldChanged);
      emailController.addListener(_onFieldChanged);

      setState(() {});
    }
  }

  void _onFieldChanged() {
    setState(() {});
  }





  bool get hasChanges =>
      nameController.text != initialName ||
      emailController.text != initialEmail;

  Future<void> updateUserData() async {
    final updatedData = {
      "name": nameController.text,
      "email": emailController.text,
    };

    final ok = await ApiService.updateUser(updatedData);

    if (ok) {
      await SessionManager.saveUser(updatedData);

      setState(() {
        initialName = nameController.text;
        initialEmail = emailController.text;
        editingName = false;
        editingEmail = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Datos de tu cuenta",
          style: TextStyle(color: Colors.black, fontSize: 18),
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            _buildEditableField(
              label: "Nombre completo",
              controller: nameController,
              enabled: editingName,
              onEditPressed: () {
                setState(() => editingName = true);
              },
            ),

            const SizedBox(height: 20),

            _buildEditableField(
              label: "Correo electrónico",
              controller: emailController,
              enabled: editingEmail,
              onEditPressed: () {
                setState(() => editingEmail = true);
              },
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: hasChanges ? updateUserData : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: hasChanges ? Colors.black : Colors.grey.shade400,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text("ACTUALIZAR DATOS", style: TextStyle(fontSize: 16)),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableField({
    required String label,
    required TextEditingController controller,
    required bool enabled,
    required VoidCallback onEditPressed,
  }) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              style: const TextStyle(fontSize: 16),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: TextStyle(color: Colors.grey.shade500),
                border: InputBorder.none,
              ),
            ),
          ),

          IconButton(
            icon: const Icon(Icons.edit, size: 20, color: Colors.black87),
            onPressed: onEditPressed,
          ),
        ],
      ),
    );
  }
}
