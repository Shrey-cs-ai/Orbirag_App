import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../services/methodology_service.dart';
import '../services/library_service.dart';
import '../services/usage_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_brand_title.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/methodology_form.dart';
import 'home_screen.dart';
import 'ori_chatbot_screen.dart';
import 'profile_screen.dart';

class MethodologyScreen extends StatefulWidget {
  final String? paperTitle;

  const MethodologyScreen({super.key, this.paperTitle});

  @override
  State<MethodologyScreen> createState() => _MethodologyScreenState();
}

class _MethodologyScreenState extends State<MethodologyScreen> {
  final int _currentIndex = 2;
  final MethodologyService _service = MethodologyService.instance;
  final TextEditingController _textController = TextEditingController();

  MethodologyData? _extractedData;
  bool _isExtracting = false;
  bool _hasExtracted = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }


  Future<void> _extract() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      _showMessage('Please paste the methods section first');
      return;
    }

    setState(() {
      _isExtracting = true;
      _hasExtracted = false;
      _extractedData = null;
    });

    final result = await _service.extractMethodology(
      text,
      paperTitle: widget.paperTitle,
    );

    if (!mounted) return;

    setState(() {
      // Always keep raw_highlighted_text = the original pasted text
      _extractedData = result != null
          ? (result..rawHighlightedText = text)
          : MethodologyData(rawHighlightedText: text);
      _isExtracting = false;
      _hasExtracted = true;
    });

    if (result == null) {
      _showMessage('Could not auto-extract. Please fill in manually.');
    } else {
      UsageService.recordEvent('methodology_builder');
      _showMessage('✅ Fields extracted successfully');
    }
  }

  Future<void> _saveMethodology(MethodologyData data) async {
    setState(() => _isSaving = true);

    final ok = await _service.saveMethodology(
      data,
      paperTitle: widget.paperTitle,
      rawText: _textController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (!ok) {
      _showMessage('❌ Methodology save failed');
      return;
    }

    // Also surface it in the Library screen
    try {
      final summary = [
        if (data.design.isNotEmpty) 'Design: ${data.design}',
        if (data.sampleSize.isNotEmpty) 'Sample: ${data.sampleSize}',
        if (data.analysisMethod.isNotEmpty) 'Analysis: ${data.analysisMethod}',
      ].join(' · ');

      await LibraryService().addItem(LibraryItem(
        id: '',
        title: widget.paperTitle?.isNotEmpty == true
            ? 'Methodology — ${widget.paperTitle}'
            : 'Methodology — ${data.studyType}',
        description: summary.isEmpty ? 'Methodology extracted via AI' : summary,
        type: 'insight',
        createdAt: DateTime.now(),
      ));
    } catch (e) {
      // Non-fatal — still show success for the methodology table
      debugPrint('[Methodology] library mirror failed: $e');
    }

    _showMessage('✅ Methodology saved');
  }

  void _clearAll() {
    setState(() {
      _textController.clear();
      _extractedData = null;
      _hasExtracted = false;
    });
  }

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  void _onBottomNavTap(int index) {
    if (index == 2) return;

    switch (index) {
      case 0:
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
        break;
      case 1:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OriChatScreen()),
        );
        break;
      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        );
        break;
    }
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
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: AppColors.textPrimary),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const AppBrandTitle(),
        centerTitle: true,
        actions: [
          if (_hasExtracted)
            IconButton(
              tooltip: 'Clear',
              icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
              onPressed: _clearAll,
            ),
          IconButton(
            tooltip: 'Paper Orbit',
            icon: const Icon(Icons.auto_awesome_outlined, color: AppColors.textPrimary),
            onPressed: () {
              Navigator.pushNamed(context, AppConstants.routePaperOrbit);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Methodology Extraction',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.paperTitle ??
                  'Paste the methods section to extract structured fields',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),

            // PASTE SECTION
            _buildPasteSection(),
            const SizedBox(height: 16),

            // EXTRACT BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isExtracting ? null : _extract,
                icon: _isExtracting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.auto_awesome, size: 18),
                label: Text(
                  _isExtracting ? 'Extracting...' : 'Extract with AI',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            // RESULT FORM
            if (_hasExtracted && _extractedData != null) ...[
              const SizedBox(height: 24),
              Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Extracted Fields',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  if (_isSaving)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              MethodologyForm(
                initialData: _extractedData!,
                onSave: _saveMethodology,
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onBottomNavTap,
      ),
    );
  }

  Widget _buildPasteSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.softShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.description_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              const Text(
                'Methods Section Text',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '${_textController.text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length} words',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _textController,
            maxLines: 6,
            onChanged: (_) => setState(() {}), // update word count live
            style: const TextStyle(fontSize: 14, height: 1.5),
            decoration: const InputDecoration(
              hintText:
                  'Paste the highlighted methods text from the paper here...',
              hintStyle: TextStyle(
                color: AppColors.hintText,
                fontSize: 14,
              ),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(
                Icons.auto_awesome,
                size: 12,
                color: AppColors.accent,
              ),
              SizedBox(width: 4),
              Expanded(
                child: Text(
                  'AI will extract structured fields from this text',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}