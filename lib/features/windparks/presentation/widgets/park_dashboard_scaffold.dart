import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../shell/screen_header.dart';
import '../windparks_providers.dart';
import '../../data/models/windparks_models.dart';

/// Gemeinsames Gerüst der vier Park-Dashboard-Tabs (Live · Wirkung · Größe ·
/// Technik): Kopfzeile, Park-Zeile und die umschaltende Tab-Leiste. Der
/// jeweilige Screen reicht nur seinen Inhalt als [child] herein.
class ParkDashboardScaffold extends ConsumerStatefulWidget {
  const ParkDashboardScaffold({
    super.key,
    required this.parkId,
    required this.parkName,
    required this.parkSubtitle,
    required this.activeTab,
    required this.recentSummary,
    required this.child,
  });

  final String parkId;
  final String parkName;
  final String parkSubtitle;
  final int activeTab; // 0 Live · 1 Wirkung · 2 Größe · 3 Technik
  final WindparkSummary recentSummary;
  final Widget child;

  static const _tabs = ['Live', 'Wirkung', 'Größe', 'Technik'];
  static const _paths = ['live', 'wirkung', 'groesse', 'technik'];

  @override
  ConsumerState<ParkDashboardScaffold> createState() =>
      _ParkDashboardScaffoldState();
}

class _ParkDashboardScaffoldState extends ConsumerState<ParkDashboardScaffold> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () =>
          ref.read(windparksActionsProvider).recordViewed(widget.recentSummary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSaved = ref.watch(isParkSavedProvider(widget.parkId));

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context, isSaved),
              const SizedBox(height: 16),
              _parkRow(),
              const SizedBox(height: 8),
              _tabBar(context),
              const SizedBox(height: 16),
              widget.child,
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, bool isSaved) {
    return Row(
      children: [
        CircleBackButton(onTap: () => context.pop()),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Park-Dashboard',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.parkName} · ${ParkDashboardScaffold._tabs[widget.activeTab]}',
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.2,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: AppColors.darkGreen,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => ref
                .read(windparksActionsProvider)
                .toggleSaved(widget.recentSummary),
            child: SizedBox(
              width: 36,
              height: 36,
              child: Icon(
                isSaved ? Icons.bookmark : Icons.bookmark_border,
                size: 18,
                color: AppColors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _parkRow() {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(10),
          ),
          child: SvgPicture.asset(
            'assets/icons/ic_windrad.svg',
            width: 22,
            height: 22,
            colorFilter: const ColorFilter.mode(
              AppColors.white,
              BlendMode.srcIn,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.parkName,
                style: const TextStyle(
                  fontSize: 17,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.parkSubtitle,
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.2,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tabBar(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0x1A1F2A24), width: 0.8),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < ParkDashboardScaffold._tabs.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: i == widget.activeTab
                    ? null
                    : () => context.pushReplacement(
                        '/windparks/park/${widget.parkId}/${ParkDashboardScaffold._paths[i]}',
                      ),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: i == widget.activeTab
                            ? AppColors.darkGreen
                            : Colors.transparent,
                        width: 1.6,
                      ),
                    ),
                  ),
                  child: Text(
                    ParkDashboardScaffold._tabs[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: i == widget.activeTab
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: i == widget.activeTab
                          ? AppColors.darkGreen
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
