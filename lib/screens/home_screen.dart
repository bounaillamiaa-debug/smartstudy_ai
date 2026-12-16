
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/study_module.dart';
import '../providers/study_provider.dart';

class AddEditModuleScreen extends StatefulWidget {
  final StudyModule? module;

  const AddEditModuleScreen({
    super.key,
    this.module,
  });

  @override
  State<AddEditModuleScreen> createState() =>
      _AddEditModuleScreenState();
}

class _AddEditModuleScreenState
    extends State<AddEditModuleScreen> {

  static const cream = Color(0xFFFFF7ED);
  static const brown = Color(0xFF713D20);
  static const darkBrown = Color(0xFF482719);
  static const lightBrown = Color(0xFFEBD9C5);
  static const blue = Color(0xFF65A9CE);

  final formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController durationController;
  final descriptionController = TextEditingController();

  int coefficient = 3;
  int masteryLevel = 2;
  DateTime? examDate;

  bool get isEditing => widget.module != null;

  @override
  void initState() {
    super.initState();

    final module = widget.module;

    titleController = TextEditingController(
      text: module?.title ?? '',
    );

    durationController = TextEditingController(
      text: module?.plannedMinutes.toString() ?? '',
    );

    coefficient = module?.coefficient ?? 3;
    masteryLevel = module?.masteryLevel ?? 2;
    examDate = module?.examDate;
  }

  @override
  void dispose() {
    titleController.dispose();
    durationController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  int get progress {
    int count = 1;

    if (titleController.text.trim().isNotEmpty) count++;
    if (examDate != null) count++;
    if (durationController.text.isNotEmpty) count++;
    if (coefficient > 0) count++;
    if (masteryLevel > 0) count++;

    return count;
  }

  String get priority {
    if (examDate == null) return 'À déterminer';

    final days = DateTime(
      examDate!.year,
      examDate!.month,
      examDate!.day,
    ).difference(DateTime.now()).inDays;

    int score = (5 - masteryLevel) * 2 + coefficient;

    if (days <= 7) {
      score += 3;
    } else if (days <= 14) {
      score += 2;
    }

    if (score >= 9) return 'Élevée';
    if (score >= 5) return 'Moyenne';

    return 'Faible';
  }

  String get masteryText {
    if (masteryLevel <= 1) return 'Très faible';
    if (masteryLevel == 2) return 'Faible';
    if (masteryLevel == 3) return 'Moyenne';
    if (masteryLevel == 4) return 'Bonne';
    return 'Excellente';
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> chooseDate() async {
    final now = DateTime.now();

    final result = await showDatePicker(
      context: context,
      initialDate: examDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 10),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: brown,
              surface: cream,
            ),
          ),
          child: child!,
        );
      },
    );

    if (result != null) {
      setState(() {
        examDate = result;
      });
    }
  }

  void resetForm() {
    setState(() {
      titleController.clear();
      durationController.clear();
      descriptionController.clear();

      coefficient = 3;
      masteryLevel = 2;
      examDate = null;
    });

    formKey.currentState?.reset();
  }

  void saveModule() {
    if (!formKey.currentState!.validate()) return;

    if (examDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez choisir la date du contrôle.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final provider = context.read<StudyProvider>();

    final module = StudyModule(
      id: widget.module?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: titleController.text.trim(),
      coefficient: coefficient,
      masteryLevel: masteryLevel,
      examDate: examDate!,
      plannedMinutes: int.parse(durationController.text),
    );

    if (isEditing) {
      provider.updateModule(module);
    } else {
      provider.addModule(module);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEditing
              ? 'Module modifié avec succès !'
              : 'Module ajouté avec succès !',
        ),
        backgroundColor: blue,
      ),
    );

    Navigator.pop(context);
  }

  Widget sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: brown, size: 23),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            title,
            style: const TextStyle(
              color: darkBrown,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
        const Text(
          ' *',
          style: TextStyle(color: Colors.red),
        ),
      ],
    );
  }

  InputDecoration decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: lightBrown),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: lightBrown),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: brown, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // EN-TETE
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: brown,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                Icons.arrow_back_ios_new,
                                color: brown,
                              ),
                              style: IconButton.styleFrom(
                                backgroundColor: cream,
                              ),
                            ),
                            const Icon(
                              Icons.school,
                              color: Colors.white,
                              size: 52,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Gestion des Modules',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    isEditing
                                        ? 'Modifiez un module'
                                        : 'Ajoutez un nouveau module',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.menu_book,
                              color: Colors.white,
                              size: 35,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // PROGRESSION
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Progression du formulaire',
                            style: TextStyle(
                              color: darkBrown,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '$progress/6',
                            style: const TextStyle(
                              color: darkBrown,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: progress / 6,
                          minHeight: 9,
                          backgroundColor: lightBrown,
                          valueColor:
                              const AlwaysStoppedAnimation(brown),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // AJOUTER / MODIFIER
                      Row(
                        children: [
                          Expanded(
                            child: modeButton(
                              Icons.add_circle,
                              'Ajouter',
                              !isEditing,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: modeButton(
                              Icons.edit,
                              'Modifier',
                              isEditing,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // NOM
                      sectionTitle(
                        Icons.menu_book,
                        'Nom du module',
                      ),

                      const SizedBox(height: 7),

                      TextFormField(
                        controller: titleController,
                        onChanged: (_) => setState(() {}),
                        decoration: decoration('Exemple : Algèbre'),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Le nom est obligatoire';
                          }
                          if (value.trim().length < 2) {
                            return 'Minimum 2 caractères';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 17),

                      // COEFFICIENT ET MAITRISE
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                sectionTitle(
                                  Icons.emoji_events,
                                  'Coefficient',
                                ),
                                const SizedBox(height: 7),
                                DropdownButtonFormField<int>(
                                 initialValue: coefficient,
                                  decoration: decoration('Coefficient'),
                                  items: List.generate(10, (index) {
                                    final value = index + 1;
                                    return DropdownMenuItem(
                                      value: value,
                                      child: Text('$value'),
                                    );
                                  }),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        coefficient = value;
                                      });
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                sectionTitle(
                                  Icons.bar_chart,
                                  'Niveau de maîtrise',
                                ),

                                const SizedBox(height: 8),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF4D5D2),
                                    borderRadius:
                                        BorderRadius.circular(15),
                                  ),
                                  child: Text(
                                    '$masteryLevel/5 | $masteryText',
                                    style: const TextStyle(
                                      color: darkBrown,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                Slider(
                                  value: masteryLevel.toDouble(),
                                  min: 1,
                                  max: 5,
                                  divisions: 4,
                                  activeColor: brown,
                                  inactiveColor: lightBrown,
                                  onChanged: (value) {
                                    setState(() {
                                      masteryLevel = value.round();
                                    });
                                  },
                                ),

                                const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '1 Très faible',
                                      style: TextStyle(fontSize: 9),
                                    ),
                                    Text(
                                      '5 Excellent',
                                      style: TextStyle(fontSize: 9),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      // DATE
                      sectionTitle(
                        Icons.calendar_month,
                        'Date du contrôle',
                      ),

                      const SizedBox(height: 7),

                      InkWell(
                        onTap: chooseDate,
                        child: InputDecorator(
                          decoration: decoration('Choisir une date'),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_month,
                                color: brown,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  examDate == null
                                      ? 'Sélectionner une date'
                                      : formatDate(examDate!),
                                  style: const TextStyle(
                                    color: darkBrown,
                                  ),
                                ),
                              ),
                              if (examDate != null)
                                const Icon(
                                  Icons.check_circle,
                                  color: blue,
                                  size: 19,
                                ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 17),

                      // DUREE
                      sectionTitle(
                        Icons.timer,
                        'Durée prévue (minutes)',
                      ),

                      const SizedBox(height: 7),

                      TextFormField(
                        controller: durationController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: decoration('Exemple : 60').copyWith(
                          suffixText: 'min',
                        ),
                        validator: (value) {
                          final duration = int.tryParse(value ?? '');

                          if (duration == null ||
                              duration <= 0 ||
                              duration > 1440) {
                            return 'Entrez une durée entre 1 et 1440 minutes';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 17),

                      // DESCRIPTION FACULTATIVE
                      Row(
                        children: const [
                          Icon(Icons.description, color: brown),
                          SizedBox(width: 9),
                          Text(
                            'Description (optionnelle)',
                            style: TextStyle(
                              color: darkBrown,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 7),

                      TextField(
                        controller: descriptionController,
                        maxLength: 200,
                        maxLines: 2,
                        decoration: decoration(
                          'Description du module...',
                        ),
                      ),

                      const SizedBox(height: 5),

                      // APERCU PRIORITE
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1E1CC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: lightBrown,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Color(0xFFE0A52C),
                                ),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    'Aperçu de la priorité',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: darkBrown,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: priority == 'Élevée'
                                        ? Colors.red.shade700
                                        : brown,
                                    borderRadius:
                                        BorderRadius.circular(15),
                                  ),
                                  child: Text(
                                    'Priorité $priority',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 8),

                            Text(
                              examDate == null
                                  ? 'Choisissez une date pour afficher la priorité.'
                                  : 'Ce module présente une priorité $priority selon sa maîtrise, son coefficient et la date du contrôle.',
                              style: const TextStyle(
                                color: darkBrown,
                                fontSize: 11,
                              ),
                            ),

                            const Divider(color: lightBrown),

                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                infoItem(
                                  Icons.school,
                                  titleController.text.isEmpty
                                      ? 'Module'
                                      : titleController.text,
                                ),
                                infoItem(
                                  Icons.numbers,
                                  'Coeff. : $coefficient',
                                ),
                                infoItem(
                                  Icons.bar_chart,
                                  'Maîtrise : $masteryLevel/5',
                                ),
                                infoItem(
                                  Icons.calendar_month,
                                  examDate == null
                                      ? 'Contrôle : --'
                                      : formatDate(examDate!),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // BOUTONS
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: resetForm,
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Réinitialiser'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: brown,
                                side: const BorderSide(color: brown),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: saveModule,
                              icon: const Icon(Icons.check_circle),
                              label: Text(
                                isEditing ? 'Modifier' : 'Enregistrer',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: brown,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // MESSAGE EN BAS
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: blue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.white,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Remplissez les champs pour enregistrer votre module !',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget modeButton(
    IconData icon,
    String label,
    bool selected,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: selected ? brown : cream,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: brown),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: selected ? Colors.white : brown,
            size: 19,
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : brown,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget infoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: brown),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: darkBrown,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
