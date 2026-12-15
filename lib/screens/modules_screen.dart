
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/study_module.dart';
import '../providers/study_provider.dart';
import '../widgets/module_card.dart';
import 'add_module_screen.dart';

class ModulesScreen extends StatefulWidget {
  final List<StudyModule>? modules;

  const ModulesScreen({
    super.key,
    this.modules,
  });

  @override
  State<ModulesScreen> createState() => _ModulesScreenState();
}

class _ModulesScreenState extends State<ModulesScreen> {
  static const Color blue = Color(0xFF78A3C4);
  static const Color cream = Color(0xFFF4F1E7);
  static const Color brown = Color(0xFF684636);
  static const Color darkBrown = Color(0xFF3B201B);

  String searchText = '';
  String selectedPriority = 'Tous';

  final List<String> priorities = [
    'Tous',
    'Élevée',
    'Moyenne',
    'Faible',
  ];

  void openAddForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddModuleScreen(),
      ),
    );
  }

  void openEditForm(StudyModule module) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddModuleScreen(
          module: module,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final providerModules = context.watch<StudyProvider>().modules;

    final modules = widget.modules ?? providerModules;

    final filteredModules = modules.where((module) {
      final matchesSearch = module.title
          .toLowerCase()
          .contains(searchText.toLowerCase());

      final matchesPriority = selectedPriority == 'Tous' ||
          module.priority == selectedPriority;

      return matchesSearch && matchesPriority;
    }).toList();

    return Scaffold(
      backgroundColor: cream,

      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        title: const Text(
          'Mes modules',
          style: TextStyle(
            color: darkBrown,
            fontWeight: FontWeight.bold,
            fontSize: 23,
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: openAddForm,
        backgroundColor: brown,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un module'),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                'Organise tes révisions',
                style: TextStyle(
                  color: brown,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                onChanged: (value) {
                  setState(() {
                    searchText = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Rechercher un module...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: blue,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Filtrer par priorité',
                style: TextStyle(
                  color: darkBrown,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                children: priorities.map((priority) {
                  final selected = selectedPriority == priority;

                  return ChoiceChip(
                    label: Text(priority),
                    selected: selected,
                    selectedColor: blue,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : brown,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) {
                      setState(() {
                        selectedPriority = priority;
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Liste des modules',
                    style: TextStyle(
                      color: darkBrown,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    '${filteredModules.length} modules',
                    style: const TextStyle(
                      color: brown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Expanded(
                child: filteredModules.isEmpty
                    ? const Center(
                        child: Text(
                          'Aucun module disponible',
                          style: TextStyle(
                            color: brown,
                            fontSize: 16,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: filteredModules.length,
                        itemBuilder: (context, index) {
                          final module = filteredModules[index];

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: ModuleCard(
                                  module: module,
                                ),
                              ),

                              IconButton(
                                tooltip: 'Modifier',
                                onPressed: () {
                                  openEditForm(module);
                                },
                                icon: const Icon(
                                  Icons.edit,
                                  color: brown,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
