import 'package:flutter/material.dart';
import 'package:clipboard/clipboard.dart';
import 'package:newiteam/Data/models/doctor.dart';
import 'package:newiteam/Data/services/api_service.dart';
import 'package:newiteam/Data/services/auth_service.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/myappbar.dart';
import 'package:newiteam/home/mydrawer.dart';

enum CourseDepartment { all, cs, cis, ai, ds, bit, cys }

class DoctorsEmailTab extends StatefulWidget {
  DoctorsEmailTab({super.key});

  @override
  State<DoctorsEmailTab> createState() => _DoctorsEmailTabState();
}

class _DoctorsEmailTabState extends State<DoctorsEmailTab> {
  late Future<List<Doctor>> futureDoctors;
  List<Doctor> allDoctors = [];

  @override
  void initState() {
    super.initState();
    final authService = AuthService();
    futureDoctors = ApiService(authService.dioWithAuth).fetchDoctors();
  }

  String searchText = '';
  String? selectedDepartment;

  final List<String> departments = ['ALL', 'CS', 'CIS', 'AI', 'BIT'];

  void _copyToClipboard(BuildContext context, String text) {
    FlutterClipboard.copy(text).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Email copied to clipboard"),
          backgroundColor: AppColors.primaryGreen,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredDoctors =
        allDoctors.where((doctor) {
          final matchesSearch =
              (doctor.name?.toLowerCase() ?? '').contains(
                searchText.toLowerCase(),
              ) ||
              (doctor.email?.toLowerCase() ?? '').contains(
                searchText.toLowerCase(),
              );
          final matchesDept =
              selectedDepartment == null ||
              selectedDepartment == 'ALL' ||
              doctor.department == selectedDepartment;

          return matchesSearch && matchesDept;
        }).toList();

    return Scaffold(
      appBar: MyAppBar(),
      drawer: Mydrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Doctors Emails',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,

              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: "Search doctors",
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),

                    onChanged: (value) => setState(() => searchText = value),
                  ),
                ),
                // Department Dropdown
                Expanded(
                  flex: 1,
                  child: DropdownButtonFormField<String>(
                    value: selectedDepartment ?? 'ALL',
                    items:
                        departments.map((dept) {
                          return DropdownMenuItem<String>(
                            value: dept,
                            child: Text(dept),
                          );
                        }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDepartment = value;
                      });
                    },
                    decoration: const InputDecoration(
                      labelText: "Department",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),

            // Search Field
            const SizedBox(height: 40),

            // Doctor Cards List
            Expanded(
              child: FutureBuilder<List<Doctor>>(
                future: futureDoctors,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  } else if (snapshot.hasData) {
                    final allDoctors = snapshot.data!;
                    final filteredDoctors =
                        allDoctors.where((doctor) {
                          final matchesSearch =
                              (doctor.name?.toLowerCase() ?? '').contains(
                                searchText.toLowerCase(),
                              ) ||
                              (doctor.email?.toLowerCase() ?? '').contains(
                                searchText.toLowerCase(),
                              );
                          final matchesDept =
                              selectedDepartment == null ||
                              selectedDepartment == 'ALL' ||
                              doctor.department == selectedDepartment;

                          return matchesSearch && matchesDept;
                        }).toList();

                    return ListView.builder(
                      itemCount: filteredDoctors.length,
                      itemBuilder: (context, index) {
                        final doctor = filteredDoctors[index];
                        return Card(
                          color: AppColors.lightGreen,
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  doctor.name ?? 'No Name',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.email,
                                      size: 16,
                                      color: AppColors.primaryGreen,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(doctor.email ?? 'No Email'),
                                    ),
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.primaryGreen,
                                      ),
                                      child: IconButton(
                                        icon: const Icon(
                                          Icons.content_copy,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                        onPressed:
                                            () => _copyToClipboard(
                                              context,
                                              doctor.email ?? '',
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.business,
                                      size: 16,
                                      color: AppColors.primaryGreen,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      doctor.department ?? 'Unknown Department',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  } else {
                    return const Text('No data available');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
