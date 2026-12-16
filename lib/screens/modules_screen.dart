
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
  static const Color lightBlue = Color(0xFFA9C7DF);
  static const Color cream = Color(0xFFF4F1E7);
  static const Color brown = Color(0xFF684636);
  static const Color darkBrown = Color(0xFF3B201B);

  final TextEditingController _searchController =
      TextEditingController();

  String searchText = '';
  String selectedPriority = 'Tous';

  bool isLoading = true;
  String? loadError;

  final List<String> priorities = [
    'Tous',
    'Élevée',
    'Moyenne',
    'Faible',
  ];

  // Liste des modules : Firestore ou liste fournie
  List<StudyModule> get allModules {
    if (widget.modules != null) {
      return widget.modules!;
    }

    return context.read<StudyProvider>().modules;
  }

  @override
  void initState() {
    super.initState();

    if (widget.modules == null) {
      _loadModules();
    } else {
      isLoading = false;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Charger les modules depuis Firestore
  Future<void> _loadModules() async {
    if (widget.modules != null) return;

    setState(() {
      isLoading = true;
      loadError = null;
    });

    try {
      await context.read<StudyProvider>().loadModules();

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = e.toString();
      });
    }
  }

  // Ouvrir le formulaire d'ajout
  void openAddForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddModuleScreen(),
      ),
    );
  }

  // Ouvrir le formulaire de modification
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

  // Supprimer un module
  Future<void> _deleteModule(StudyModule module) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Supprimer le module'),
          content: Text(
            'Voulez-vous vraiment supprimer "${module.title}" ?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Supprimer',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    try {
      await context.read<StudyProvider>().deleteModule(module.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Module supprimé avec succès.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la suppression : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Couleur selon la priorité
  Color _priorityColor(String p) {
    switch (p) {
      case 'Élevée':
        return const Color(0xFFC96B5B);
      case 'Moyenne':
        return const Color(0xFFE0A84F);
      case 'Faible':
        return const Color(0xFF7FA98A);
      default:
        return blue;
    }
  }

  // Icône selon la priorité
  IconData _priorityIcon(String p) {
    switch (p) {
      case 'Élevée':
        return Icons.local_fire_department_rounded;
      case 'Moyenne':
        return Icons.bolt_rounded;
      case 'Faible':
        return Icons.spa_rounded;
      default:
        return Icons.apps_rounded;
    }
  }

  int _countFor(String p) {
    return p == 'Tous'
        ? allModules.length
        : allModules.where((m) => m.priority == p).length;
  }

  // Recherche et filtrage
  List<StudyModule> get filteredModules {
    final q = searchText.trim().toLowerCase();

    return allModules.where((m) {
      final matchesSearch = m.title.toLowerCase().contains(q);

      final matchesPriority =
          selectedPriority == 'Tous' ||
          m.priority == selectedPriority;

      return matchesSearch && matchesPriority;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    // Écouter les changements de Provider
    final providerModules = context.watch<StudyProvider>().modules;

    final modules = widget.modules ?? providerModules;

    final q = searchText.trim().toLowerCase();

    final filtered = modules.where((m) {
      final matchesSearch = m.title.toLowerCase().contains(q);

      final matchesPriority =
          selectedPriority == 'Tous' ||
          m.priority == selectedPriority;

      return matchesSearch && matchesPriority;
    }).toList();

    return Scaffold(
      backgroundColor: cream,

      body: Column(
        children: [
          _buildHeader(context, modules),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPriorityChips(),
                  const SizedBox(height: 18),

                  _buildListTitle(filtered.length),
                  const SizedBox(height: 12),

                  Expanded(
                    child: isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: brown,
                            ),
                          )
                        : loadError != null
                            ? _buildErrorState()
                            : filtered.isEmpty
                                ? _buildEmptyState()
                                : ListView.separated(
                                    key: ValueKey(
                                      '$selectedPriority|$searchText',
                                    ),
                                    padding: const EdgeInsets.only(
                                      bottom: 100,
                                    ),
                                    physics:
                                        const BouncingScrollPhysics(),
                                    itemCount: filtered.length,
                                   separatorBuilder: (_, _)=>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) {
                                      final module = filtered[index];

                                      return TweenAnimationBuilder<double>(
                                        tween: Tween(
                                          begin: 0,
                                          end: 1,
                                        ),
                                        duration: Duration(
                                          milliseconds:
                                              300 + index.clamp(0, 6) * 60,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        builder: (
                                          context,
                                          value,
                                          child,
                                        ) {
                                          return Opacity(
                                            opacity: value,
                                            child: Transform.translate(
                                              offset: Offset(
                                                0,
                                                20 * (1 - value),
                                              ),
                                              child: child,
                                            ),
                                          );
                                        },
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: ModuleCard(
                                                module: module,
                                              ),
                                            ),

                                            Column(
                                              children: [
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

                                                IconButton(
                                                  tooltip: 'Supprimer',
                                                  onPressed: () {
                                                    _deleteModule(module);
                                                  },
                                                  icon: const Icon(
                                                    Icons.delete_outline,
                                                    color: Colors.red,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // Bouton d'ajout
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openAddForm,
        backgroundColor: brown,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un module'),
      ),
    );
  }

  // ---------- En-tête décoré ----------
  Widget _buildHeader(
    BuildContext context,
    List<StudyModule> modules,
  ) {
    final total = modules.length;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [blue, lightBlue],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x4078A3C4),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -40,
              right: -30,
              child: _circle(
                140,
                Colors.white.withValues(alpha: 0.15),
              ),
            ),

            Positioned(
              bottom: -30,
              left: -40,
              child: _circle(
                110,
                Colors.white.withValues(alpha: 0.12),
              ),
            ),

            Positioned(
              top: 60,
              right: 90,
              child: _circle(
                26,
                Colors.white.withValues(alpha: 0.2),
              ),
            ),

            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.auto_stories_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),

                        const SizedBox(width: 12),

                        const Expanded(
                          child: Text(
                            'Mes modules',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 26,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Organise tes révisions',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        _statPill(
                          Icons.layers_rounded,
                          '$total modules',
                        ),

                        const SizedBox(width: 8),

                        _statPill(
                          Icons.local_fire_department_rounded,
                          '${modules.where((m) => m.priority == 'Élevée').length} prioritaires',
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    _buildSearchField(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _statPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Recherche ----------
  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: darkBrown.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (v) {
          setState(() {
            searchText = v;
          });
        },
        textInputAction: TextInputAction.search,
        style: const TextStyle(color: darkBrown),
        decoration: InputDecoration(
          hintText: 'Rechercher un module...',
          hintStyle: TextStyle(
            color: brown.withValues(alpha: 0.5),
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: blue,
          ),
          suffixIcon: searchText.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: brown,
                  ),
                  onPressed: () {
                    _searchController.clear();

                    setState(() {
                      searchText = '';
                    });
                  },
                ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // ---------- Filtres ----------
  Widget _buildPriorityChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: priorities.map((p) {
          final selected = selectedPriority == p;
          final color = _priorityColor(p);

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedPriority = p;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: selected ? color : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: (selected ? color : darkBrown).withValues(
                        alpha: selected ? 0.35 : 0.06,
                      ),
                      blurRadius: selected ? 12 : 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      _priorityIcon(p),
                      size: 18,
                      color: selected ? Colors.white : color,
                    ),

                    const SizedBox(width: 6),

                    Text(
                      p,
                      style: TextStyle(
                        color: selected ? Colors.white : brown,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(width: 6),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.28)
                            : color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_countFor(p)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: selected ? Colors.white : color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ---------- Titre de liste ----------
  Widget _buildListTitle(int count) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 22,
          decoration: BoxDecoration(
            color: blue,
            borderRadius: BorderRadius.circular(4),
          ),
        ),

        const SizedBox(width: 10),

        const Expanded(
          child: Text(
            'Liste des modules',
            style: TextStyle(
              color: darkBrown,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: blue.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count module${count > 1 ? 's' : ''}',
            style: const TextStyle(
              color: brown,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  // ---------- État vide ----------
  Widget _buildEmptyState() {
    final hasFilters =
        searchText.isNotEmpty || selectedPriority != 'Tous';

    return Center(
      key: const ValueKey('empty'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              _circle(130, blue.withValues(alpha: 0.12)),
              _circle(90, blue.withValues(alpha: 0.2)),

              Icon(
                hasFilters
                    ? Icons.search_off_rounded
                    : Icons.inbox_rounded,
                size: 48,
                color: blue,
              ),
            ],
          ),

          const SizedBox(height: 16),

          Text(
            hasFilters
                ? 'Aucun résultat'
                : 'Aucun module disponible',
            style: const TextStyle(
              color: darkBrown,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            hasFilters
                ? 'Essaie une autre recherche ou un autre filtre.'
                : 'Tes modules apparaîtront ici.',
            style: const TextStyle(
              color: brown,
              fontSize: 14,
            ),
          ),

          if (hasFilters) ...[
            const SizedBox(height: 14),

            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                _searchController.clear();

                setState(() {
                  searchText = '';
                  selectedPriority = 'Tous';
                });
              },
              icon: const Icon(
                Icons.refresh_rounded,
                size: 18,
              ),
              label: const Text('Réinitialiser'),
            ),
          ],
        ],
      ),
    );
  }

  // ---------- Erreur de chargement ----------
  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off,
            color: brown,
            size: 45,
          ),

          const SizedBox(height: 12),

          const Text(
            'Impossible de charger les modules.',
            style: TextStyle(color: brown),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 10),

          ElevatedButton(
            onPressed: _loadModules,
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }
}
