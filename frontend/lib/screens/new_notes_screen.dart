import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../services/notes_service.dart';
import '../services/usage_service.dart';
import '../widgets/bottom_nav_bar.dart';

class NewNoteScreen extends StatefulWidget {
  final Note? note;

  const NewNoteScreen({super.key, this.note});

  @override
  State<NewNoteScreen> createState() => _NewNoteScreenState();
}

class _NewNoteScreenState extends State<NewNoteScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  final NotesService _notesService = NotesService();

  // For new notes — we don't have a server id until first save
  String? _serverId;

  bool _isAutoSaved = false;
  bool _hasChanges = false;
  bool _isSaving = false;
  Timer? _autoSaveTimer;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? "");
    _contentController =
        TextEditingController(text: widget.note?.content ?? "");
    _serverId = widget.note?.id;

    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _titleController.removeListener(_onTextChanged);
    _contentController.removeListener(_onTextChanged);
    _titleController.dispose();
    _contentController.dispose();
    _autoSaveTimer?.cancel();
    super.dispose();
  }

  void _onTextChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(const Duration(seconds: 2), _autoSave);
  }

  Future<void> _autoSave() async {
    if (!_hasChanges || _isSaving) return;
    await _saveNote(showSnackbar: false, pop: false);
  }

  Future<void> _saveNote({
    bool showSnackbar = true,
    bool pop = true,
  }) async {
    if (_isSaving) return;

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty) {
      if (showSnackbar) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Note is empty"),
            duration: Duration(seconds: 1),
          ),
        );
      }
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (_serverId == null) {
        // First save — create on backend
        final created = await _notesService.addNote(
          Note(
            id: '', // ignored by backend
            title: title.isEmpty ? "Untitled" : title,
            content: content,
          ),
        );
        _serverId = created.id;
      } else {
        // Subsequent saves — update on backend (auto-save path)
        await _notesService.updateNote(
          Note(
            id: _serverId!,
            title: title.isEmpty ? "Untitled" : title,
            content: content,
          ),
        );
      }

      if (!mounted) return;
      UsageService.recordEvent('notes_writing');
      setState(() {
        _isAutoSaved = true;
        _hasChanges = false;
        _isSaving = false;
      });

      if (showSnackbar) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Note saved"),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 1),
          ),
        );
      }

      if (pop) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save note'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _deleteNote() async {
    if (_serverId == null) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _notesService.deleteNote(_serverId!);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!mounted) return;
                Navigator.pop(context, true);
              } catch (e) {
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Delete failed'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.note == null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () async {
            if (_hasChanges) {
              await _saveNote(showSnackbar: false, pop: false);
            }
            if (!context.mounted) return;
            Navigator.pop(context, true);
          },
        ),
        title: Column(
          children: [
            Text(
              isNew ? "New Note" : "Edit Note",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                fontSize: 17,
              ),
            ),
            if (_isSaving)
              const Text(
                "Saving...",
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              )
            else if (_isAutoSaved && !_hasChanges)
              const Text(
                "Auto-saved",
                style: TextStyle(fontSize: 11, color: AppColors.success),
              )
            else if (_hasChanges)
              const Text(
                "Unsaved changes",
                style: TextStyle(fontSize: 11, color: AppColors.warning),
              ),
          ],
        ),
        centerTitle: true,
        actions: [
          if (!isNew)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: _deleteNote,
            ),
          TextButton(
            onPressed: () => _saveNote(showSnackbar: true),
            child: const Text(
              "Save",
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.soft,
              ),
              child: TextField(
                controller: _titleController,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: "Note title",
                  hintStyle: TextStyle(
                    color: AppColors.hintText,
                    fontWeight: FontWeight.w500,
                  ),
                  filled: true,
                  fillColor: Colors.transparent,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppShadows.soft,
                ),
                child: TextField(
                  controller: _contentController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: AppColors.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText: "Start writing...",
                    hintStyle: TextStyle(color: AppColors.hintText),
                    filled: true,
                    fillColor: Colors.transparent,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                '${_contentController.text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length} words',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          final route = AppConstants.bottomNavItems[index]['route'] as String;
          Navigator.of(context).pushReplacementNamed(route);
        },
      ),
    );
  }
}
