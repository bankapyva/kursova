import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../db/database_helper.dart';
import '../db/session_manager.dart';
import '../models/visit.dart';
import '../models/user.dart';
import '../theme/theme_manager.dart';
import '../profile/profile_screen.dart';
import '../auth/login_screen.dart';
import 'add_edit_visit_screen.dart';
import 'visit_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Visit> allVisits = [];
  List<Visit> filteredVisits = [];

  User? currentUser;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadVisits();
  }

  Future<void> _loadUser() async {
    final userId = SessionManager.getUserId()!;
    currentUser = await DatabaseHelper.instance.getUser(userId);
    setState(() {});
  }

  Future<void> _loadVisits() async {
    final userId = SessionManager.getUserId()!;
    allVisits = await DatabaseHelper.instance.getVisits(userId);
    filteredVisits = [...allVisits];
    setState(() {});
  }

  void searchVisits(String query) {
    if (query.isEmpty) {
      filteredVisits = [...allVisits];
    } else {
      filteredVisits = allVisits.where((v) {
        return v.type.toLowerCase().contains(query.toLowerCase()) ||
            v.date.toLowerCase().contains(query.toLowerCase()) ||
            v.diagnosis.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeManager>(context);

    return Scaffold(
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
            title: const Text("Мої візити"),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
          ),
        ),
      ),


      // --------------------- DRAWER ---------------------
      drawer: Drawer(
        child: Column(
          children: [
            // Градієнтний хедер
            Container(
              width: double.infinity,
              height: 120,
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
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.menu, color: Colors.white, size: 26),
                      SizedBox(width: 8),
                      Text(
                        "Меню",
                        style: TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18),
                ],
              ),
            ),


            const SizedBox(height: 10),

            // ----------- ПЕРЕРОБЛЕНІ ВЕЛИКІ КНОПКИ ------------

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DrawerButtonLarge(
                icon: Icons.person,
                text: "Профіль",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DrawerButtonLarge(
                icon: Icons.logout,
                iconColor: Colors.redAccent,
                text: "Вийти",
                onTap: () {
                  SessionManager.logout();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ),




      // ----------------------- BODY -----------------------
      body: Column(
        children: [
          // Пошуковий рядок
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Пошук...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onChanged: searchVisits,
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: filteredVisits.isEmpty
                ? const Center(
              child: Text(
                "Немає результатів",
                style: TextStyle(fontSize: 19),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: filteredVisits.length,
              itemBuilder: (_, i) {
                final visit = filteredVisits[i];

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 14),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(18),
                    leading: const CircleAvatar(
                      radius: 28,
                      child: Icon(Icons.medical_services, size: 30),
                    ),
                    title: Text(
                      visit.type,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text("${visit.date} • ${visit.time}"),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              VisitDetailsScreen(visit: visit),
                        ),
                      ).then((_) => _loadVisits());
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // ------------------------ FAB ------------------------
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF4A90E2),
              Color(0xFF6A5ACD),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30),
        ),
        child: FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddEditVisitScreen()),
            ).then((_) => _loadVisits());
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          label: const Text("Додати"),
          icon: const Icon(Icons.add),
        ),
      ),

    );
  }
}


class DrawerButtonLarge extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final Color? iconColor;

  const DrawerButtonLarge({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: cs.surface.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 30,
              color: iconColor ?? cs.primary,
            ),
            const SizedBox(width: 18),
            Text(
              text,
              style: TextStyle(
                fontSize: 18,
                color: cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
