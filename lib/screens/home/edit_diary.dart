import 'package:flutter/material.dart';
import 'package:my_dairy/controllers/diaryController.dart';
import 'package:my_dairy/models/diary_model.dart';

class EditDiaryScreen extends StatefulWidget {
  final DiaryModel diary;
  const EditDiaryScreen({super.key, required this.diary});

  @override
  State<EditDiaryScreen> createState() => _EditDiaryScreenState();
}

class _EditDiaryScreenState extends State<EditDiaryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.diary.title;
    _descController.text = widget.diary.description;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final diaryId = widget.diary.diaryId;

    if (diaryId == null || diaryId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Cannot update: Diary ID missing"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final updatedDiary = widget.diary.copyWith(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
      );

      await DiaryController().updateDiary(
        diaryId: diaryId,
        diary: updatedDiary,
      );

      if (!mounted) return;

      // return updated diary back to DiaryViewScreen
      Navigator.pop(context, updatedDiary);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to update diary: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Diary"),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text("SAVE"),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return "Title is required";
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Expanded(
                child: TextFormField(
                  controller: _descController,
                  maxLines: null,
                  expands: true,
                  decoration: const InputDecoration(
                    labelText: "Description",
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return "Description is required";
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.save),
                  label: Text(_saving ? "Saving..." : "Save Changes"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
