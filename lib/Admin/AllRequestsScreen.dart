import 'package:flutter/material.dart';
import 'package:newiteam/Data/models/request_model.dart';
import 'package:newiteam/Data/services/auth_service.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/myappbar.dart';
import 'package:newiteam/home/mydrawer.dart';
import 'package:url_launcher/url_launcher.dart';

class AllRequestsScreen extends StatefulWidget {
  const AllRequestsScreen({super.key});

  @override
  State<AllRequestsScreen> createState() => _AllRequestsScreenState();
}

class _AllRequestsScreenState extends State<AllRequestsScreen> {
  List<ITFactoryRequestDto> _requests = [];
  late List<ITFactoryRequestDto> _filteredRequests = [];
  bool _loading = true;
  final authService = AuthService();
  final Map<int, _RequestEditState> _editStates = {};

  String _selectedStatusFilter = 'ALL'; // New filter state

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    try {
      final data = await authService.fetchAllITFactoryRequests();
      setState(() {
        _requests = data;
        _filteredRequests = data; // Initialize filtered list
        _loading = false;
      });
    } catch (e) {
      print("Error: $e");
    }
  }

  Future<void> _updateStatus(int id) async {
    final editState = _editStates[id];
    if (editState == null) return;

    final success = await authService.updateRequestStatus(
      id,
      editState.status,
      adminNotes: editState.notes,
    );

    if (success) {
      setState(() {
        final index = _requests.indexWhere((r) => r.id == id);
        if (index != -1) {
          _requests[index] = ITFactoryRequestDto(
            id: _requests[index].id,
            userId: _requests[index].userId,
            requestType: _requests[index].requestType,
            title: _requests[index].title,
            details: _requests[index].details,
            whatsAppLink: _requests[index].whatsAppLink,
            status: editState.status,
            createdAt: _requests[index].createdAt,
            adminNotes: editState.notes,
            isLost: _requests[index].isLost,
            materialLink: _requests[index].materialLink,
          );
          _editStates[id] = _RequestEditState(
            status: editState.status,
            notes: editState.notes,
            changed: false,
          );
          _applyFilter(); // Refresh filter after update
        }
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to update status")));
    }
  }

  void _applyFilter() {
    if (_selectedStatusFilter == 'ALL') {
      _filteredRequests = List.from(_requests);
    } else {
      _filteredRequests =
          _requests
              .where(
                (req) =>
                    req.status?.toLowerCase() ==
                    _selectedStatusFilter.toLowerCase(),
              )
              .toList();
    }
    setState(() {}); // Update UI
  }

  Color getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
        return AppColors.primaryGreen;
      case 'rejected':
        return AppColors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(),
      drawer: Mydrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Manage IT Factory Requests",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Review and update the status of all submitted requests below.",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),

            // === Delete Button + Status Filter Dropdown ===
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Status Filter Dropdown
                DropdownButton<String>(
                  value: _selectedStatusFilter,
                  items: const [
                    DropdownMenuItem(value: 'ALL', child: Text('All')),
                    DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                    DropdownMenuItem(
                      value: 'Approved',
                      child: Text('Approved'),
                    ),
                    DropdownMenuItem(
                      value: 'Rejected',
                      child: Text('Rejected'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedStatusFilter = value!;
                      _applyFilter(); // Apply new filter
                    });
                  },
                ),

                // Delete All Rejected Button
                ElevatedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder:
                          (context) => AlertDialog(
                            title: const Text("Confirm Deletion"),
                            content: const Text(
                              "Are you sure you want to delete all rejected requests?",
                            ),
                            actions: [
                              TextButton(
                                child: const Text("Cancel"),
                                onPressed:
                                    () => Navigator.of(context).pop(false),
                              ),
                              TextButton(
                                child: const Text(
                                  "Delete",
                                  style: TextStyle(color: AppColors.red),
                                ),
                                onPressed:
                                    () => Navigator.of(context).pop(true),
                              ),
                            ],
                          ),
                    );
                    if (confirm == true) {
                      final success =
                          await authService.deleteAllRejectedRequests();
                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("All rejected requests deleted."),
                          ),
                        );
                        _fetchRequests(); // Refresh list
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Failed to delete rejected requests.",
                            ),
                          ),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.delete_forever, color: Colors.white),
                  label: const Text(
                    "Delete All Rejected",
                    style: TextStyle(color: AppColors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // === Request List ===
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_filteredRequests.isEmpty)
              const Center(child: Text("No requests match the current filter."))
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _filteredRequests.length,
                  itemBuilder: (context, index) {
                    final r = _filteredRequests[index];
                    _editStates.putIfAbsent(
                      r.id!,
                      () => _RequestEditState(
                        status: r.status ?? "Pending",
                        notes: r.adminNotes ?? "",
                      ),
                    );
                    final editState = _editStates[r.id!]!;

                    return Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: getStatusColor(r.status).withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  r.requestType ?? "Unknown",
                                  style: TextStyle(
                                    color: AppColors.darkGreen,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: getStatusColor(
                                      r.status,
                                    ).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    r.status ?? "Unknown",
                                    style: TextStyle(
                                      color: getStatusColor(r.status),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              r.title ?? "Untitled",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Details: ${r.details}",
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 12),
                            if (r.whatsAppLink != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: TextButton.icon(
                                  onPressed:
                                      () =>
                                          launchUrl(Uri.parse(r.whatsAppLink!)),
                                  icon: const Icon(Icons.open_in_new, size: 16),
                                  label: Text(
                                    "Open WhatsApp Link : ${r.whatsAppLink}",
                                  ),
                                ),
                              ),
                            Row(
                              children: [
                                const Text(
                                  "Status: ",
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(width: 8),
                                DropdownButton<String>(
                                  value: editState.status,
                                  items:
                                      ["Pending", "Approved", "Rejected"]
                                          .map(
                                            (status) => DropdownMenuItem(
                                              value: status,
                                              child: Text(status),
                                            ),
                                          )
                                          .toList(),
                                  onChanged: (newStatus) {
                                    if (newStatus != null &&
                                        newStatus != r.status) {
                                      setState(() {
                                        editState.status = newStatus;
                                        editState.changed = true;
                                      });
                                    }
                                  },
                                  underline: Container(),
                                  dropdownColor: Colors.white,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: TextEditingController.fromValue(
                                TextEditingValue(
                                  text: editState.notes,
                                  selection: TextSelection.collapsed(
                                    offset: editState.notes.length,
                                  ),
                                ),
                              ),
                              maxLines: 2,
                              decoration: InputDecoration(
                                labelText: "Admin Notes",
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  editState.notes = value;
                                  editState.changed = true;
                                });
                              },
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                onPressed:
                                    editState.changed
                                        ? () => _updateStatus(r.id!)
                                        : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.lightBrightGreen,
                                  elevation: 4,
                                ),
                                child: const Text("Apply"),
                              ),
                            ),
                            if (r.requestType?.toLowerCase() == 'lostfound')
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  "Is Lost: ${r.isLost == true ? "Yes" : "No"}",
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            if (r.requestType?.toLowerCase() ==
                                    'studymaterial' &&
                                r.materialLink != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: TextButton.icon(
                                  onPressed: () async {
                                    final url = Uri.parse(r.materialLink!);
                                    if (await canLaunchUrl(url)) {
                                      await launchUrl(url);
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('Could not launch URL'),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.link),
                                  label: const Text(
                                    "Open Material Link",
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RequestEditState {
  String status;
  String notes;
  bool changed;

  _RequestEditState({
    required this.status,
    this.notes = '',
    this.changed = false,
  });
}
