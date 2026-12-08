import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/firebase_auth_service.dart';
import '../services/user_state_service.dart';
import '../services/recommendation_service.dart';
import '../services/search_service.dart';
import '../services/papers_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/orbirag_card.dart';
import '../widgets/custom_button.dart';
import 'paper_orbit_screen.dart';
import 'paper_reader_screen.dart';
import 'voice_input_screen.dart';
import 'ori_chatbot_screen.dart';
import 'literature_retrieval_screen.dart';
import 'profile_screen.dart';
import 'guided_topic_scoping_screen.dart';
import 'citation_generation_screen.dart';
import 'plagiarism_check_screen.dart';
import 'saved_papers_screen.dart';
import 'my_notes_screen.dart';
import 'recommendations_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final int _currentIndex = 0;
  final UserStateService _userState = UserStateService();
  final RecommendationService _recommendationService =
      RecommendationService.instance;

  bool _isLoading = true;
  bool _isFirstTimeUser = true;
  String _firstName = 'Researcher';

  bool _hasActiveResearch = false;
  String _lastResearchTopic = '';
  double _lastResearchProgress = 0.0;
  String? _lastResearchTime;

  List<SearchResult> _recommendations = [];
  bool _loadingRecommendations = false;

  // Continue reading
  Paper? _continueReadingPaper;
  final PapersService _papersService = PapersService();

  @override
  void initState() {
    super.initState();
    _loadUserState();
    _loadRecommendations();
    _loadContinueReading();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ---- LOAD USER STATE ----
  Future<void> _loadUserState() async {
    final hasStarted = await _userState.hasStartedResearch();
    final savedName = await _userState.getFirstName();
    final lastTopic = await _userState.getLastResearchTopic();
    final lastProgress = await _userState.getLastResearchProgress() ?? 0.35;
    final lastTime = await _userState.getLastResearchTime();

    final user = FirebaseAuthService.instance.currentUser;
    final displayName = user?.displayName ?? savedName;

    final firstName = displayName.split(' ').first;
    await _userState.saveFirstName(firstName);

    if (!mounted) return;
    setState(() {
      _isFirstTimeUser = !hasStarted;
      _firstName = firstName;
      _hasActiveResearch = lastTopic != null && lastTopic.trim().isNotEmpty;
      _lastResearchTopic = lastTopic ?? '';
      _lastResearchProgress = lastProgress;
      _lastResearchTime = lastTime;
      _isLoading = false;
    });
  }

  // ---- LOAD RECOMMENDATIONS ----
  Future<void> _loadRecommendations() async {
    setState(() => _loadingRecommendations = true);
    try {
      final results =
          await _recommendationService.getRecommendations(limit: 5);
      if (mounted) {
        setState(() {
          _recommendations = results;
          _loadingRecommendations = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingRecommendations = false);
      }
    }
  }

  // ---- CONTINUE READING ----
  Future<void> _loadContinueReading() async {
    try {
      await _papersService.initialize();
      if (mounted) {
        setState(() {
          _continueReadingPaper = _papersService.getMostRecentlyReading();
        });
      }
    } catch (_) {}
  }

  // ---- MARK RESEARCH STARTED ----
  Future<void> _startResearch() async {
    await _userState.setHasStartedResearch(true);

    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GuidedTopicScopingScreen()),
    );

    if (mounted) {
      setState(() => _isFirstTimeUser = false);
    }
  }

  // ---- BOTTOM NAV HANDLER ----
  // FIXED: Clean navigation for all bottom nav taps
  void _onBottomNavTap(int index) {
    // If tapping the current tab, do nothing
    if (index == _currentIndex) return;

    // Handle Home tap (shouldn't happen here since we're on Home, but just in case)
    if (index == 0) {
      return;
    }

    // Navigate to other screens
    Widget? screen;
    switch (index) {
      case 1:
        screen = const OriChatScreen();
        break;
      case 2:
        screen = const LiteratureRetrievalScreen();
        break;
      case 3:
        screen = const ProfileScreen();
        break;
      default:
        return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen!),
    );
  }

  // ---- VOICE SEARCH ----
  Future<void> _openVoiceSearch() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const VoiceInputScreen()),
    );

    if (result != null && result is String && result.trim().isNotEmpty) {
      setState(() => _searchController.text = result);
      _performSearch(result);
    }
  }

  // ---- PERFORM SEARCH ----
  Future<void> _performSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    // Mark user as active & record last research topic
    await _userState.setHasStartedResearch(true);
    await _userState.saveLastResearchTopic(trimmed);
    await _userState.saveLastResearchProgress(0.35);

    if (!mounted) return;

    // Update state so returning user view shows
    setState(() {
      _isFirstTimeUser = false;
      _hasActiveResearch = true;
      _lastResearchTopic = trimmed;
      _lastResearchProgress = 0.35;
      _lastResearchTime = DateTime.now().toIso8601String();
    });

    // Navigate to literature retrieval
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LiteratureRetrievalScreen(initialQuery: trimmed),
      ),
    );

    // Refresh state when coming back
    _loadUserState();
    _loadRecommendations();
  }

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: AppColors.textPrimary),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text(
          "Orbirag",
          style: AppTextStyles.h2.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.auto_awesome_outlined,
              color: AppColors.primary,
            ),
            tooltip: "Paper Orbit",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PaperOrbitScreen()),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
              child: _isFirstTimeUser
                  ? _buildFirstTimeView(greeting)
                  : _buildReturningUserView(greeting),
            ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onBottomNavTap,
      ),
    );
  }

  // ---- VIEW 1: FIRST-TIME USER ----
  Widget _buildFirstTimeView(String greeting) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$greeting, $_firstName 👋",
          style: AppTextStyles.h1,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          "Welcome to your research workspace. Where would you like to start?",
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Search Bar Card
        OrbiragCard.flat(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          child: Row(
            children: [
              const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    hintText: "Search papers, topics, or authors...",
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    hintStyle: AppTextStyles.hintText,
                  ),
                  onSubmitted: _performSearch,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.mic, size: 20, color: AppColors.primary),
                tooltip: "Voice search",
                onPressed: _openVoiceSearch,
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward, size: 20, color: AppColors.primary),
                tooltip: "Search",
                onPressed: () => _performSearch(_searchController.text),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Search Hint
        Row(
          children: [
            Text(
              "Not sure what to search? ",
              style: AppTextStyles.caption,
            ),
            GestureDetector(
              onTap: _startResearch,
              child: Text(
                "Try topic ideas →",
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),

        // Hero 1: Primary Action (Start Topic Scoping)
        OrbiragCard.primary(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome, size: 14, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      "GUIDED RESEARCH",
                      style: AppTextStyles.label.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                "Start Your First Research Topic",
                style: AppTextStyles.h2.copyWith(color: Colors.white, height: 1.25),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                "Formulate your research question and discover validated papers with step-by-step AI guidance.",
                style: AppTextStyles.body.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              CustomButton(
                label: "Start Topic Scoping →",
                onPressed: _startResearch,
                backgroundColor: Colors.white,
                textColor: AppColors.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Hero 2: Primary Action (Ask Ori)
        OrbiragCard(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OriChatScreen()),
            );
          },
          padding: const EdgeInsets.all(AppSpacing.lg),
          borderColor: AppColors.secondary.withValues(alpha: 0.35),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.lightPurple,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(Icons.chat_bubble_outline, color: AppColors.secondary, size: 24),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Have a Question? Ask Ori",
                      style: AppTextStyles.h3.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Your conversational AI research copilot for summaries, gaps, and citations.",
                      style: AppTextStyles.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textSecondary),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Explore Section
        Text(
          "EXPLORE WHAT ORBIRAG CAN DO",
          style: AppTextStyles.label.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),

        _buildExploreItem(
          icon: Icons.search_outlined,
          iconColor: AppColors.accent,
          iconBg: AppColors.sageLight,
          title: "Find papers in seconds",
          subtitle: "Semantic search across 200M+ academic peer-reviewed sources.",
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LiteratureRetrievalScreen()),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _buildExploreItem(
          icon: Icons.menu_book_outlined,
          iconColor: AppColors.secondary,
          iconBg: AppColors.lightPurple,
          title: "Understand any paper",
          subtitle: "Deconstruct methodologies, summarize findings, and extract insights.",
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PaperOrbitScreen()),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _buildExploreItem(
          icon: Icons.edit_note_outlined,
          iconColor: AppColors.primary,
          iconBg: AppColors.cardBg,
          title: "Guided review writer",
          subtitle: "Synthesize literature notes with auto-generated formatted references.",
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MyNotesScreen()),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Research Tools
        Text(
          "RESEARCH TOOLS",
          style: AppTextStyles.label.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 1.35,
          children: [
            _toolCard(
              icon: Icons.travel_explore_outlined,
              title: "Guided Topic\nScoping",
              onTap: _startResearch,
            ),
            _toolCard(
              icon: Icons.format_quote_outlined,
              title: "Citation\nGenerator",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CitationGeneratorScreen()),
              ),
            ),
            _toolCard(
              icon: Icons.shield_outlined,
              title: "Plagiarism\nCheck",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlagiarismCheckScreen()),
              ),
            ),
            _toolCard(
              icon: Icons.bookmark_border_outlined,
              title: "Saved\nPapers",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SavedPapersScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---- VIEW 2: RETURNING USER ----
  Widget _buildReturningUserView(String greeting) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$greeting, $_firstName",
          style: AppTextStyles.h1,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          "Ready to advance your literature exploration?",
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Search Bar Card
        OrbiragCard.flat(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome, size: 18, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    hintText: "Search paper by title or keywords...",
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    hintStyle: AppTextStyles.hintText,
                  ),
                  onSubmitted: _performSearch,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.mic, size: 20, color: AppColors.primary),
                tooltip: "Voice search",
                onPressed: _openVoiceSearch,
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward, size: 20, color: AppColors.primary),
                tooltip: "Search",
                onPressed: () => _performSearch(_searchController.text),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Continue Research or Start New Topic Card
        if (_hasActiveResearch)
          _buildActiveResearchCard()
        else
          _buildStartNewTopicCard(),

        const SizedBox(height: AppSpacing.md),

        // Ask Ori Quick Banner
        OrbiragCard(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OriChatScreen()),
            );
          },
          padding: const EdgeInsets.all(AppSpacing.md),
          borderColor: AppColors.secondary.withValues(alpha: 0.25),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.lightPurple,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(Icons.chat_bubble_outline, color: AppColors.secondary, size: 20),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Ask Ori AI Copilot",
                      style: AppTextStyles.h3.copyWith(fontSize: 15),
                    ),
                    Text(
                      "Brainstorm research gaps or discuss methodologies",
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  "Ask Ori",
                  style: AppTextStyles.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // Continue Reading card
        if (_continueReadingPaper != null)
          _buildContinueReadingCard(_continueReadingPaper!),

        const SizedBox(height: AppSpacing.xl),

        // Recommended Papers Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "RECOMMENDED FOR YOU",
              style: AppTextStyles.label.copyWith(color: AppColors.textSecondary),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RecommendationsScreen(
                      initialRecommendations: _recommendations,
                    ),
                  ),
                );
              },
              child: Text(
                "View all →",
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        // Recommendations horizontal scroll
        SizedBox(
          height: 165,
          child: _loadingRecommendations
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : _recommendations.isEmpty
                  ? Center(
                      child: Text(
                        "Search or save papers to get personalized recommendations",
                        style: AppTextStyles.bodySmall,
                      ),
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _recommendations.length,
                      separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final paper = _recommendations[index];
                        return _recommendedPaperCard(paper);
                      },
                    ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Research Tools Section
        Text(
          "RESEARCH TOOLS",
          style: AppTextStyles.label.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 1.35,
          children: [
            _toolCard(
              icon: Icons.travel_explore_outlined,
              title: "Guided Topic\nScoping",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GuidedTopicScopingScreen()),
              ),
            ),
            _toolCard(
              icon: Icons.format_quote_outlined,
              title: "Citation\nGenerator",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CitationGeneratorScreen()),
              ),
            ),
            _toolCard(
              icon: Icons.shield_outlined,
              title: "Plagiarism\nCheck",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlagiarismCheckScreen()),
              ),
            ),
            _toolCard(
              icon: Icons.bookmark_border_outlined,
              title: "Saved\nPapers",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SavedPapersScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---- SHARED WIDGETS ----

  Widget _buildExploreItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return OrbiragCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.h3.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textSecondary),
        ],
      ),
    );
  }

  String _formatTimeAgo(String? isoString) {
    if (isoString == null || isoString.isEmpty) return 'recently';
    try {
      final dateTime = DateTime.parse(isoString);
      final diff = DateTime.now().difference(dateTime);
      if (diff.inMinutes < 1) return 'just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return '${dateTime.month}/${dateTime.day}';
    } catch (_) {
      return 'recently';
    }
  }

  Widget _buildActiveResearchCard() {
    final progressPercent = (_lastResearchProgress * 100).round();
    final timeAgo = _formatTimeAgo(_lastResearchTime);

    return OrbiragCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.play_circle_outline, size: 18, color: AppColors.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                "ACTIVE RESEARCH TOPIC",
                style: AppTextStyles.label.copyWith(color: AppColors.primary),
              ),
              const Spacer(),
              Text(
                "Active $timeAgo",
                style: AppTextStyles.caption,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Prominent readable topic title with proper wrapping
          Text(
            _lastResearchTopic,
            style: AppTextStyles.h2.copyWith(fontSize: 18, height: 1.3),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text(
                "Exploration Progress",
                style: AppTextStyles.bodySmall,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.sageLight,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  "$progressPercent%",
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xs),
            child: LinearProgressIndicator(
              value: _lastResearchProgress.clamp(0.0, 1.0),
              backgroundColor: AppColors.border,
              color: AppColors.accent,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          CustomButton(
            label: "Resume Research",
            icon: Icons.play_arrow,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LiteratureRetrievalScreen(
                    initialQuery: _lastResearchTopic,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStartNewTopicCard() {
    return OrbiragCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_outline, size: 18, color: AppColors.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                "START A NEW TOPIC",
                style: AppTextStyles.label.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            "Discover New Literature & Hypotheses",
            style: AppTextStyles.h2.copyWith(fontSize: 18),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            "Search for papers across global repositories, then save items to build your research library.",
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          CustomButton(
            label: "Search Papers",
            icon: Icons.search,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LiteratureRetrievalScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _recommendedPaperCard(SearchResult paper) {
    return OrbiragCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PaperOrbitScreen(paperTitle: paper.title),
          ),
        );
      },
      width: 240,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.sageLight,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Text(
                  paper.year.isNotEmpty ? paper.year : "Paper",
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.success,
                  ),
                ),
              ),
              const Spacer(),
              if (paper.citations > 0)
                Text(
                  "${paper.citations} cit.",
                  style: AppTextStyles.caption,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Readable title that wraps cleanly
          Text(
            paper.title,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              height: 1.35,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            paper.authors,
            style: AppTextStyles.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Row(
            children: [
              Text(
                "Explore in Orbit",
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward, size: 12, color: AppColors.primary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContinueReadingCard(Paper paper) {
    final pct = (paper.progress * 100).round();
    return OrbiragCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PaperReaderScreen(paper: paper)),
        ).then((_) => _loadContinueReading());
      },
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.lightPurple,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(Icons.menu_book, color: AppColors.secondary, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CONTINUE READING',
                  style: AppTextStyles.label.copyWith(color: AppColors.secondary),
                ),
                const SizedBox(height: 2),
                Text(
                  paper.title,
                  style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                        child: LinearProgressIndicator(
                          value: paper.progress,
                          backgroundColor: AppColors.border,
                          color: AppColors.secondary,
                          minHeight: 4,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '$pct% done',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textSecondary),
        ],
      ),
    );
  }

  Widget _toolCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return OrbiragCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.lightPurple,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 22, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
