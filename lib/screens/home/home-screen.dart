import 'package:flutter/material.dart';
import 'package:my_dairy/controllers/diaryController.dart';
import 'package:my_dairy/controllers/userController.dart';
import 'package:my_dairy/models/diary_model.dart';
import 'package:my_dairy/screens/home/add_diary.dart';
import 'package:my_dairy/screens/home/diary_view.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final DiaryController _diaryController = DiaryController();

  String _formatDate(DateTime d) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return "${months[d.month - 1]} ${d.day}, ${d.year}";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Diary"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              AuthController().logout();
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
          ),
        ],
      ),

      body: StreamBuilder<List<DiaryModel>>(
        stream: _diaryController.streamDiaries(),
        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text("Error: ${snapshot.error}"),
              ),
            );
          }

          final diaries = snapshot.data ?? [];

          // Empty state
          if (diaries.isEmpty) {
            return _EmptyState(theme: theme);
          }

          // List
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: diaries.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final d = diaries[index];
              return _DiaryCard(
                diary: d,
                title: d.title,
                date: _formatDate(d.date),
                diaryController: _diaryController,
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddDiaryScreen()),
          );
        },
        icon: const Icon(Icons.edit),
        label: const Text("New Entry"),
      ),
    );
  }
}

/// ---------- Diary Card ----------

class _DiaryCard extends StatelessWidget {
  final DiaryModel diary;
  final String title;
  final String date;
  final DiaryController diaryController;

  const _DiaryCard({
    required this.diary,
    required this.title,
    required this.date,
    required this.diaryController,
  });

  Future<void> _handleOpenDiary(BuildContext context) async {
    // Show PIN dialog
    final enteredPin = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _PinEntryDialog(),
    );

    // If user canceled
    if (enteredPin == null || !context.mounted) return;

    // Verify PIN using the model (faster since we already have the data)
    final isPinCorrect = diaryController.verifyDiaryPinWithModel(
      diary: diary,
      enteredPin: enteredPin,
    );

    if (!context.mounted) return;

    if (isPinCorrect) {
      // Navigate to diary view screen
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DiaryViewScreen(diary: diary)),
      );
    } else {
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incorrect PIN. Please try again.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // ignore: unused_element
  Future<void> _handleDeleteDiary(BuildContext context) async {
    // Step 1: Ask for PIN verification
    final enteredPin = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _PinEntryDialog(
        title: 'Verify PIN to Delete',
        message: 'Enter PIN to confirm deletion',
      ),
    );

    // If user canceled
    if (enteredPin == null || !context.mounted) return;

    // Step 2: Verify PIN
    final isPinCorrect = diaryController.verifyDiaryPinWithModel(
      diary: diary,
      enteredPin: enteredPin,
    );

    if (!context.mounted) return;

    if (!isPinCorrect) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incorrect PIN. Deletion canceled.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // Step 3: Confirm deletion
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Diary'),
        content: const Text(
          'Are you sure you want to delete this diary entry? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await diaryController.deleteDiary(diary.diaryId!);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Diary deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(date, style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => _handleOpenDiary(context),
                  icon: const Icon(Icons.lock_open),
                  label: const Text("Open"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------- PIN Entry Dialog ----------

class _PinEntryDialog extends StatefulWidget {
  final String? title;
  final String? message;

  const _PinEntryDialog({this.title, this.message});

  @override
  State<_PinEntryDialog> createState() => _PinEntryDialogState();
}

class _PinEntryDialogState extends State<_PinEntryDialog> {
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isObscured = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 100), () {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _pinController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(Icons.lock_outline),
          const SizedBox(width: 8),
          Text(widget.title ?? 'Enter PIN'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.message ?? 'Please enter the PIN to view this diary entry',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _pinController,
            focusNode: _focusNode,
            obscureText: _isObscured,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: InputDecoration(
              labelText: 'PIN',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _isObscured ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    _isObscured = !_isObscured;
                  });
                },
              ),
            ),
            onSubmitted: (_) {
              Navigator.of(context).pop(_pinController.text);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop(_pinController.text);
          },
          child: const Text('Unlock'),
        ),
      ],
    );
  }
}

/// ---------- Empty State ----------

class _EmptyState extends StatelessWidget {
  final ThemeData theme;

  const _EmptyState({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.book_outlined, size: 64),
            const SizedBox(height: 16),
            Text(
              "No diary entries yet",
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Start writing your thoughts and memories.\nYour diary stays private.",
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddDiaryScreen()),
                );
              },
              icon: const Icon(Icons.edit),
              label: const Text("Write your first entry"),
            ),
          ],
        ),
      ),
    );
  }
}
