import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../db/session_manager.dart';
import '../models/user.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final id = SessionManager.getUserId();
    if (id != null) {
      user = await DatabaseHelper.instance.getUser(id);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(

      // 🔵 ГРАДІЄНТНИЙ APPBAR
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF4A90E2),
                Color(0xFF6A5ACD),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: AppBar(
            title: const Text("Профіль"),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 🔵 АВАТАРКА
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.blue.shade100,
              child: Icon(
                Icons.person,
                size: 60,
                color: Colors.blue.shade700,
              ),
            ),

            const SizedBox(height: 20),

            // 🔵 ПРОФІЛЬНА КАРТКА
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ІМʼЯ
                    Row(
                      children: [
                        Icon(Icons.person, color: Colors.blue.shade600),
                        const SizedBox(width: 10),
                        Text(
                          "Ім'я: ${user!.name}",
                          style: const TextStyle(
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    const Divider(thickness: 1),

                    const SizedBox(height: 10),

                    // EMAIL
                    Row(
                      children: [
                        Icon(Icons.email, color: Colors.blue.shade600),
                        const SizedBox(width: 10),
                        Text(
                          "Email: ${user!.email}",
                          style: const TextStyle(
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),


            const SizedBox(height: 30),

            // 🔵 КНОПКА "Редагувати"
            GestureDetector(
              onTap: () => _editUser(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF4A90E2),
                      Color(0xFF6A5ACD),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Text(
                    "Редагувати",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // 🔴 КНОПКА "Видалити акаунт"
            GestureDetector(
              onTap: () => _confirmDelete(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFE53935),
                      Color(0xFFD32F2F),
                    ],
                  ),
                ),
                child: const Center(
                  child: Text(
                    "Видалити акаунт",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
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

  // ---------------- REDAGUVANNYA USERA ----------------

  void _editUser(BuildContext context) {
    final nameCtrl = TextEditingController(text: user!.name);
    final emailCtrl = TextEditingController(text: user!.email);

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Редагувати профіль"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Ім'я"),
              ),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: "Email"),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text("Скасувати"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("Зберегти"),
              onPressed: () async {
                await DatabaseHelper.instance.updateUser(
                  User(
                    id: user!.id,
                    name: nameCtrl.text,
                    email: emailCtrl.text,
                    password: user!.password,
                  ),
                );
                Navigator.pop(context);
                _loadUser();
              },
            ),
          ],
        );
      },
    );
  }

  // ---------------- VIDALENNYA USERA ----------------

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Підтвердити видалення"),
        content: const Text("Ви точно хочете видалити акаунт?"),
        actions: [
          TextButton(
            child: const Text("Скасувати"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Видалити", style: TextStyle(color: Colors.red)),
            onPressed: () async {
              await DatabaseHelper.instance.deleteUser(user!.id!);
              SessionManager.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
