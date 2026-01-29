import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:newiteam/Data/models/request_model.dart';
import 'package:newiteam/Data/services/auth_service.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/myappbar.dart';
import 'package:newiteam/home/mydrawer.dart';

enum FormType { exchangeCourse, lostFound, projectGroup }

class FormData {
  final FormType type;
  final String title;
  final String description;
  final String contact;
  final bool? isFound; // only for Lost & Found

  FormData({
    required this.type,
    required this.title,
    required this.description,
    required this.contact,
    this.isFound,
  });
}

class DynamicFormScreen extends StatefulWidget {
  const DynamicFormScreen({Key? key}) : super(key: key);

  @override
  State<DynamicFormScreen> createState() => _DynamicFormScreenState();
}

class _DynamicFormScreenState extends State<DynamicFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late FormType _selectedType;
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contactController = TextEditingController();
  bool _isLost = false;

  @override
  void initState() {
    super.initState();
    _selectedType = FormType.exchangeCourse;
  }

  void _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      final authService = AuthService();

      final String requestType;
      switch (_selectedType) {
        case FormType.exchangeCourse:
          requestType = "ExchangeCourses";
          break;
        case FormType.projectGroup:
          requestType = "ProjectTeam";
          break;
        case FormType.lostFound:
          requestType = "LostFound";
          break;
      }

      final requestData = {
        "title": _titleController.text,
        "details": _descriptionController.text,
        "whatsAppLink":
            _contactController.text.isEmpty ? null : _contactController.text,
        "requestType": requestType,
        "status": "Pending",
        "createdAt": DateTime.now().toUtc().toIso8601String(),
        "isLost": _selectedType == FormType.lostFound ? !_isLost : null,
      };

      final success = await authService.submitITRequest(requestData);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Submitted successfully'),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
        Navigator.pop(context); // Close the form
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to submit request'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String? normalizeWhatsAppInput(String input) {
    input = input.trim();

    // Already in wa.me format
    if (input.startsWith('https://wa.me/')) {
      return input;
    }

    // Remove non-numeric characters
    String digits = input.replaceAll(RegExp(r'\D'), '');

    if (digits.startsWith('0')) {
      // Jordanian format like 0790528268 → remove 0 and add 962
      digits = '962' + digits.substring(1);
    } else if (digits.startsWith('962')) {
      // Already has country code
    } else if (digits.startsWith('7')) {
      // Maybe user entered without 0 or country code
      digits = '962' + digits;
    } else if (digits.startsWith('+962')) {
      digits = digits.replaceFirst('+', '');
    }

    if (digits.length < 10 || digits.length > 15) {
      return null; // Invalid length
    }

    return 'https://wa.me/$digits';
  }

  Widget _buildLostFoundRadio() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Did you found or lost it?'),
        Row(
          children: [
            Radio<bool>(
              value: true,
              groupValue: _isLost,
              onChanged: (value) {
                setState(() {
                  _isLost = value!;
                });
              },
            ),
            const Text('Found it'),
            Radio<bool>(
              value: false,
              groupValue: _isLost,
              onChanged: (value) {
                setState(() {
                  _isLost = value!;
                });
              },
            ),
            const Text('Lost it'),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    String getTitleHint() {
      switch (_selectedType) {
        case FormType.exchangeCourse:
          return "Enter course name";
        case FormType.projectGroup:
          return "Enter project subject name";
        case FormType.lostFound:
          return "Enter lost/found item name";
      }
    }

    return Scaffold(
      appBar: MyAppBar(),
      drawer: Mydrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Dropdown to select form type
                DropdownButtonFormField<FormType>(
                  value: _selectedType,
                  decoration: const InputDecoration(labelText: 'Select Type'),
                  items: const [
                    DropdownMenuItem(
                      value: FormType.exchangeCourse,
                      child: Text('Exchange Course'),
                    ),
                    DropdownMenuItem(
                      value: FormType.lostFound,
                      child: Text('Lost & Found'),
                    ),
                    DropdownMenuItem(
                      value: FormType.projectGroup,
                      child: Text('Project Group'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedType = value!;
                    });
                  },
                ),

                const SizedBox(height: 16),

                // Title Field
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    hintText: getTitleHint(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Description Field
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Enter details here',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a description';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Conditional: Lost & Found Status
                if (_selectedType == FormType.lostFound) _buildLostFoundRadio(),

                const SizedBox(height: 16),

                // WhatsApp Contact Field
                TextFormField(
                  controller: _contactController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'WhatsApp Contact',
                    hintText: 'e.g. +962790528268 or 0790528268',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a WhatsApp number or link';
                    }

                    final normalized = normalizeWhatsAppInput(value);
                    if (normalized == null) {
                      return 'Invalid phone number or format';
                    }

                    return null;
                  },
                  onChanged: (value) {
                    final normalized = normalizeWhatsAppInput(value);
                    if (normalized != null) {
                      _contactController.value = TextEditingValue(
                        text: normalized,
                        selection: TextSelection.collapsed(
                          offset: normalized.length,
                        ),
                      );
                    }
                  },
                ),

                const SizedBox(height: 24),

                // Submit Button
                ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.lightGreen,
                  ),
                  child: Text('Submit'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
