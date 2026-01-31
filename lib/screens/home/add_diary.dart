import 'package:flutter/material.dart';
import 'package:my_dairy/controllers/diaryController.dart';
import '../../models/diary_model.dart';

class AddDiaryScreen extends StatefulWidget {
  const AddDiaryScreen({super.key});

  @override
  State<AddDiaryScreen> createState() => _AddDiaryScreenState();
}

class _AddDiaryScreenState extends State<AddDiaryScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleC = TextEditingController();
  final _descC = TextEditingController();
  final _pinC = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  bool _loading = false;
  bool _obscurePin = true;

  final DiaryController _diaryController = DiaryController();

  @override
  void dispose() {
    _titleC.dispose();
    _descC.dispose();
    _pinC.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  String _formatDate(DateTime d) {
    const months = [
      "Jan","Feb","Mar","Apr","May","Jun",
      "Jul","Aug","Sep","Oct","Nov","Dec"
    ];
    return "${months[d.month - 1]} ${d.day}, ${d.year}";
  }

  Future<void> _saveDiary() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final diary = DiaryModel(
        date: _selectedDate,
        title: _titleC.text.trim(),
        description: _descC.text.trim(),
        pin: _pinC.text.trim(),
      );

      await _diaryController.addDiary(diary);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Diary saved ✅")),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("New Diary"),
        actions: [
          TextButton(
            onPressed: _loading ? null : _saveDiary,
            child: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text("Save"),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date selector
                Card(
                  elevation: 0,
                  child: ListTile(
                    title: const Text("Date"),
                    subtitle: Text(_formatDate(_selectedDate)),
                    trailing: const Icon(Icons.calendar_today_outlined),
                    onTap: _pickDate,
                  ),
                ),

                const SizedBox(height: 14),

                // Title
                TextFormField(
                  controller: _titleC,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return "Please enter a title";
                    }
                    if (v.trim().length < 3) return "Title is too short";
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: "Title",
                    prefixIcon: Icon(Icons.title),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 14),

                // Description
                TextFormField(
                  controller: _descC,
                  textInputAction: TextInputAction.newline,
                  minLines: 6,
                  maxLines: 10,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return "Please write something";
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: "Description",
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 14),

                // PIN
                TextFormField(
                  controller: _pinC,
                  keyboardType: TextInputType.number,
                  obscureText: _obscurePin,
                  maxLength: 6,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return "Enter a PIN";
                    }
                    final pin = v.trim();
                    if (pin.length < 4) return "PIN must be at least 4 digits";
                    if (!RegExp(r'^\d+$').hasMatch(pin)) {
                      return "PIN must contain only numbers";
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: "PIN (to protect this entry)",
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscurePin = !_obscurePin),
                      icon: Icon(
                        _obscurePin ? Icons.visibility : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Save button (theme based)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _saveDiary,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      _loading ? "Saving..." : "Save Diary",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
