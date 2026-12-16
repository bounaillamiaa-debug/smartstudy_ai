
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/study_module.dart';
import '../providers/study_provider.dart';

class AddModuleScreen extends StatefulWidget {
  final StudyModule? module;

  const AddModuleScreen({super.key, this.module});

  @override
  State<AddModuleScreen> createState() => _AddModuleScreenState();
}

class _AddModuleScreenState extends State<AddModuleScreen> {
  static const Color blue = Color(0xFF78A3C4);
  static const Color cream = Color(0xFFF4F1E7);
  static const Color brown = Color(0xFF684636);
  static const Color darkBrown = Color(0xFF3B201B);

  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _coefficientController = TextEditingController();
  final _minutesController = TextEditingController();

  int _masteryLevel = 3;
  DateTime? _examDate;

  bool _isSaving = false;
  bool _isDeleting = false;

  bool get isEditing => widget.module != null;

  final List<String> _masteryLabels = [
    'Faible',
    'Moyen',
    'Bon',
    'Très bon',
    'Excellent',
  ];

  String get _masteryDescription {
    return _masteryLabels[_masteryLevel - 1];
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  // Vérifier si l'utilisateur a réellement modifié le module
  bool get _hasChanges {
    if (!isEditing) return true;

    final oldModule = widget.module!;

    final oldDate = DateTime(
      oldModule.examDate.year,
      oldModule.examDate.month,
      oldModule.examDate.day,
    );

    final newDate = _examDate == null
        ? null
        : DateTime(
            _examDate!.year,
            _examDate!.month,
            _examDate!.day,
          );

    return _titleController.text.trim() != oldModule.title ||
        int.tryParse(_coefficientController.text) !=
            oldModule.coefficient ||
        _masteryLevel != oldModule.masteryLevel ||
        newDate != oldDate ||
        int.tryParse(_minutesController.text) !=
            oldModule.plannedMinutes;
  }

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      final module = widget.module!;

      _titleController.text = module.title;
      _coefficientController.text =
          module.coefficient.toString();
      _minutesController.text =
          module.plannedMinutes.toString();

      _masteryLevel = module.masteryLevel.clamp(1, 5);
      _examDate = module.examDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _coefficientController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  // Sélectionner une date
  Future<void> _selectDate(
    FormFieldState<DateTime> field,
  ) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _examDate != null &&
              !_examDate!.isBefore(_today)
          ? _examDate!
          : _today,
      firstDate: _today,
      lastDate: DateTime(2100),
    );

    if (selectedDate != null) {
      setState(() {
        _examDate = selectedDate;
      });

      field.didChange(selectedDate);
    }
  }

  // Ajouter ou modifier un module
  Future<void> _saveModule() async {
    if (_isSaving || _isDeleting) return;

    // Vérifier la validation du formulaire
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Ne rien enregistrer si aucune modification
    if (isEditing && !_hasChanges) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucune modification détectée.'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final provider = context.read<StudyProvider>();

    final module = StudyModule(
      id: widget.module?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      coefficient: int.parse(
        _coefficientController.text,
      ),
      masteryLevel: _masteryLevel,
      examDate: _examDate!,
      plannedMinutes: int.parse(
        _minutesController.text,
      ),
    );

    try {
      if (isEditing) {
        await provider.updateModule(module);
      } else {
        await provider.addModule(module);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Module modifié avec succès.'
                : 'Module ajouté avec succès.',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Erreur lors de l’enregistrement : $e',
          ),
          backgroundColor: Colors.red,
        ),
      );

      setState(() {
        _isSaving = false;
      });
    }
  }

  // Supprimer le module
  Future<void> _deleteCurrentModule() async {
    if (!isEditing || _isSaving || _isDeleting) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Supprimer le module'),
          content: Text(
            'Voulez-vous vraiment supprimer '
            '"${widget.module!.title}" ?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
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

    setState(() {
      _isDeleting = true;
    });

    try {
      await context.read<StudyProvider>().deleteModule(
        widget.module!.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Module supprimé avec succès.'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Erreur lors de la suppression : $e',
          ),
          backgroundColor: Colors.red,
        ),
      );

      setState(() {
        _isDeleting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,

      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: darkBrown,
        ),
        title: Text(
          isEditing
              ? 'Modifier un module'
              : 'Ajouter un module',
          style: const TextStyle(
            color: darkBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (isEditing)
            IconButton(
              tooltip: 'Supprimer le module',
              onPressed: _isDeleting || _isSaving
                  ? null
                  : _deleteCurrentModule,
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
            ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('Nom du module'),

              TextFormField(
                controller: _titleController,
                maxLength: 20,
                decoration: _inputDecoration(
                  'Ex. : Machine Learning',
                  Icons.menu_book,
                ),
                validator: (value) {
                  final title = value?.trim() ?? '';

                  if (title.isEmpty) {
                    return 'Le nom du module est obligatoire.';
                  }

                  if (title.length > 20) {
                    return 'Le nom ne doit pas dépasser 20 caractères.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              _buildLabel('Coefficient (1 à 10)'),

              TextFormField(
                controller: _coefficientController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration(
                  'Ex. : 3',
                  Icons.numbers,
                ),
                validator: (value) {
                  final number = int.tryParse(value ?? '');

                  if (number == null) {
                    return 'Saisissez un nombre entier.';
                  }

                  if (number < 1 || number > 10) {
                    return 'Le coefficient doit être entre 1 et 10.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              _buildLabel('Niveau de maîtrise'),

              Text(
                '$_masteryLevel / 5 - $_masteryDescription',
                style: const TextStyle(
                  color: brown,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              Slider(
                value: _masteryLevel.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                activeColor: blue,
                label: _masteryDescription,
                onChanged: (value) {
                  setState(() {
                    _masteryLevel = value.round();
                  });
                },
              ),

              const SizedBox(height: 20),

              _buildLabel('Date du contrôle'),

              FormField<DateTime>(
                initialValue: _examDate,
                validator: (value) {
                  if (value == null) {
                    return 'La date du contrôle est obligatoire.';
                  }

                  final selectedDay = DateTime(
                    value.year,
                    value.month,
                    value.day,
                  );

                  if (selectedDay.isBefore(_today)) {
                    return 'La date doit être aujourd’hui ou future.';
                  }

                  return null;
                },
                builder: (field) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => _selectDate(field),
                        child: InputDecorator(
                          decoration: _inputDecoration(
                            'Choisir une date',
                            Icons.calendar_month,
                          ).copyWith(
                            errorText: field.errorText,
                          ),
                          child: Text(
                            _examDate == null
                                ? 'Choisir une date'
                                : '${_examDate!.day.toString().padLeft(2, '0')}/'
                                    '${_examDate!.month.toString().padLeft(2, '0')}/'
                                    '${_examDate!.year}',
                            style: TextStyle(
                              color: _examDate == null
                                  ? Colors.grey
                                  : darkBrown,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),

              _buildLabel('Durée prévue (minutes)'),

              TextFormField(
                controller: _minutesController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration(
                  'Ex. : 120',
                  Icons.timer,
                ),
                validator: (value) {
                  final number = int.tryParse(value ?? '');

                  if (number == null || number <= 0) {
                    return 'Saisissez une durée positive.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving || _isDeleting
                      ? null
                      : _saveModule,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        blue.withValues(alpha: 0.6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : _isDeleting
                          ? const Text('Suppression...')
                          : Text(
                              isEditing
                                  ? 'Enregistrer les modifications'
                                  : 'Ajouter le module',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: darkBrown,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: blue),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}
