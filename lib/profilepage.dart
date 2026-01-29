import 'package:flutter/material.dart';
import 'package:newiteam/Data/models/update_user_model.dart';
import 'package:newiteam/Data/models/user_model.dart';
import 'package:newiteam/Data/models/request_model.dart';
import 'package:newiteam/IT_FactoryFiles/itfactory.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/myappbar.dart';
import 'package:newiteam/home/mydrawer.dart';
import 'package:newiteam/Data/services/auth_service.dart';
import 'package:newiteam/Data/token_util.dart';
import 'package:newiteam/start/login.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<UserProfile> futureProfile;
  final AuthService authService = AuthService();
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();
  String? fullName;
  String? username;
  String? major;
  String? skills;
  final List<String> majors = ['CS', 'CIS', 'CYS', 'AI', 'DS', 'BIT'];

  List<ITFactoryRequestDto> myRequests = [];
  bool isLoadingRequests = true;

  @override
  void initState() {
    super.initState();
    futureProfile = _fetchProfile();
    _loadMyRequests();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final directory = await getApplicationDocumentsDirectory();

    final files = directory.listSync();

    for (var file in files) {
      if (file is File &&
          ['.png', '.jpg', '.jpeg'].contains(extension(file.path))) {
        setState(() {
          _profileImage = file;
        });
        break;
      }
    }
  }

  Future<void> _pickAndSaveImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile == null) return;

    final directory = await getApplicationDocumentsDirectory();
    final fileName = basename(pickedFile.path);
    final savedImage = await File(
      pickedFile.path,
    ).copy('${directory.path}/$fileName');

    setState(() {
      _profileImage = savedImage;
    });
  }

  Future<UserProfile> _fetchProfile() async {
    final profile = await authService.getProfile();
    if (profile != null) {
      setState(() {
        fullName = profile.fullName;
        username = profile.username;
        major = profile.major;
        skills = profile.skills;
      });
      return profile;
    }

    final token = await authService.getToken();
    if (token != null) {
      return UserProfile(
        fullName: TokenUtil.getClaim(token, 'FullName') ?? "Unknown",
        username: TokenUtil.getClaim(token, 'Username') ?? "Unknown",
        major: TokenUtil.getClaim(token, 'Major') ?? "Not Set",
        skills: TokenUtil.getClaim(token, 'Skills') ?? "",
      );
    }

    return UserProfile(
      fullName: "Guest",
      username: "guest_user",
      major: "None",
      skills: "",
    );
  }

  void _loadMyRequests() async {
    final requests = await authService.fetchMyRequests();
    setState(() {
      myRequests = requests;
      isLoadingRequests = false;
    });
  }

  void _showEditProfileDialog(BuildContext context) {
    final nameController = TextEditingController(text: fullName);
    final descController = TextEditingController(text: skills);
    String selectedMajor = majors.contains(major) ? major! : majors.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: Container(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Edit Profile",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: "Full Name",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    enabled: false,
                    controller: TextEditingController(text: username),
                    decoration: const InputDecoration(
                      labelText: "Username",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedMajor,
                    items:
                        majors
                            .map(
                              (m) => DropdownMenuItem(value: m, child: Text(m)),
                            )
                            .toList(),
                    onChanged: (val) => selectedMajor = val ?? selectedMajor,
                    decoration: const InputDecoration(
                      labelText: "Major",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: "About Me / Skills",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () async {
                      setState(() {
                        fullName = nameController.text;
                        major = selectedMajor;
                        skills = descController.text;
                      });

                      final updateModel = UpdateUserModel(
                        fullName: nameController.text,
                        major: selectedMajor,
                        skills: descController.text,
                      );

                      final success = await authService.updateUserInfo(
                        updateModel,
                      );
                      if (success) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: AppColors.primaryGreen,
                            content: Text("Profile updated successfully"),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Failed to update profile"),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.save, color: Colors.black87),
                    label: const Text("Save Changes"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.lightBrightGreen,
                      elevation: 5,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final oldPassController = TextEditingController();
    final newPass1Controller = TextEditingController();
    final newPass2Controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Change Password",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: oldPassController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Old Password",
                      border: OutlineInputBorder(),
                    ),
                    validator:
                        (value) =>
                            value == null || value.isEmpty ? "Required" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: newPass1Controller,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "New Password",
                      border: OutlineInputBorder(),
                    ),
                    validator:
                        (value) =>
                            value == null || value.isEmpty ? "Required" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: newPass2Controller,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Confirm New Password",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return "Required";
                      if (value != newPass1Controller.text)
                        return "Passwords do not match";
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        final success = await authService.changePassword(
                          oldPassController.text,
                          newPass1Controller.text,
                        );
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: AppColors.primaryGreen,
                              content: Text("Password changed successfully!"),
                            ),
                          );
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => Login()),
                            (route) => false,
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Failed to change password. Try again.",
                              ),
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.lock_reset, color: Colors.black87),
                    label: const Text("Update Password"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.lightBrightGreen,
                      elevation: 5,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(),
      drawer: Mydrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<UserProfile>(
          future: futureProfile,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text("${snapshot.error}"));
            } else if (!snapshot.hasData) {
              return const Center(child: Text("No profile found."));
            }

            final profile = snapshot.data!;

            return ListView(
              children: [
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  color: AppColors.lightGreen,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: _pickAndSaveImage,
                              child:
                                  _profileImage != null
                                      ? CircleAvatar(
                                        radius: 24,
                                        backgroundImage: FileImage(
                                          _profileImage!,
                                        ),
                                      )
                                      : CircleAvatar(
                                        radius: 24,
                                        child: Icon(
                                          Icons.person,
                                          color: AppColors.darkGreen,
                                        ),
                                        backgroundColor: Colors.white,
                                      ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              "Profile Info",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        Text("Full Name: ${profile.fullName}"),
                        Text("Username: ${profile.username}"),
                        Text("Major: ${profile.major}"),
                        Text("About Me: ${profile.skills ?? "N/A"}"),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.lightBrightGreen,
                              elevation: 10,
                            ),
                            onPressed: () => _showEditProfileDialog(context),
                            icon: const Icon(Icons.edit, color: Colors.black87),
                            label: const Text(
                              "Edit Profile",
                              style: TextStyle(color: Colors.black87),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  color: AppColors.lightGreen,
                  child: ListTile(
                    title: const Text("Update Password"),
                    subtitle: const Text("Change your account password"),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                    ),
                    onTap: () => _showChangePasswordDialog(context),
                  ),
                ),
                const SizedBox(height: 24),
                // My Requests Section
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  color: AppColors.lightGreen,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "My Requests",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        isLoadingRequests
                            ? const Center(child: CircularProgressIndicator())
                            : myRequests.isEmpty
                            ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("No requests submitted yet."),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ItFactory(),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.lightBrightGreen,
                                    elevation: 4,
                                  ),
                                  icon: const Icon(
                                    Icons.add,
                                    color: Colors.black,
                                  ),
                                  label: const Text(
                                    "add a New Request",
                                    style: TextStyle(color: Colors.black),
                                  ),
                                ),
                              ],
                            )
                            : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: myRequests.length,
                              itemBuilder: (context, index) {
                                final req = myRequests[index];
                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  color: AppColors.lightBrightGreen,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          req.title ?? "Untitled",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: AppColors.darkGreen,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text("Type: ${req.requestType}"),
                                        const SizedBox(height: 6),
                                        Text("Details: ${req.details}"),
                                        const SizedBox(height: 10),

                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                color: () {
                                                  switch (req.status
                                                      ?.toLowerCase()) {
                                                    case 'pending':
                                                      return Colors.orange;
                                                    case 'approved':
                                                      return AppColors
                                                          .primaryGreen;
                                                    case 'rejected':
                                                      return AppColors.red;
                                                    default:
                                                      return Colors.grey[300];
                                                  }
                                                }(),
                                              ),
                                              child: Text(
                                                req.status ?? "Unknown",
                                                style: const TextStyle(
                                                  color: AppColors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),

                                        if (req.adminNotes != null &&
                                            req.adminNotes != 'string' &&
                                            req.adminNotes != '')
                                          Text(
                                            "Admin Notes: ${req.adminNotes}",
                                            style: const TextStyle(
                                              color: AppColors.primaryGreen,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        const SizedBox(height: 8),

                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: IconButton(
                                            onPressed: () async {
                                              final confirmed = await showDialog<
                                                bool
                                              >(
                                                context: context,
                                                builder:
                                                    (context) => AlertDialog(
                                                      title: const Text(
                                                        "Confirm Deletion",
                                                      ),
                                                      content: const Text(
                                                        "Are you sure you want to delete this request?",
                                                      ),
                                                      actions: [
                                                        TextButton(
                                                          child: const Text(
                                                            "Cancel",
                                                          ),
                                                          onPressed:
                                                              () =>
                                                                  Navigator.of(
                                                                    context,
                                                                  ).pop(false),
                                                        ),
                                                        TextButton(
                                                          child: const Text(
                                                            "Delete",
                                                            style: TextStyle(
                                                              color:
                                                                  AppColors.red,
                                                            ),
                                                          ),
                                                          onPressed:
                                                              () =>
                                                                  Navigator.of(
                                                                    context,
                                                                  ).pop(true),
                                                        ),
                                                      ],
                                                    ),
                                              );

                                              if (confirmed == true) {
                                                final success =
                                                    await authService
                                                        .deleteRequestById(
                                                          req.id!,
                                                        );
                                                if (success) {
                                                  setState(() {
                                                    myRequests.removeAt(index);
                                                  });
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        "Request deleted successfully",
                                                      ),
                                                      backgroundColor:
                                                          AppColors
                                                              .primaryGreen,
                                                    ),
                                                  );
                                                } else {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        "Failed to delete request",
                                                      ),
                                                      backgroundColor:
                                                          Colors.red,
                                                    ),
                                                  );
                                                }
                                              }
                                            },
                                            icon: const Icon(
                                              Icons.delete,
                                              color: AppColors.red,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
