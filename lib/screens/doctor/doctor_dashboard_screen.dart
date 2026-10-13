import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/doctor_profile.dart';
import '../../models/doctor_appointment.dart';
import '../../services/doctor_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/unified_full_month_calendar.dart';
import 'widgets/appointment_card.dart';
import 'widgets/patient_request_card.dart';
import 'doctor_patients_screen.dart';

class DoctorDashboardScreen extends StatefulWidget {
  final Function(int)? onNavigateTab;
  const DoctorDashboardScreen({super.key, this.onNavigateTab});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  final DoctorService _service = DoctorService();
  DoctorProfile? _profile;
  Map<String, int> _stats = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final profile = await _service.getDoctorProfile();
      final stats = await _service.getDashboardStats();
      if (mounted) {
        setState(() {
          _profile = profile;
          _stats = stats;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1100;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        bottom: false,
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF0284C7),
                ),
              )
            : RefreshIndicator(
                onRefresh: _loadData,
                color: const Color(0xFF0284C7),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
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
                          _buildDoctorHeroBanner(),
                          const SizedBox(height: 20),
                          _buildSectionHeader('Clinical Performance & Overview', null),
                          const SizedBox(height: 12),
                          _buildStatsGrid(),
                          const SizedBox(height: 24),
                          _buildScreeningDiseaseAnalytics(),
                          const SizedBox(height: 24),
                          _buildRecentEyeScansTable(),
                          const SizedBox(height: 24),
                          _buildSectionHeader('Pending Patient Requests', () {
                            widget.onNavigateTab?.call(1);
                          }),
                          const SizedBox(height: 12),
                          _buildPendingRequests(),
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
                          _buildSectionHeader('Clinical Quick Actions', null),
                          const SizedBox(height: 12),
                          _buildQuickActions(),
                          const SizedBox(height: 24),
                          _buildSectionHeader("Today's & Upcoming Schedule", () {
                            widget.onNavigateTab?.call(1);
                          }),
                          const SizedBox(height: 12),
                          _buildUpcomingAppointments(),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDoctorHeroBanner(),
                    const SizedBox(height: 20),
                    _buildSectionHeader('Clinical Performance & Overview', null),
                    const SizedBox(height: 12),
                    _buildStatsGrid(),
                    const SizedBox(height: 24),
                    _buildScreeningDiseaseAnalytics(),
                    const SizedBox(height: 24),
                    _buildRecentEyeScansTable(),
                    const SizedBox(height: 24),
                    _buildSectionHeader('Clinical Quick Actions', null),
                    const SizedBox(height: 12),
                    _buildQuickActions(),
                    const SizedBox(height: 24),
                    _buildSectionHeader('Pending Patient Requests', () {
                      widget.onNavigateTab?.call(1);
                    }),
                    const SizedBox(height: 12),
                    _buildPendingRequests(),
                    const SizedBox(height: 24),
                    _buildSectionHeader("Today's & Upcoming Schedule", () {
                      widget.onNavigateTab?.call(1);
                    }),
                    const SizedBox(height: 12),
                    _buildUpcomingAppointments(),
                  ],
                ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 1. DOCTOR HERO BANNER CARD (Admin Dashboard Design System)
  // ===========================================================================
  Widget _buildDoctorHeroBanner() {
    final doctorName = _profile?.name ?? 'Specialist';
    final specialization = _profile?.specialization ?? 'Ophthalmology Specialist';
    final isAvailable = _profile?.isAvailable ?? true;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF0284C7), Color(0xFF38BDF8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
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
                      'EyeCare AI • Ophthalmology Clinical Portal',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              _buildAvailabilityToggleBadge(isAvailable),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome Back, Dr. ${doctorName.split(' ').first}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$specialization • AI diagnostic validation & patient care.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              // Doctor Avatar / AI Eye Scanner Graphic Ring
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
        ],
      ),
    );
  }

  Widget _buildAvailabilityToggleBadge(bool isAvailable) {
    return GestureDetector(
      onTap: () async {
        final newStatus = !isAvailable;
        setState(() {
          if (_profile != null) {
            _profile = _profile!.copyWith(isAvailable: newStatus);
          }
        });
        await _service.setAvailability(newStatus);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                newStatus ? 'Clinic Status: Available' : 'Clinic Status: Busy / Off',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              backgroundColor: newStatus ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isAvailable
              ? const Color(0xFF10B981).withValues(alpha: 0.25)
              : const Color(0xFFF59E0B).withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isAvailable ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: isAvailable ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              isAvailable ? 'Available' : 'Busy / Off',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. CLINICAL STATS GRID (Admin Dashboard Style: 4 Primary Metrics)
  // ===========================================================================
  Widget _buildStatsGrid() {
    final totalPatients = _stats['totalPatients'] ?? 36;
    final pendingScans = _stats['pending'] ?? 4;
    final verifiedReports = _stats['completed'] ?? 28;
    final apptRequests = _stats['upcoming'] ?? 7;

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
          _buildAdminStatCard('Total Patients', '$totalPatients', '↑ 14% this month', CupertinoIcons.person_2_fill, const Color(0xFF0284C7)),
          _buildAdminStatCard('Pending Scans', '$pendingScans', 'Action required', CupertinoIcons.viewfinder, const Color(0xFFF59E0B)),
          _buildAdminStatCard('Verified Reports', '$verifiedReports', '↑ 98% accuracy', CupertinoIcons.checkmark_shield_fill, const Color(0xFF10B981)),
          _buildAdminStatCard('Appointment Requests', '$apptRequests', '↑ 4 new today', CupertinoIcons.calendar, const Color(0xFF6366F1)),
        ],
      );
    });
  }

  Widget _buildAdminStatCard(String title, String value, String trend, IconData icon, Color iconColor) {
    return Container(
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
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
          Text(
            trend,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: trend.contains('Action') ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 3. SCREENING & DISEASE ANALYTICS (Admin Dashboard Style)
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
                "Clinical Scan Distribution",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
                child: const Text("This Month", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDiseaseBar("Normal Eye", 0.54, "54% (Clear Retina)", const Color(0xFF10B981)),
          const SizedBox(height: 10),
          _buildDiseaseBar("Cataract", 0.22, "22% (Lens Opacity)", const Color(0xFFF59E0B)),
          const SizedBox(height: 10),
          _buildDiseaseBar("Glaucoma", 0.14, "14% (Optic Nerve Cupping)", const Color(0xFF8B5CF6)),
          const SizedBox(height: 10),
          _buildDiseaseBar("Diabetic Retinopathy", 0.10, "10% (Microaneurysms)", const Color(0xFFEF4444)),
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
  // 4. RECENT EYE SCANS TABLE (Disease Type & Confidence Score)
  // ===========================================================================
  Widget _buildRecentEyeScansTable() {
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
              const Text("Recent Eye Scans & AI Validation", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text("AI Model v2.4", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0284C7))),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildScanRow("Zainab Bibi", "#SC-9042", "Normal", "98.7%", "10 mins ago", const Color(0xFFD1FAE5), const Color(0xFF059669)),
          _buildScanRow("Tariq Mahmood", "#SC-9041", "Cataract", "95.4%", "1 hour ago", const Color(0xFFFEF3C7), const Color(0xFFD97706)),
          _buildScanRow("Hamza Malik", "#SC-9040", "Glaucoma", "93.8%", "3 hours ago", const Color(0xFFF3E8FF), const Color(0xFF7C3AED)),
          _buildScanRow("Rashid Minhas", "#SC-9039", "Diabetic Retinopathy", "91.2%", "Today", const Color(0xFFFFE4E6), const Color(0xFFE11D48)),
          _buildScanRow("Sobia Khan", "#SC-9038", "Normal", "99.1%", "Yesterday", const Color(0xFFD1FAE5), const Color(0xFF059669)),
        ],
      ),
    );
  }

  Widget _buildScanRow(String patient, String scanId, String disease, String confidence, String time, Color badgeBg, Color badgeFg) {
    return Container(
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
                Text(patient, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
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
              Text(time, style: const TextStyle(fontSize: 9, color: Color(0xFF94A3B8))),
            ],
          ),
        ],
      ),
    );
  }

  /// 6. QUICK ACTIONS - View Appointments, Patients, Screening Results, Profile
  Widget _buildQuickActions() {
    final actions = [
      _QuickActionData("Appointments", Icons.calendar_month_outlined, AppTheme.primaryTeal, () {
        widget.onNavigateTab?.call(1);
      }),
      _QuickActionData("Patients", Icons.people_alt_outlined, const Color(0xFF6366F1), () {
        widget.onNavigateTab?.call(2);
      }),
      _QuickActionData("Screenings", Icons.remove_red_eye_outlined, AppTheme.aiTeal, () {
        widget.onNavigateTab?.call(2);
      }),
      _QuickActionData("My Profile", Icons.person_outline_rounded, AppTheme.primaryNavy, () {
        widget.onNavigateTab?.call(3);
      }),
    ];

    return Row(
      children: actions
          .map((act) => Expanded(
                child: GestureDetector(
                  onTap: act.onTap,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderLight, width: 0.9),
                      boxShadow: AppTheme.subtleShadowLight,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: act.color.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(act.icon, color: act.color, size: 20),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          act.label,
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryNavy,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback? onSeeAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.manrope(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryNavy,
            letterSpacing: -0.3,
          ),
        ),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            child: Text(
              'See All',
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryTeal,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPendingRequests() {
    return StreamBuilder<List<DoctorAppointment>>(
      stream: _service.streamPendingRequests(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingCard();
        }
        final requests = snapshot.data ?? [];
        if (requests.isEmpty) {
          return const _EmptyCard(
            icon: Icons.inbox_outlined,
            message: 'No pending patient requests',
          );
        }
        final shown = requests.take(3).toList();
        return Column(
          children: shown
              .map((appt) => PatientRequestCard(
                    appointment: appt,
                    onAccept: () => _handleAccept(appt),
                    onReject: () => _handleReject(appt),
                    onReschedule: () => _handleReschedule(context, appt),
                    onViewProfile: () => _viewPatient(context, appt.patientId),
                  ))
              .toList(),
        );
      },
    );
  }

  Widget _buildUpcomingAppointments() {
    return StreamBuilder<List<DoctorAppointment>>(
      stream: _service.streamUpcomingAppointments(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingCard();
        }
        final appointments = snapshot.data ?? [];

        // Build map of event counts for calendar
        final Map<DateTime, int> eventCounts = {};
        for (var appt in appointments) {
          final dayKey = DateTime(appt.scheduledAt.year, appt.scheduledAt.month, appt.scheduledAt.day);
          eventCounts[dayKey] = (eventCounts[dayKey] ?? 0) + 1;
        }

        return Column(
          children: [
            UnifiedFullMonthCalendar(
              eventCounts: eventCounts,
              onDateSelected: (date) {
                // Future filtering or date selection interaction
              },
            ),
            const SizedBox(height: 16),
            if (appointments.isEmpty)
              const _EmptyCard(
                icon: Icons.calendar_today_outlined,
                message: 'No upcoming appointments scheduled',
              )
            else
              ...appointments.take(3).map((appt) => AppointmentCard(
                    appointment: appt,
                    onTap: () => _showAppointmentDetail(context, appt),
                  )),
          ],
        );
      },
    );
  }

  // ─── Actions ────────────────────────────────────────────────────────────────

  Future<void> _handleAccept(DoctorAppointment appt) async {
    try {
      await _service.acceptAppointment(appt.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Appointment with ${appt.patientName} confirmed.', style: GoogleFonts.manrope()),
            backgroundColor: AppTheme.statusGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e', style: GoogleFonts.manrope()), backgroundColor: AppTheme.statusRed),
        );
      }
    }
  }

  Future<void> _handleReject(DoctorAppointment appt) async {
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Reject Appointment',
            style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Rejecting appointment for ${appt.patientName}.',
                style: GoogleFonts.manrope()),
            const SizedBox(height: 16),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                hintText: 'Enter reason for rejection',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Cancel', style: GoogleFonts.manrope())),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.statusRed),
            child: Text('Reject', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _service.rejectAppointment(appt.id, reason: reasonCtrl.text);
    }
  }

  Future<void> _handleReschedule(BuildContext context, DoctorAppointment appt) async {
    await showRescheduleDialog(context, appt, _service);
  }

  void _viewPatient(BuildContext context, String patientId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DoctorPatientsScreen(initialPatientId: patientId),
      ),
    );
  }

  void _showAppointmentDetail(BuildContext context, DoctorAppointment appt) {
    showAppointmentDetailSheet(context, appt, _service, onChanged: _loadData);
  }
}

