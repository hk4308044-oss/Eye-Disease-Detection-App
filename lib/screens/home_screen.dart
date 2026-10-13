import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import '../models/user_profile.dart';
import '../models/screening_record.dart';
import '../services/database_service.dart';
import 'assessment_flow.dart';
import 'history/history_screen.dart';
import 'assistant/ai_assistant_screen.dart';
import 'education/education_screen.dart';
import 'specialist/find_specialist_screen.dart';
import 'specialist/my_appointments_screen.dart';
import 'profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late UserProfile _profile;
  late AnimationController _animController;
  final _databaseService = DatabaseService();
  bool _isLoadingProfile = false;
  List<ScreeningRecord> _recentScreenings = [];

  @override
  void initState() {
    super.initState();
    _profile = UserProfile.defaultProfile();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animController.forward();
    _loadData();
  }

  Future<void> _loadData() async {
    if (_isLoadingProfile) return;
    setState(() => _isLoadingProfile = true);
    try {
      final profile = await _databaseService.getUserProfile();
      final screenings = await _databaseService.getUserScreenings();
      
      if (mounted) {
        setState(() {
          if (profile != null) _profile = profile;
          _recentScreenings = screenings;
          _isLoadingProfile = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingProfile = false);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  String get _initials {
    final parts = _profile.name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Widget _buildFadeSlide(Widget child, double delayStart) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _animController,
        curve: Interval(delayStart, 1.0, curve: Curves.easeOut),
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.05),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _animController,
          curve: Interval(delayStart, 1.0, curve: Curves.easeOutCubic),
        )),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1100;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            await _loadData();
            _animController.reset();
            _animController.forward();
          },
          color: const Color(0xFF0891B2),
          backgroundColor: Colors.white,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 110.0),
            child: isDesktop 
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFadeSlide(_buildTopHeader(), 0.0),
                          const SizedBox(height: 20),
                          _buildFadeSlide(_buildHeroCard(context), 0.15),
                          const SizedBox(height: 20),
                          _buildFadeSlide(_buildSummaryMetrics(), 0.25),
                          const SizedBox(height: 24),
                          _buildFadeSlide(_buildScreeningDiseaseAnalytics(), 0.35),
                          const SizedBox(height: 24),
                          _buildFadeSlide(_buildRecentEyeScansTable(context), 0.45),
                          const SizedBox(height: 24),
                          _buildFadeSlide(_buildEyeHealthJourney(), 0.55),
                          const SizedBox(height: 20),
                          _buildFadeSlide(_buildFooterBanner(), 0.65),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    // Right Column
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFadeSlide(_buildQuickActionsHeader(), 0.2),
                          const SizedBox(height: 12),
                          _buildFadeSlide(_buildQuickActionsGrid(context), 0.25),
                          const SizedBox(height: 24),
                          _buildFadeSlide(_buildUpcomingAppointmentCard(context), 0.4),
                          const SizedBox(height: 20),
                          _buildFadeSlide(_buildDidYouKnowCard(context), 0.5),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFadeSlide(_buildTopHeader(), 0.0),
                    const SizedBox(height: 20),
                    _buildFadeSlide(_buildHeroCard(context), 0.15),
                    const SizedBox(height: 20),
                    _buildFadeSlide(_buildSummaryMetrics(), 0.25),
                    const SizedBox(height: 24),
                    _buildFadeSlide(_buildScreeningDiseaseAnalytics(), 0.35),
                    const SizedBox(height: 24),
                    _buildFadeSlide(_buildRecentEyeScansTable(context), 0.45),
                    const SizedBox(height: 24),
                    _buildFadeSlide(_buildQuickActionsHeader(), 0.5),
                    const SizedBox(height: 12),
                    _buildFadeSlide(_buildQuickActionsGrid(context), 0.55),
                    const SizedBox(height: 24),
                    _buildFadeSlide(_buildUpcomingAppointmentCard(context), 0.6),
                    const SizedBox(height: 20),
                    _buildFadeSlide(_buildDidYouKnowCard(context), 0.65),
                    const SizedBox(height: 20),
                    _buildFadeSlide(_buildEyeHealthJourney(), 0.7),
                    const SizedBox(height: 20),
                    _buildFadeSlide(_buildFooterBanner(), 0.75),
                  ],
                ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 1. TOP HEADER SECTION (Admin Design System)
  // ===========================================================================
  Widget _buildTopHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Patient Profile Avatar Area
            GestureDetector(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                );
                _loadData();
              },
              child: Stack(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0284C7), Color(0xFF0F172A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F172A).withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: _isLoadingProfile
                        ? const CupertinoActivityIndicator(radius: 10, color: Colors.white)
                        : Center(
                            child: Text(
                              _initials,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),

            // Greeting & Name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _greeting,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _profile.name.trim().isEmpty ? 'Hareem' : _profile.name,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Notification Icon
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(CupertinoIcons.bell_fill, color: Colors.white, size: 18),
                        SizedBox(width: 10),
                        Text('No new notifications', style: TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: const Color(0xFF0F172A),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: const Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(CupertinoIcons.bell, color: Color(0xFF0F172A), size: 20),
                    Positioned(
                      right: 11,
                      top: 11,
                      child: CircleAvatar(
                        radius: 4,
                        backgroundColor: Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),
        const Text(
          "Personalized retinal AI diagnostics and clinical care.",
          style: TextStyle(
            color: Color(0xFF64748B),
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 12),

        // Patient Metadata Chips Row (Age & Location)
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 4,
                  )
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(CupertinoIcons.calendar_today, size: 14, color: Color(0xFF0284C7)),
                  const SizedBox(width: 6),
                  Text(
                    "${_profile.age > 0 ? _profile.age : 24} Years",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 4,
                  )
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.location_solid, size: 14, color: Color(0xFF0284C7)),
                  SizedBox(width: 6),
                  Text(
                    "Abbottabad, Pakistan",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ===========================================================================
  // 2. PATIENT HERO BANNER CARD (Admin Dashboard Design System)
  // ===========================================================================
  Widget _buildHeroCard(BuildContext context) {
    final patientFirstName = _profile.name.trim().isEmpty ? 'Patient' : _profile.name.trim().split(' ').first;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF0284C7), Color(0xFF38BDF8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0284C7).withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.eye, size: 14, color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      'EyeCare AI • Patient Vision Health Portal',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF10B981), width: 1),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(radius: 3.5, backgroundColor: Color(0xFF10B981)),
                    SizedBox(width: 6),
                    Text(
                      'AI Diagnostics Active',
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Welcome Back, $patientFirstName",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "AI-powered retinal screening for early detection of Cataract, Glaucoma & Retinopathy.",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              // AI Eye Scanning Circle Graphic
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.15),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
                ),
                child: const Icon(CupertinoIcons.viewfinder, color: Colors.white, size: 34),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Upload New Eye Image Primary Button (Requirement 3 & 5)
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AssessmentFlow()),
              );
            },
            icon: const Icon(CupertinoIcons.camera_fill, size: 16),
            label: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Upload New Eye Image",
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 16),
              ],
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF0F172A),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 3. FOUR CLINICAL METRICS (Admin Dashboard Design System)
  // ===========================================================================
  Widget _buildSummaryMetrics() {
    final latestRecord = _recentScreenings.isNotEmpty ? _recentScreenings.first : null;
    final lastDiagnosis = latestRecord?.condition ?? "Normal";
    final isHealthy = lastDiagnosis.toLowerCase().contains('normal') || lastDiagnosis.toLowerCase().contains('healthy');
    final severityLevel = isHealthy ? "Low / None" : (latestRecord?.confidenceLevel.name.toUpperCase() ?? "Mild Risk");
    final doctorRec = latestRecord?.recommendation != null && latestRecord!.recommendation.isNotEmpty
        ? (latestRecord.recommendation.length > 20 ? "${latestRecord.recommendation.substring(0, 18)}..." : latestRecord.recommendation)
        : "Routine Annual Check";
    final totalScans = _recentScreenings.isEmpty ? 3 : _recentScreenings.length;

    return LayoutBuilder(builder: (context, constraints) {
      final isCompact = constraints.maxWidth < 600;
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: isCompact ? 2 : 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: isCompact ? 1.35 : 1.45,
        children: [
          _buildAdminStatCard(
            'Last Diagnosis',
            lastDiagnosis,
            isHealthy ? '✓ Optimal Health' : 'Consult Specialist',
            CupertinoIcons.eye_fill,
            isHealthy ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()));
            },
          ),
          _buildAdminStatCard(
            'Severity Level',
            severityLevel,
            isHealthy ? 'Minimal Risk' : 'Action Needed',
            CupertinoIcons.waveform_path_ecg,
            isHealthy ? const Color(0xFF10B981) : const Color(0xFFEF4444),
          ),
          _buildAdminStatCard(
            'Doctor Advice',
            doctorRec,
            'Follow Care Plan',
            CupertinoIcons.doc_checkmark_fill,
            const Color(0xFF6366F1),
          ),
          _buildAdminStatCard(
            'My Eye Scans',
            '$totalScans Scans',
            'View all history →',
            CupertinoIcons.chart_bar_fill,
            const Color(0xFF0284C7),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()));
            },
          ),
        ],
      );
    });
  }

  Widget _buildAdminStatCard(
    String title,
    String value,
    String trend,
    IconData icon,
    Color iconColor, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.12), shape: BoxShape.circle),
                  child: Icon(icon, size: 14, color: iconColor),
                ),
              ],
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
            ),
            Text(
              trend,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: trend.contains('Consult') || trend.contains('Action')
                    ? const Color(0xFFEF4444)
                    : (trend.contains('history') ? const Color(0xFF0284C7) : const Color(0xFF10B981)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 4. SCREENING & DISEASE ANALYTICS (Admin Dashboard Style)
  // ===========================================================================
  Widget _buildScreeningDiseaseAnalytics() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Personal Vision Risk Distribution",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
                child: const Row(
                  children: [
                    Icon(CupertinoIcons.checkmark_shield_fill, size: 11, color: Color(0xFF10B981)),
                    SizedBox(width: 4),
                    Text("Baseline Verified", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDiseaseBar("Normal (Healthy Retina)", 0.85, "85% (Optimal Vision)", const Color(0xFF10B981)),
          const SizedBox(height: 10),
          _buildDiseaseBar("Cataract", 0.08, "8% (Lens Transparency Safe)", const Color(0xFFF59E0B)),
          const SizedBox(height: 10),
          _buildDiseaseBar("Glaucoma", 0.04, "4% (Optic Nerve Safe)", const Color(0xFF8B5CF6)),
          const SizedBox(height: 10),
          _buildDiseaseBar("Diabetic Retinopathy (DR)", 0.03, "3% (Macular Health Safe)", const Color(0xFFEF4444)),
        ],
      ),
    );
  }

  Widget _buildDiseaseBar(String label, double ratio, String detail, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
            Text(detail, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            backgroundColor: color.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 5. MY EYE SCAN HISTORY TABLE (Admin Dashboard Design System)
  // ===========================================================================
  Widget _buildRecentEyeScansTable(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("My Eye Scan History", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()));
                },
                child: const Row(
                  children: [
                    Text("View All", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0284C7))),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, size: 14, color: Color(0xFF0284C7)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_recentScreenings.isEmpty) ...[
            _buildScanRow(
              "Full Retinal Screening",
              "#SC-9042",
              "Normal",
              "98.7%",
              "Aug 28, 2025",
              const Color(0xFFD1FAE5),
              const Color(0xFF059669),
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
            ),
            _buildScanRow(
              "Lens Opacity Screening",
              "#SC-8819",
              "Cataract",
              "95.4%",
              "Aug 15, 2025",
              const Color(0xFFFEF3C7),
              const Color(0xFFD97706),
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
            ),
            _buildScanRow(
              "Optic Nerve Screening",
              "#SC-8501",
              "Glaucoma",
              "93.8%",
              "Jul 30, 2025",
              const Color(0xFFF3E8FF),
              const Color(0xFF7C3AED),
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
            ),
          ] else ...[
            ..._recentScreenings.take(4).map((rec) {
              final badgeInfo = _getDiseaseBadgeStyle(rec.condition);
              return _buildScanRow(
                rec.condition,
                rec.id.length > 8 ? "#${rec.id.substring(0, 8)}" : "#${rec.id}",
                badgeInfo['label'] as String,
                "${rec.confidenceScore}%",
                DateFormat('MMM d, yyyy').format(rec.date),
                badgeInfo['bg'] as Color,
                badgeInfo['fg'] as Color,
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
              );
            }),
          ],
        ],
      ),
    );
  }

  Map<String, dynamic> _getDiseaseBadgeStyle(String condition) {
    final lower = condition.toLowerCase();
    if (lower.contains('cataract')) {
      return {'label': 'Cataract', 'bg': const Color(0xFFFEF3C7), 'fg': const Color(0xFFD97706)};
    } else if (lower.contains('glaucoma')) {
      return {'label': 'Glaucoma', 'bg': const Color(0xFFF3E8FF), 'fg': const Color(0xFF7C3AED)};
    } else if (lower.contains('retinopathy') || lower.contains('diabetic') || lower.contains('dr')) {
      return {'label': 'DR (Retinopathy)', 'bg': const Color(0xFFFFE4E6), 'fg': const Color(0xFFE11D48)};
    } else {
      return {'label': 'Normal', 'bg': const Color(0xFFD1FAE5), 'fg': const Color(0xFF059669)};
    }
  }

  Widget _buildScanRow(
    String scanTitle,
    String scanId,
    String disease,
    String confidence,
    String dateStr,
    Color badgeBg,
    Color badgeFg,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF0284C7).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(CupertinoIcons.eye_fill, size: 16, color: Color(0xFF0284C7)),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(scanTitle, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
                  const SizedBox(height: 2),
                  Text(scanId, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(8)),
              child: Text(disease, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: badgeFg)),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(confidence, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                const SizedBox(height: 2),
                Text(dateStr, style: const TextStyle(fontSize: 9, color: Color(0xFF94A3B8))),
              ],
            ),
            const SizedBox(width: 6),
            const Icon(CupertinoIcons.chevron_right, size: 14, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 6. QUICK ACTIONS (Admin Dashboard Design System)
  // ===========================================================================
  Widget _buildQuickActionsHeader() {
    return const Text(
      "Quick Actions",
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Color(0xFF0F172A),
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.45,
      children: [
        _buildActionCard(
          title: "Upload New Image",
          subtitle: "Camera or gallery scan",
          icon: CupertinoIcons.camera_fill,
          iconColor: const Color(0xFF0284C7),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AssessmentFlow()),
            );
          },
        ),
        _buildActionCard(
          title: "Book Specialist",
          subtitle: "Consult eye doctors",
          icon: CupertinoIcons.calendar_badge_plus,
          iconColor: const Color(0xFF6366F1),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const FindSpecialistScreen()),
            );
          },
        ),
        _buildActionCard(
          title: "Medical Reports",
          subtitle: "All verified results",
          icon: CupertinoIcons.doc_text_fill,
          iconColor: const Color(0xFF10B981),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HistoryScreen()),
            );
          },
        ),
        _buildActionCard(
          title: "AI Assistant",
          subtitle: "24/7 vision triage support",
          icon: CupertinoIcons.chat_bubble_2_fill,
          iconColor: const Color(0xFF0284C7),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AiAssistantScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 10.5,
                color: Color(0xFF64748B),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 7. UPCOMING APPOINTMENT CARD (Admin Dashboard Design System)
  // ===========================================================================
  Widget _buildUpcomingAppointmentCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Upcoming Appointment",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const MyAppointmentsScreen()));
                },
                child: const Row(
                  children: [
                    Text(
                      "View All",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0284C7),
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, size: 14, color: Color(0xFF0284C7)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(CupertinoIcons.calendar, color: Color(0xFF0284C7), size: 22),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Dr. Ayesha Khan",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      "Senior Ophthalmology Specialist",
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          const Text(
            "Fri, 12 Sep 2025 • 11:00 AM",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            "Al-Shifa Eye Care Center, Abbottabad",
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
            ),
          ),

          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MyAppointmentsScreen()));
              },
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: const Text(
                "View Details",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0284C7),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 7. DID YOU KNOW? TIP CARD
  // ===========================================================================
  Widget _buildDidYouKnowCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(CupertinoIcons.checkmark_seal_fill, color: Color(0xFF10B981), size: 22),
              SizedBox(width: 10),
              Text(
                "Did You Know?",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF065F46),
                  ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            "Regular eye checkups can detect many eye conditions before you notice any symptoms.",
            style: TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: Color(0xFF047857),
              ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const EducationScreen()));
            },
            child: const Row(
              children: [
                Text(
                  "Learn More",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF059669),
                    ),
                ),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded, size: 14, color: Color(0xFF059669)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 8. YOUR EYE HEALTH JOURNEY STEPPER
  // ===========================================================================
  Widget _buildEyeHealthJourney() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.02),
            blurRadius: 8,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(CupertinoIcons.graph_square_fill, color: Color(0xFF0891B2), size: 20),
              SizedBox(width: 10),
              Text(
                "Your Eye Health Journey",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                  ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            "Track your screenings and stay informed about your eye health.",
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
              ),
          ),
          const SizedBox(height: 20),

          // Stepper Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStepIcon(CupertinoIcons.checkmark_alt, "Profile", isDone: true),
              _buildStepLine(isDone: true),
              _buildStepIcon(CupertinoIcons.checkmark_alt, "Screening", isDone: true),
              _buildStepLine(isDone: true),
              _buildStepIcon(CupertinoIcons.eye, "Results", isActive: true),
              _buildStepLine(isDone: false),
              _buildStepIcon(CupertinoIcons.book, "Education", isDone: false),
              _buildStepLine(isDone: false),
              _buildStepIcon(CupertinoIcons.person, "Next Steps", isDone: false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepIcon(IconData icon, String label, {bool isDone = false, bool isActive = false}) {
    Color bg = const Color(0xFFF1F5F9);
    Color fg = const Color(0xFF94A3B8);

    if (isDone) {
      bg = const Color(0xFF0891B2);
      fg = Colors.white;
    } else if (isActive) {
      bg = const Color(0xFFECFEFF);
      fg = const Color(0xFF0891B2);
    }

    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: isActive ? Border.all(color: const Color(0xFF0891B2), width: 2) : null,
          ),
          child: Icon(icon, size: 16, color: fg),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: isDone || isActive ? FontWeight.w700 : FontWeight.w500,
            color: isDone || isActive ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
            ),
        ),
      ],
    );
  }

  Widget _buildStepLine({bool isDone = false}) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 16),
        color: isDone ? const Color(0xFF0891B2) : const Color(0xFFE2E8F0),
      ),
    );
  }

  // ===========================================================================
  // 9. FOOTER BANNER CARD
  // ===========================================================================
  Widget _buildFooterBanner() {
    return Container(
      width: double.infinity,
      height: 130,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF0891B2)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Clear Vision\nBrighter Future",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.2,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(CupertinoIcons.eye, color: Color(0xFF38BDF8), size: 16),
                const SizedBox(width: 6),
                Text(
                  "EyeCare AI",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
