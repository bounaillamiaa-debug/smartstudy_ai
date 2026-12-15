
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

  bool get isEditing => widget.module != null;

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

      _masteryLevel = module.masteryLevel;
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

  Future<void> _selectDate(
    FormFieldState<DateTime> field,
  ) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _examDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selectedDate != null) {
      setState(() {
        _examDate = selectedDate;
      });

      field.didChange(selectedDate);
    }
  }

  void _saveModule() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<StudyProvider>();

    final module = StudyModule(
      id: widget.module?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      coefficient: int.parse(_coefficientController.text),
      masteryLevel: _masteryLevel,
      examDate: _examDate!,
      plannedMinutes: int.parse(_minutesController.text),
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
              ? 'Module modifié avec succès.'
              : 'Module ajouté avec succès.',
        ),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: darkBrown),
        title: Text(
          isEditing ? 'Modifier un module' : 'Ajouter un module',
          style: const TextStyle(
            color: darkBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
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
                decoration: _inputDecoration(
                  'Ex. : Machine Learning',
                  Icons.menu_book,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Le nom du module est obligatoire.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              _buildLabel('Coefficient'),

              TextFormField(
                controller: _coefficientController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration(
                  'Ex. : 3',
                  Icons.numbers,
                ),
                validator: (value) {
                  final number = int.tryParse(value ?? '');

                  if (number == null || number <= 0) {
                    return 'Saisissez un entier positif.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              _buildLabel('Niveau de maîtrise'),

              Text(
                '$_masteryLevel / 5',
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
                label: _masteryLevel.toString(),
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
                  onPressed: _saveModule,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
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