// ─── Helper Dialogs ──────────────────────────────────────────────────────────

Future<void> showRescheduleDialog(
    BuildContext context, DoctorAppointment appt, DoctorService service) async {
  DateTime selectedDate = appt.scheduledAt;
  TimeOfDay selectedTime = TimeOfDay.fromDateTime(appt.scheduledAt);
  final reasonCtrl = TextEditingController();

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Reschedule Appointment',
            style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.calendar_today, color: AppTheme.primaryTeal),
                title: Text('Date', style: GoogleFonts.manrope()),
                subtitle: Text(
                  '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                  style: GoogleFonts.manrope(fontWeight: FontWeight.w600),
                ),
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (d != null) setState(() => selectedDate = d);
                },
              ),
              ListTile(
                leading: const Icon(Icons.access_time, color: AppTheme.primaryTeal),
                title: Text('Time', style: GoogleFonts.manrope()),
                subtitle: Text(
                  selectedTime.format(ctx),
                  style: GoogleFonts.manrope(fontWeight: FontWeight.w600),
                ),
                onTap: () async {
                  final t = await showTimePicker(
                      context: ctx, initialTime: selectedTime);
                  if (t != null) setState(() => selectedTime = t);
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: reasonCtrl,
                decoration: const InputDecoration(
                  labelText: 'Reason (optional)',
                  hintText: 'Reason for rescheduling',
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: GoogleFonts.manrope())),
          ElevatedButton(
            onPressed: () async {
              final newDateTime = DateTime(
                selectedDate.year,
                selectedDate.month,
                selectedDate.day,
                selectedTime.hour,
                selectedTime.minute,
              );
              await service.rescheduleAppointment(appt.id, newDateTime,
                  reason: reasonCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text('Reschedule', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    ),
  );
}

Future<void> showAppointmentDetailSheet(
  BuildContext context,
  DoctorAppointment appt,
  DoctorService service, {
  VoidCallback? onChanged,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AppointmentDetailSheet(
        appt: appt, service: service, onChanged: onChanged),
  );
}

class _AppointmentDetailSheet extends StatefulWidget {
  final DoctorAppointment appt;
  final DoctorService service;
  final VoidCallback? onChanged;
  const _AppointmentDetailSheet(
      {required this.appt, required this.service, this.onChanged});

  @override
  State<_AppointmentDetailSheet> createState() =>
      _AppointmentDetailSheetState();
}

class _AppointmentDetailSheetState extends State<_AppointmentDetailSheet> {
  late TextEditingController _notesCtrl;
  late TextEditingController _diagnosisCtrl;
  late TextEditingController _recoCtrl;

  @override
  void initState() {
    super.initState();
    _notesCtrl = TextEditingController(text: widget.appt.notes ?? '');
    _diagnosisCtrl = TextEditingController(text: widget.appt.diagnosis ?? '');
    _recoCtrl = TextEditingController(text: widget.appt.recommendations ?? '');
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _diagnosisCtrl.dispose();
    _recoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Text('Appointment Details',
                    style: GoogleFonts.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryNavy)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: AppTheme.textLightSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Patient header
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppTheme.primaryTeal.withValues(alpha: 0.1),
                        child: Text(
                          widget.appt.patientName.isNotEmpty
                              ? widget.appt.patientName[0].toUpperCase()
                              : 'P',
                          style: GoogleFonts.manrope(
                              color: AppTheme.primaryTeal,
                              fontSize: 22,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.appt.patientName,
                              style: GoogleFonts.manrope(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryNavy)),
                          Text(
                              '${widget.appt.patientAge} yrs • ${widget.appt.patientGender}',
                              style: GoogleFonts.manrope(
                                  fontSize: 13,
                                  color: AppTheme.textLightSecondary)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  // Notes section
                  _sectionTitle('Doctor Notes'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Add clinical observations...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sectionTitle('Diagnosis / Assessment'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _diagnosisCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Enter diagnosis...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sectionTitle('Recommendations'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _recoCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Enter recommendations...',
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Action buttons
                  if (widget.appt.status == AppointmentStatus.confirmed ||
                      widget.appt.status == AppointmentStatus.rescheduled)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.task_alt),
                        label: Text('Mark as Completed', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
                        onPressed: _completeAppointment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.statusGreen,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.save_outlined),
                      label: Text('Save Notes', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
                      onPressed: _saveNotes,
                    ),
                  ),
                  if (widget.appt.status == AppointmentStatus.confirmed ||
                      widget.appt.status == AppointmentStatus.pending) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.cancel_outlined,
                            color: AppTheme.statusRed),
                        label: Text('Cancel Appointment',
                            style: GoogleFonts.manrope(color: AppTheme.statusRed, fontWeight: FontWeight.w700)),
                        onPressed: () async {
                          final nav = Navigator.of(context);
                          await widget.service.cancelAppointment(widget.appt.id);
                          if (mounted) nav.pop();
                          widget.onChanged?.call();
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.statusRed),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
        title,
        style: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppTheme.primaryNavy,
        ),
      );

  Future<void> _completeAppointment() async {
    await widget.service.completeAppointment(
      widget.appt.id,
      notes: _notesCtrl.text,
      diagnosis: _diagnosisCtrl.text,
      recommendations: _recoCtrl.text,
    );
    if (mounted) {
      Navigator.pop(context);
      widget.onChanged?.call();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Appointment marked as completed.', style: GoogleFonts.manrope()),
        backgroundColor: AppTheme.statusGreen,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Future<void> _saveNotes() async {
    await widget.service.updateAppointmentNotes(widget.appt.id, _notesCtrl.text);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Notes saved.', style: GoogleFonts.manrope()),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }
}

// ─── Helper Widgets ───────────────────────────────────────────────────────────

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryTeal)),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyCard({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.subtleShadowLight,
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: AppTheme.textLightDisabled),
          const SizedBox(height: 8),
          Text(
            message,
            style: GoogleFonts.manrope(
              color: AppTheme.textLightSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionData {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  _QuickActionData(this.label, this.icon, this.color, this.onTap);
}
