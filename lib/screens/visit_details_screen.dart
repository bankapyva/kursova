import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/visit.dart';
import 'add_edit_visit_screen.dart';

class VisitDetailsScreen extends StatelessWidget {
  final Visit visit;

  const VisitDetailsScreen({super.key, required this.visit});

  @override
  Widget build(BuildContext context) {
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
            title: const Text("Деталі візиту"),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 🔶 ТИП СПЕЦІАЛІСТА
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 3,
              child: ListTile(
                leading: const Icon(Icons.medical_services, size: 34),
                title: Text(
                  visit.type,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text("Тип спеціаліста"),
              ),
            ),

            const SizedBox(height: 18),

            // 🔶 ДАТА
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 3,
              child: ListTile(
                leading: const Icon(Icons.calendar_today, size: 30),
                title: Text(
                  visit.date,
                  style: const TextStyle(fontSize: 18),
                ),
                subtitle: const Text("Дата"),
              ),
            ),

            const SizedBox(height: 18),

            // 🔶 ЧАС
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 3,
              child: ListTile(
                leading: const Icon(Icons.access_time, size: 30),
                title: Text(
                  visit.time,
                  style: const TextStyle(fontSize: 18),
                ),
                subtitle: const Text("Час"),
              ),
            ),

            const SizedBox(height: 18),

            // 🔶 ДІАГНОЗ / РЕКОМЕНДАЦІЇ
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.description, size: 30),
                        SizedBox(width: 10),
                        Text(
                          "Діагноз / Рекомендації",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      visit.diagnosis.isEmpty ? "—" : visit.diagnosis,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // 🔵 КНОПКИ (Редагувати / Видалити)
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddEditVisitScreen(visit: visit),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF4A90E2),
                            Color(0xFF6A5ACD),
                          ],
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          "Редагувати",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      await DatabaseHelper.instance.deleteVisit(visit.id!);
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFE53935),
                            Color(0xFFD32F2F),
                          ],
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          "Видалити",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
