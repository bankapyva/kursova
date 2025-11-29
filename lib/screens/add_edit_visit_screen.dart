import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../db/session_manager.dart';
import '../models/visit.dart';

class AddEditVisitScreen extends StatefulWidget {
  final Visit? visit;

  const AddEditVisitScreen({super.key, this.visit});

  @override
  State<AddEditVisitScreen> createState() => _AddEditVisitScreenState();
}

class _AddEditVisitScreenState extends State<AddEditVisitScreen> {
  final diagnosisController = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  String? selectedSpecialist;

  final List<String> specialistTypes = [
    "Терапевт",
    "Кардіолог",
    "Хірург",
    "Дерматолог",
    "Педіатр",
    "Окуліст",
    "Отоларинголог",
    "Невролог",
    "Психолог",
    "Інший"
  ];

  @override
  void initState() {
    super.initState();

    if (widget.visit != null) {
      diagnosisController.text = widget.visit!.diagnosis;
      selectedSpecialist = widget.visit!.type;

      selectedDate = DateTime.tryParse(widget.visit!.date);
      selectedTime = _parseTime(widget.visit!.time);
    }
  }

  TimeOfDay _parseTime(String timeStr) {
    final parts = timeStr.split(":");
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: "Виберіть дату",
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
      helpText: "Виберіть час",
    );

    if (picked != null) {
      setState(() => selectedTime = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.visit != null;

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
            title: Text(widget.visit == null ? "Новий візит" : "Редагування"),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
          ),
        ),
      ),


      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Вибір дати
            GestureDetector(
              onTap: pickDate,
              child: AbsorbPointer(
                child: TextFormField(
                  decoration: InputDecoration(
                    labelText: "Дата",
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  controller: TextEditingController(
                    text: selectedDate == null
                        ? ""
                        : "${selectedDate!.day.toString().padLeft(2, '0')}"
                        ".${selectedDate!.month.toString().padLeft(2, '0')}"
                        ".${selectedDate!.year}",
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Вибір часу
            GestureDetector(
              onTap: pickTime,
              child: AbsorbPointer(
                child: TextFormField(
                  decoration: InputDecoration(
                    labelText: "Час",
                    prefixIcon: const Icon(Icons.access_time),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  controller: TextEditingController(
                    text: selectedTime == null
                        ? ""
                        : "${selectedTime!.hour.toString().padLeft(2, '0')}:"
                        "${selectedTime!.minute.toString().padLeft(2, '0')}",
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Тип спеціаліста (dropdown)
            DropdownButtonFormField<String>(
              value: selectedSpecialist,
              decoration: InputDecoration(
                labelText: "Тип спеціаліста",
                prefixIcon: const Icon(Icons.medical_services),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: specialistTypes
                  .map((type) => DropdownMenuItem(
                value: type,
                child: Text(type),
              ))
                  .toList(),
              onChanged: (value) {
                setState(() => selectedSpecialist = value);
              },
            ),

            const SizedBox(height: 16),

            // Діагноз
            TextField(
              controller: diagnosisController,

              keyboardType: TextInputType.multiline, // Дозволяє всі символи

              textCapitalization: TextCapitalization.sentences,
              maxLines: null,

              decoration: InputDecoration(
                labelText: "Діагноз / рекомендації",
                alignLabelWithHint: true,
                prefixIcon: const Icon(Icons.note_alt),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),


            const SizedBox(height: 10),

            // Кнопка збереження
            GestureDetector(
              onTap: () async {
                if (selectedDate == null || selectedTime == null || selectedSpecialist == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Заповніть всі поля")),
                  );
                  return;
                }

                final visit = Visit(
                  id: widget.visit?.id,
                  userId: SessionManager.getUserId()!,
                  date: "${selectedDate!.year}-${selectedDate!.month}-${selectedDate!.day}",
                  time: "${selectedTime!.hour}:${selectedTime!.minute}",
                  type: selectedSpecialist!,
                  diagnosis: diagnosisController.text,
                );

                if (isEditing) {
                  await DatabaseHelper.instance.updateVisit(visit);
                } else {
                  await DatabaseHelper.instance.insertVisit(visit);
                }

                Navigator.pop(context);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                margin: const EdgeInsets.only(top: 20),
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
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      offset: Offset(0, 3),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    isEditing ? "Оновити" : "Зберегти",
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white,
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
}
