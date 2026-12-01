import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../services/chat_history_service.dart';
import '../services/pdf_service.dart';
import '../services/usage_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/app_brand_title.dart';
import '../widgets/chat_history_drawer.dart';
import 'chat_with_pdf_screen.dart';
import 'paste_text_screen.dart';

class PaperOrbitScreen extends StatefulWidget {
  final String? paperTitle;
  const PaperOrbitScreen({super.key, this.paperTitle});

  @override
  State<PaperOrbitScreen> createState() => _PaperOrbitScreenState();
}

class _PaperOrbitScreenState extends State<PaperOrbitScreen> {
  int _selectedIndex = 0;
  final PdfService _pdfService = PdfService();
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.paperTitle ?? '');
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sources = _pdfService.sources;

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const AppDrawer(),
      endDrawer: ChatHistoryDrawer(
        sessionType: 'paper_orbit',
        onSelectConversation: _openHistoryConversation,
        onNewChat: () {},
      ),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () {
              Navigator.of(context).pushReplacementNamed(AppConstants.routeHome);
            },
          ),
        ),
        title: const AppBrandTitle(),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.history_rounded,
                  color: AppColors.textPrimary),
              tooltip: 'Chat History',
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Paper Orbit",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Upload a paper — ask anything about it.",
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 28),

            // Upload Cards — three full-width cards stacked vertically
            _buildUploadCard(
              icon: Icons.description_outlined,
              title: 'Upload PDF',
              onTap: _uploadPDF,
            ),
            const SizedBox(height: 14),
            _buildUploadCard(
              icon: Icons.camera_alt_outlined,
              title: 'Take Photo',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Photo support coming soon')),
                );
              },
            ),
            const SizedBox(height: 14),
            _buildUploadCard(
              icon: Icons.edit_note,
              title: 'Paste Text',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PasteTextScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 32),

            // Paste Text Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.edit_note, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text(
                        'Write or paste text',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 150,
                    child: TextField(
                      controller: _textController,
                      maxLines: null,
                      expands: true,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        hintText: 'Write or paste your paper text here...',
                        hintStyle: const TextStyle(
                            color: AppColors.hintText, fontSize: 13),
                        filled: true,
                        fillColor: AppColors.inputFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _addTextSource,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Text'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Sources Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "SOURCES",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.8,
                  ),
                ),
                if (sources.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _pdfService.clearSources();
                      });
                    },
                    child: const Text('Clear All',
                        style: TextStyle(
                            color: AppColors.error, fontSize: 12)),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Source List
            if (sources.isEmpty)
              SizedBox(
                height: 120,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.upload_file_outlined,
                        size: 64,
                        color: AppColors.textSecondary.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 12),
                      const Text('No sources added yet',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 14)),
                      const SizedBox(height: 4),
                      const Text('Upload a PDF to get started',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sources.length,
                itemBuilder: (context, index) =>
                    _buildSourceItem(sources[index], index),
              ),

            const SizedBox(height: 12),

            // Info Text
            Row(
              children: [
                const Icon(Icons.info_outline,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "You can add multiple sources and ask questions across all of them",
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Start Chatting Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    _pdfService.hasChatReadySource ? _startChatting : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.border,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  "Start Chatting",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          final route =
              AppConstants.bottomNavItems[index]['route'] as String;
          Navigator.of(context).pushReplacementNamed(route);
        },
      ),
    );
  }

  // ---- Full-width upload card ----
  Widget _buildUploadCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.cardBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: AppColors.primary),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- Source list item ----
  Widget _buildSourceItem(Map<String, dynamic> source, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              source['type'] == 'text'
                  ? Icons.article_outlined
                  : Icons.picture_as_pdf,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  source['name'] ?? 'Untitled',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${source['pages']} • ${source['size'] ?? ''}',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close,
                size: 18, color: AppColors.textSecondary),
            onPressed: () => setState(() => _pdfService.removeSource(index)),
          ),
        ],
      ),
    );
  }

  // ---- Upload PDF ----
  Future<void> _uploadPDF() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true, // Important for web — gives us the bytes
      );
      if (!mounted) return;
      if (result == null || result.files.isEmpty) return;

      final fileData = result.files.first;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );

      if (fileData.bytes != null) {
        await _pdfService.addPdf(fileData.bytes!, fileData.name);
      } else {
        throw Exception("Failed to read file bytes.");
      }

      if (!mounted) return;
      Navigator.pop(context); // close loading
      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF ready for chat!'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // close loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  // ---- Add text source ----
  Future<void> _addTextSource() async {
    if (_textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write or paste some text first.')),
      );
      return;
    }

    await _pdfService.addText(_textController.text);

    if (!mounted) return;
    setState(() => _textController.clear());

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Text added successfully!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  // ---- Open a past Paper Orbit conversation from History ----
  Future<void> _openHistoryConversation(ChatConversationSummary summary) async {
    final detail =
        await ChatHistoryService.instance.getConversation(summary.id);
    if (!mounted) return;
    if (detail == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load conversation')),
      );
      return;
    }

    final title = (detail['title'] as String?)?.trim().isNotEmpty == true
        ? (detail['title'] as String).trim()
        : summary.title;
    final paperId = detail['paper_id'] as String? ??
        summary.paperId ??
        _pdfService.firstPdfSource?['paper_id'] as String?;
    final msgs = detail['messages'] as List<ChatMessageItem>? ?? [];

    UsageService.recordEvent('paper_orbit');
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatWithPdfScreen(
          paperTitle: title,
          fileName: title,
          paperId: paperId,
          initialConversationId: summary.id,
          initialMessages: msgs,
        ),
      ),
    );
  }

  // ---- Start chatting ----
  void _startChatting() {
    final pdfSource = _pdfService.firstPdfSource;

    if (pdfSource == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload a PDF first.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    UsageService.recordEvent('paper_orbit');
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatWithPdfScreen(
          paperTitle: pdfSource['name'] as String? ?? 'Untitled',
          fileName: pdfSource['name'] as String? ?? 'Untitled.pdf',
          paperId: pdfSource['paper_id'] as String,
        ),
      ),
    );
  }
}