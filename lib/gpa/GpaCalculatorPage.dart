import 'package:flutter/material.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/myappbar.dart';
import 'package:newiteam/home/mydrawer.dart';

class GpaCalculatorScreen extends StatefulWidget {
  const GpaCalculatorScreen({super.key});

  @override
  State<GpaCalculatorScreen> createState() => _GpaCalculatorScreenState();
}

class _GpaCalculatorScreenState extends State<GpaCalculatorScreen> {
  final _lastGpaController = TextEditingController(text: '0');
  final _lastHoursController = TextEditingController(text: '0');

  List<SubjectCard> subjects = [SubjectCard(index: 1), SubjectCard(index: 2)];

  void _addSubject() {
    setState(() {
      subjects.add(SubjectCard(index: subjects.length + 1));
    });
  }

  void _removeSubject() {
    if (subjects.isNotEmpty) {
      setState(() {
        subjects.removeLast();
      });
    }
  }

  void _calculateGpa() {
    double totalPoints = 0;
    int totalHours = 0;
    double semesterPoints = 0;
    int semesterHours = 0;

    final lastGpa = double.tryParse(_lastGpaController.text) ?? 0;
    final lastHours = int.tryParse(_lastHoursController.text) ?? 0;

    totalPoints += lastGpa * lastHours;
    totalHours += lastHours;

    for (var subject in subjects) {
      final grade = subject.gradeMap[subject.grade];
      final hours = subject.hours;
      if (grade == null || hours == 0) continue;

      if (subject.restudied && subject.lastGrade != null) {
        final last = subject.gradeMap[subject.lastGrade!] ?? 0;
        totalPoints -= last * hours;
        totalHours -= hours;
      }

      totalPoints += grade * hours;
      totalHours += hours;
      semesterPoints += grade * hours;
      semesterHours += hours;
    }

    final overallGpa = totalHours > 0 ? (totalPoints / totalHours) : 0;
    final semesterGpa =
        semesterHours > 0 ? (semesterPoints / semesterHours) : 0;

    String result;
    if (overallGpa >= 3.65) {
      result = "Excellent";
    } else if (overallGpa >= 3.00) {
      result = "Very good";
    } else if (overallGpa >= 2.50) {
      result = "Good";
    } else if (overallGpa >= 2.00) {
      result = "Acceptable";
    } else {
      result = "Weak";
    }

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Your Result"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Overall GPA: ${overallGpa.toStringAsFixed(2)}"),
                Text("Semester GPA: ${semesterGpa.toStringAsFixed(2)}"),
                Text("Rate: $result"),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(),
      drawer: Mydrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Calculate your GPA",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "You can calculate your semester and cumulative GPA and know your grade.",
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _lastGpaController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "All GPA"),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _lastHoursController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "All Hours"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...subjects.map((s) => s),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _addSubject,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.lightBrightGreen,
                    elevation: 5,
                  ),
                  child: const Text("+ Add Subject"),
                ),
                const SizedBox(width: 30),
                ElevatedButton(
                  onPressed: _removeSubject,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.lightBrightGreen,
                    elevation: 5,
                  ),
                  child: const Text("- Remove Subject"),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Center(
              child: ElevatedButton(
                onPressed: _calculateGpa,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.lightBrightGreen,
                  elevation: 5,
                ),
                child: const Text("Calculate"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SubjectCard extends StatefulWidget {
  final int index;

  SubjectCard({super.key, required this.index});

  final Map<String, double> gradeMap = {
    "A": 4.0,
    "A-": 3.75,
    "B+": 3.5,
    "B": 3.0,
    "B-": 2.75,
    "C+": 2.5,
    "C": 2.0,
    "C-": 1.75,
    "D+": 1.5,
    "D": 1.25,
    "D-": 1.0,
    "F": 0.5,
  };

  String grade = "A";
  int hours = 3;
  bool restudied = false;
  String? lastGrade;

  @override
  State<SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<SubjectCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      color: AppColors.lightGreen,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Subject-${widget.index}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Grade"),
              value: widget.grade,
              items:
                  widget.gradeMap.keys
                      .map(
                        (grade) =>
                            DropdownMenuItem(value: grade, child: Text(grade)),
                      )
                      .toList(),
              onChanged: (val) => setState(() => widget.grade = val ?? "A"),
            ),
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(labelText: "Hours"),
              value: widget.hours,
              items:
                  List.generate(9, (index) => index + 1)
                      .map(
                        (h) => DropdownMenuItem(
                          value: h,
                          child: Text(h.toString()),
                        ),
                      )
                      .toList(),
              onChanged: (val) => setState(() => widget.hours = val ?? 3),
            ),
            Row(
              children: [
                const Text("Repeated? "),
                Radio(
                  value: true,
                  groupValue: widget.restudied,
                  onChanged:
                      (val) => setState(() => widget.restudied = val as bool),
                ),
                const Text("Yes"),
                Radio(
                  value: false,
                  groupValue: widget.restudied,
                  onChanged:
                      (val) => setState(() => widget.restudied = val as bool),
                ),
                const Text("No"),
              ],
            ),
            if (widget.restudied)
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: "Last Grade"),
                value: widget.lastGrade,
                items:
                    widget.gradeMap.keys
                        .where((g) => g.compareTo("C+") >= 0)
                        .map(
                          (grade) => DropdownMenuItem(
                            value: grade,
                            child: Text(grade),
                          ),
                        )
                        .toList(),
                onChanged: (val) => setState(() => widget.lastGrade = val),
              ),
          ],
        ),
      ),
    );
  }
}
