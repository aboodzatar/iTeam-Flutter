import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:newiteam/Data/models/request_model.dart';
import 'package:newiteam/Data/services/auth_service.dart';
import 'package:newiteam/IT_FactoryFiles/search.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:url_launcher/url_launcher.dart';

enum LostFound { ALL, Lost, Found }

class LostFoundTab extends StatefulWidget {
  const LostFoundTab({Key? key}) : super(key: key);

  @override
  State<LostFoundTab> createState() => _LostFoundTabState();
}

class _LostFoundTabState extends State<LostFoundTab> {
  List<ITFactoryRequestDto> items = [];
  List<ITFactoryRequestDto> filteredItems = [];
  String searchQuery = '';
  LostFound selectedLF = LostFound.ALL;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  void _fetchData() async {
    final authService = AuthService();
    final fetchedItems = await authService.fetchLostFoundItems('LostFound');

    setState(() {
      items = fetchedItems;
      filteredItems = fetchedItems;
      isLoading = false;
    });
  }

  void _filterList(String query, LostFound lf) {
    setState(() {
      searchQuery = query;
      selectedLF = lf;

      filteredItems =
          items.where((item) {
            final matchSearch =
                query.isEmpty ||
                item.title!.toLowerCase().contains(query.toLowerCase()) ||
                item.details!.toLowerCase().contains(query.toLowerCase());

            final matchesLF =
                lf == LostFound.ALL ||
                (item.isLost! ? LostFound.Lost : LostFound.Found) == lf;

            return matchSearch && matchesLF;
          }).toList();
    });
  }

  void _deleteItem(BuildContext context, int index) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Deleted Lost/Found Item #${index + 1}")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 2,
                    child: MySearchBar(
                      hintText: "Search lost/found items...",
                      onTextChanged: (text) => _filterList(text, selectedLF),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: DropdownButtonFormField<LostFound>(
                      value: selectedLF,
                      items:
                          LostFound.values.map((dept) {
                            return DropdownMenuItem<LostFound>(
                              value: dept,
                              child: Text(dept.name.toUpperCase()),
                            );
                          }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          _filterList(searchQuery, value);
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: "Lost or Found",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    return Card(
                      color: AppColors.lightGreen,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: AppColors.darkGreen,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text("Description: ${item.details}"),
                            const SizedBox(height: 4),
                            GestureDetector(
                              onTap: () async {
                                final url = Uri.parse(item.whatsAppLink!);
                                if (await canLaunchUrl(url)) {
                                  await launchUrl(
                                    url,
                                    mode: LaunchMode.externalApplication,
                                  );
                                } else {
                                  // Optionally show error
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: AppColors.red,
                                      content: Text(
                                        'Could not launch WhatsApp',
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Row(
                                children: [
                                  const Icon(
                                    FontAwesomeIcons.whatsapp,
                                    size: 16,
                                    color: AppColors.primaryGreen,
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'Contact Me',
                                    style: TextStyle(
                                      decoration:
                                          TextDecoration.underline, // Optional
                                      color: AppColors.primaryGreen,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color:
                                        item.isLost!
                                            ? Colors.red[100]
                                            : Colors.green[100],
                                  ),
                                  child: Text(
                                    item.isLost! ? "Lost" : "Found",
                                    style: TextStyle(
                                      color:
                                          item.isLost!
                                              ? AppColors.red
                                              : AppColors.primaryGreen,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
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
        );
  }
}
