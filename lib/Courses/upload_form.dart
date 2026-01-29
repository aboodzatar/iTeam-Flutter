import 'package:flutter/material.dart';
import 'package:newiteam/Data/services/auth_service.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/myappbar.dart';
import 'package:newiteam/home/mydrawer.dart';

class UploadFormPage extends StatefulWidget {
  const UploadFormPage({Key? key}) : super(key: key);

  @override
  State<UploadFormPage> createState() => _UploadFormPageState();
}

class _UploadFormPageState extends State<UploadFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _linkController = TextEditingController();
  final _whatsappController = TextEditingController();

  void _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      final requestData = {
        "title": _subjectController.text,
        "details": _descriptionController.text,
        "materialLink": _linkController.text,
        "whatsAppLink":
            _whatsappController.text.isEmpty ? null : _whatsappController.text,
        "requestType": "StudyMaterial",
        "status": "Pending",
        "createdAt": DateTime.now().toUtc().toIso8601String(),
      };

      final authService = AuthService();
      final success = await authService.submitITRequest(requestData);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Thank you for your contribution!"),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to send. Please try again."),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(),
      drawer: Mydrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                "Add Test Bank or Study Material",
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
              Text(
                "You can help students by uploading Test Bank or Study Material.",
                style: TextStyle(fontSize: 18, color: Colors.black87),
              ),

              const Text(
                "How to upload:\n"
                "- Upload your file to Google Drive\n"
                "- Make sure it's accessible to everyone\n"
                "- Copy the shareable link\n"
                "- If multiple files, put them in a folder and share the folder link",
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 20),

              // Subject Name
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(
                  labelText: "Subject Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter a subject name";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter a description";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Link
              TextFormField(
                controller: _linkController,
                decoration: const InputDecoration(
                  labelText: "Google Drive Link",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter a valid link";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // WhatsApp Number (Optional)
              TextFormField(
                controller: _whatsappController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "WhatsApp Number (Optional)",
                  hintText: "If you want your name mentioned",
                  border: const OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.lightBrightGreen,
                  elevation: 5,
                ),

                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text("Send", style: TextStyle(color: Colors.black)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
