import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../services/notes_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/app_brand_title.dart';
import '../widgets/orbirag_card.dart';
import '../services/usage_service.dart';
import 'new_notes_screen.dart';

class MyNotesScreen extends StatefulWidget {
  const MyNotesScreen({super.key});

  @override
  State<MyNotesScreen> createState() => _MyNotesScreenState();
}

class _MyNotesScreenState extends State<MyNotesScreen> {
  int _selectedIndex = 0;
  final NotesService _notesService = NotesService();
  final TextEditingController _searchController = TextEditingController();
  List<Note> _filteredNotes = [];
  bool _isSearching = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Backend
  Future<void> _loadNotes() async {
    setState(() => _isLoading = true);
    try {
      await _notesService.refresh();
      if (!mounted) return;
      setState(() {
        _filteredNotes = _notesService.notes;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not reach the server'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _searchNotes(String query) {
    setState(() {
      _filteredNotes = _notesService.searchNotes(query);
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _filteredNotes = _notesService.notes;
      }
    });
  }

  void _openNote(Note? note) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NewNoteScreen(note: note),
      ),
    );
    if (result == true) {
      UsageService.recordEvent('notes_writing');
      await _loadNotes();
    }
  }

  void _createNewNote() {
    _openNote(null);
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 60) {
      if (diff.inMinutes < 1) return 'Just now';
      return 'Edited ${diff.inMinutes} min ago';
    }
    if (diff.inHours < 24) {
      return 'Edited ${diff.inHours}h ago';
    }
    if (diff.inDays == 1) {
      return 'Edited yesterday';
    }
    if (diff.inDays < 7) {
      return 'Edited ${diff.inDays} days ago';
    }
    return 'Edited ${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: AppColors.textPrimary),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'Search notes...',
                  hintStyle: TextStyle(color: AppColors.hintText),
                  filled: true,
                  fillColor: AppColors.inputFill,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                onChanged: _searchNotes,
              )
            : const AppBrandTitle(),
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: AppColors.textPrimary,
            ),
            onPressed: _toggleSearch,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Text(
                        "${_filteredNotes.length} Notes",
                        style: AppTextStyles.bodySmall,
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: _createNewNote,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text("New Note"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.borderMd,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _filteredNotes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.note_add_outlined,
                                size: 64,
                                color: AppColors.textSecondary
                                    .withValues(alpha: 0.3),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              const Text(
                                'No notes yet',
                                style: AppTextStyles.h3,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              const Text(
                                'Tap New Note to create one',
                                style: AppTextStyles.bodySmall,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: _filteredNotes.length,
                          itemBuilder: (context, index) {
                            return _buildNoteCard(_filteredNotes[index]);
                          },
                        ),
                ),
              ],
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

  Widget _buildNoteCard(Note note) {
    return OrbiragCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: () => _openNote(note),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  note.title.isEmpty ? "Untitled" : note.title,
                  style: AppTextStyles.bodyLarge
                      .copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: Icon(
                  note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                  size: 18,
                  color: note.isPinned
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                onPressed: () async {
                  try {
                    await _notesService.togglePinNote(note.id);
                    if (!mounted) return;
                    setState(() {
                      _filteredNotes = _notesService.notes;
                    });
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Pin failed'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            note.content,
            style: AppTextStyles.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _formatDate(note.updatedAt),
            style: AppTextStyles.label,
          ),
        ],
      ),
    );
  }
}
