import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme.dart';
import '../models/app_state.dart';
import '../widgets/shared.dart';
import 'viewer_screen.dart';
import 'group_summary_screen.dart';
import 'global_summary_screen.dart';
import 'landing_screen.dart';

class DateBrowserScreen extends StatelessWidget {
  const DateBrowserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final years = state.yearMap.keys.toList()..sort((a, b) => b.compareTo(a));
    final tot = state.totalAll;
    final rev = state.reviewedAll;

    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          SweepNavBar(
            onBack: () => _showBackDialog(context, state),
            showDone: true,
            doneLabel: 'Selesai →',
            onDone: () => Navigator.push(context, fadeRoute(const GlobalSummaryScreen())),
          ),
          // ── Full-width white sub-header band ───────────
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: kBgCard,
              border: Border(bottom: BorderSide(color: kBorder)),
            ),
            child: Column(
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              state.currentFolder?.split(RegExp(r'[/\\]')).last ?? 'Pilih Grup Foto',
                              style: const TextStyle(
                                fontFamily: kFontSans,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: kText,
                                letterSpacing: -0.5,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            '$rev / $tot direview',
                            style: const TextStyle(
                              fontFamily: kFontCode,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: kTextDim,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: kRoseDim,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              '${state.deletedAll} ditandai hapus',
                              style: const TextStyle(
                                fontFamily: kFontCode,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: kRose,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _ProgressBar(total: tot, nKeep: state.keptAll, nDelete: state.deletedAll, height: 3),
              ],
            ),
          ),
          // ── Unified white outliner table ───────────────
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: kBgCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: kBorder),
                    ),
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: years.length,
                      itemBuilder: (_, i) => _YearRow(year: years[i], state: state),
                    ),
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

// ── Back dialog helper ───────────────────────────
void _showBackDialog(BuildContext context, AppState state) {
  showDialog(
    context: context,
    builder: (_) => _BackConfirmDialog(
      onSaveAndExit: () {
        state.persistGroupSession();
        Navigator.pop(context);
        Navigator.pushAndRemoveUntil(context, fadeRoute(const LandingScreen()), (_) => false);
      },
      onDiscard: () {
        state.clearGroupSession();
        state.clearResumeSession();
        Navigator.pop(context);
        Navigator.pushAndRemoveUntil(context, fadeRoute(const LandingScreen()), (_) => false);
      },
      onCancel: () => Navigator.pop(context),
    ),
  );
}

class _BackConfirmDialog extends StatelessWidget {
  final VoidCallback onSaveAndExit, onDiscard, onCancel;
  const _BackConfirmDialog({
    required this.onSaveAndExit,
    required this.onDiscard,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return SweepDialogShell(
      width: 480,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Keluar dari sesi ini?',
            style: TextStyle(
              fontFamily: kFontSans,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: kText,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Progress kamu akan disimpan.\nKamu bisa lanjutin nanti dari halaman utama.',
            style: TextStyle(
              fontFamily: kFontSans,
              fontSize: 13,
              color: kTextDim,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                SweepButton(
                  label: 'Buang sesi',
                  outlined: true,
                  borderColor: kRose,
                  textColor: kRose,
                  height: 36,
                  width: 112,
                  onPressed: onDiscard,
                ),
                SweepButton(
                  label: 'Lanjut beberes',
                  height: 36,
                  width: 128,
                  onPressed: onCancel,
                ),
                SweepButton(
                  label: 'Simpan & ke utama',
                  bg: kInk,
                  hover: kInkHov,
                  textColor: Colors.white,
                  height: 36,
                  width: 154,
                  onPressed: onSaveAndExit,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Tri-color progress bar ────────────────────────
class _ProgressBar extends StatelessWidget {
  final int total, nKeep, nDelete;
  final double height;
  const _ProgressBar({
    required this.total,
    required this.nKeep,
    required this.nDelete,
    this.height = 3,
  });

  @override
  Widget build(BuildContext context) {
    if (total == 0) return SizedBox(height: height);
    return LayoutBuilder(
      builder: (_, c) {
        final w = c.maxWidth;
        final keepW = (nKeep / total * w).clamp(0.0, w);
        final deleteW = (nDelete / total * w).clamp(0.0, w - keepW);
        return ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: SizedBox(
            height: height,
            width: w,
            child: Stack(
              children: [
                Container(color: kBgDeep),
                Container(width: keepW, color: kTeal),
                Positioned(
                  left: keepW,
                  child: Container(width: deleteW, height: height, color: kRose),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Year row ──────────────────────────────────────
class _YearRow extends StatelessWidget {
  final int year;
  final AppState state;
  const _YearRow({required this.year, required this.state});

  @override
  Widget build(BuildContext context) {
    final yrPaths = state.pathsForYear(year);
    final (yrRev, yrTot) = state.progressFor(yrPaths);
    final yrDone = yrRev >= yrTot && yrTot > 0;
    final yrExecuted = state.isYearExecuted(year);
    final expanded = state.isYearExpanded(year);
    final moMap = state.yearMap[year] ?? {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: const BoxDecoration(
            color: kBg,
            border: Border(bottom: BorderSide(color: kBorder)),
          ),
          child: Row(
            children: [
              _ExpandBtn(
                expanded: expanded,
                color: kTextDim,
                onTap: () => state.toggleYear(year),
              ),
              const SizedBox(width: 8),
              Text(
                '$year',
                style: TextStyle(
                  fontFamily: kFontSans,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: yrExecuted ? kTextMuted : (yrDone ? kTeal : kText),
                  decoration: (yrExecuted || yrDone) ? TextDecoration.lineThrough : null,
                  decorationColor: yrExecuted ? kTextMuted : kTeal,
                  decorationThickness: 1.5,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '|',
                  style: TextStyle(
                    fontFamily: kFontCode,
                    fontSize: 12,
                    color: yrExecuted ? kTextMuted.withAlpha(80) : kBorderLt,
                  ),
                ),
              ),
              Text(
                '$yrRev / $yrTot',
                style: TextStyle(
                  fontFamily: kFontCode,
                  fontSize: 12,
                  color: yrExecuted ? kTextMuted : (yrDone ? kTeal : kTextMuted),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 14),
              SizedBox(
                width: 60,
                child: _ProgressBar(
                  total: yrTot,
                  nKeep: state.keepCountFor(yrPaths),
                  nDelete: state.deleteCountFor(yrPaths),
                  height: 4,
                ),
              ),
              const Spacer(),
              _IBtn(
                icon: Icons.play_arrow_rounded,
                label: 'Review semua',
                color: kText,
                hoverBg: kInk,
                hoverText: Colors.white,
                width: 122,
                height: 30,
                onTap: () {
                  state.launchGroupViewer(yrPaths, GroupKey(year, 0, 0));
                  _goViewer(context);
                },
              ),
              const SizedBox(width: 6),
              _IBtn(
                icon: Icons.bolt_rounded,
                label: 'Eksekusi',
                color: kTeal,
                hoverBg: kTeal,
                hoverText: Colors.white,
                width: 92,
                height: 30,
                onTap: () {
                  state.executeGroup(yrPaths, state.weekKeysForYear(year), GroupKey(year, 0, 0));
                  _goSummary(context);
                },
              ),
              const SizedBox(width: 6),
              _IBtn(
                icon: Icons.refresh_rounded,
                label: 'Reset',
                color: kRose,
                hoverBg: kRose,
                hoverText: Colors.white,
                width: 74,
                height: 30,
                onTap: () => state.resetGroupKeys(state.weekKeysForYear(year)),
              ),
            ],
          ),
        ),
        if (expanded)
          for (final mo in (moMap.keys.toList()..sort((a, b) => b.compareTo(a))))
            _MonthRow(year: year, month: mo, state: state),
      ],
    );
  }

  void _goViewer(BuildContext ctx) => Navigator.push(ctx, fadeRoute(const ViewerScreen(isGroupMode: true)));
  void _goSummary(BuildContext ctx) => Navigator.push(ctx, fadeRoute(const GroupSummaryScreen()));
}

// ── Month row ─────────────────────────────────────
class _MonthRow extends StatelessWidget {
  final int year, month;
  final AppState state;
  const _MonthRow({required this.year, required this.month, required this.state});

  @override
  Widget build(BuildContext context) {
    final moPaths = state.pathsForMonth(year, month);
    final (moRev, moTot) = state.progressFor(moPaths);
    final moDone = moRev >= moTot && moTot > 0;
    final moExecuted = state.isMonthExecuted(year, month);
    final expanded = state.isMonthExpanded(year, month);
    final moName = AppState.monthName(month);
    final wkMap = state.yearMap[year]?[month] ?? {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 46,
          padding: const EdgeInsets.only(left: 28, right: 14),
          decoration: const BoxDecoration(
            color: kBgCard,
            border: Border(bottom: BorderSide(color: Color(0xFFEFEFED))),
          ),
          child: Row(
            children: [
              _ExpandBtn(
                expanded: expanded,
                color: kTextDim,
                onTap: () => state.toggleMonth(year, month),
              ),
              const SizedBox(width: 8),
              Text(
                moName,
                style: TextStyle(
                  fontFamily: kFontSans,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: moExecuted ? kTextMuted : (moDone ? kTeal : kText),
                  decoration: (moExecuted || moDone) ? TextDecoration.lineThrough : null,
                  decorationColor: moExecuted ? kTextMuted : kTeal,
                  decorationThickness: 1.5,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '|',
                  style: TextStyle(
                    fontFamily: kFontCode,
                    fontSize: 11.5,
                    color: moExecuted ? kTextMuted.withAlpha(80) : kBorderLt,
                  ),
                ),
              ),
              Text(
                '$moRev / $moTot',
                style: TextStyle(
                  fontFamily: kFontCode,
                  fontSize: 11.5,
                  color: moExecuted ? kTextMuted : (moDone ? kTeal : kTextMuted),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 48,
                child: _ProgressBar(
                  total: moTot,
                  nKeep: state.keepCountFor(moPaths),
                  nDelete: state.deleteCountFor(moPaths),
                  height: 3,
                ),
              ),
              const Spacer(),
              _IBtn(
                icon: Icons.play_arrow_rounded,
                label: 'Review',
                color: kText,
                hoverBg: kInk,
                hoverText: Colors.white,
                width: 88,
                height: 28,
                onTap: () {
                  state.launchGroupViewer(moPaths, GroupKey(year, month, 0));
                  Navigator.push(context, fadeRoute(const ViewerScreen(isGroupMode: true)));
                },
              ),
              const SizedBox(width: 6),
              _IBtn(
                icon: Icons.bolt_rounded,
                color: kTeal,
                hoverBg: kTeal,
                hoverText: Colors.white,
                width: 30,
                height: 28,
                onTap: () {
                  state.executeGroup(moPaths, state.weekKeysForMonth(year, month), GroupKey(year, month, 0));
                  Navigator.push(context, fadeRoute(GroupSummaryScreen(label: '$moName $year')));
                },
              ),
              const SizedBox(width: 6),
              _IBtn(
                icon: Icons.refresh_rounded,
                color: kRose,
                hoverBg: kRose,
                hoverText: Colors.white,
                width: 30,
                height: 28,
                onTap: () => state.resetGroupKeys(state.weekKeysForMonth(year, month)),
              ),
            ],
          ),
        ),
        if (expanded)
          for (final wk in (wkMap.keys.toList()..sort()))
            _WeekRow(year: year, month: month, week: wk, state: state),
      ],
    );
  }
}

// ── Week row ──────────────────────────────────────
class _WeekRow extends StatelessWidget {
  final int year, month, week;
  final AppState state;
  const _WeekRow({required this.year, required this.month, required this.week, required this.state});

  @override
  Widget build(BuildContext context) {
    final key = GroupKey(year, month, week);
    final paths = state.dateGroups[key] ?? [];
    final (wkRev, wkTot) = state.progressFor(paths);
    final gp = state.groupProgress[key];
    final gpDecided = gp != null ? (gp.delete.length + gp.keep.length) : 0;
    final wkDone = wkTot > 0 && (wkRev >= wkTot || gpDecided >= wkTot);
    final wkExecuted = state.isWeekExecuted(key);
    final nDel = gp?.delete.length ?? 0;
    final moName = AppState.monthName(month);

    String dateRange = '';
    try {
      final dates = paths.map((p) => File(p).lastModifiedSync()).toList();
      if (dates.isNotEmpty) {
        dates.sort();
        final first = dates.first;
        final last = dates.last;
        if (first.day == last.day) {
          dateRange = '${first.day} $moName';
        } else {
          dateRange = '${first.day} – ${last.day} $moName';
        }
      }
    } catch (_) {}

    return Container(
      height: 44,
      padding: const EdgeInsets.only(left: 54, right: 14),
      decoration: const BoxDecoration(
        color: Color(0xFFFCFCFB),
        border: Border(bottom: BorderSide(color: Color(0xFFF3F3F0))),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: wkDone ? kTeal : kBorderLt,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Week $week',
            style: TextStyle(
              fontFamily: kFontSans,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: wkExecuted ? kTextMuted : (wkDone ? kTeal : kText),
              decoration: (wkExecuted || wkDone) ? TextDecoration.lineThrough : null,
              decorationColor: wkExecuted ? kTextMuted : kTeal,
              decorationThickness: 1.5,
            ),
          ),
          if (dateRange.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                '|',
                style: TextStyle(
                  fontFamily: kFontCode,
                  fontSize: 11,
                  color: wkExecuted ? kTextMuted.withAlpha(80) : kBorderLt,
                ),
              ),
            ),
            Text(
              dateRange,
              style: TextStyle(
                fontFamily: kFontSans,
                fontSize: 11.5,
                color: wkExecuted ? kTextMuted : (wkDone ? kTeal.withAlpha(200) : kTextMuted),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '|',
              style: TextStyle(
                fontFamily: kFontCode,
                fontSize: 11,
                color: wkExecuted ? kTextMuted.withAlpha(80) : kBorderLt,
              ),
            ),
          ),
          Text(
            '$wkRev / $wkTot',
            style: TextStyle(
              fontFamily: kFontCode,
              fontSize: 11.5,
              color: wkExecuted ? kTextMuted : (wkDone ? kTeal : kTextMuted),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (nDel > 0) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: kRoseDim,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '$nDel hapus',
                style: const TextStyle(
                  fontFamily: kFontSans,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: kRose,
                ),
              ),
            ),
          ],
          const Spacer(),
          _IBtn(
            icon: Icons.play_arrow_rounded,
            color: kText,
            hoverBg: kInk,
            hoverText: Colors.white,
            width: 30,
            height: 27,
            onTap: () {
              state.launchGroupViewer(paths, key);
              Navigator.push(context, fadeRoute(const ViewerScreen(isGroupMode: true)));
            },
          ),
          const SizedBox(width: 6),
          _IBtn(
            icon: Icons.bolt_rounded,
            color: kTeal,
            hoverBg: kTeal,
            hoverText: Colors.white,
            width: 30,
            height: 27,
            onTap: () {
              state.executeGroup(paths, [key], key);
              Navigator.push(context, fadeRoute(GroupSummaryScreen(label: 'Week $week · $moName $year')));
            },
          ),
          const SizedBox(width: 6),
          _IBtn(
            icon: Icons.refresh_rounded,
            color: kRose,
            hoverBg: kRose,
            hoverText: Colors.white,
            width: 30,
            height: 27,
            onTap: () => state.resetGroupKeys([key]),
          ),
        ],
      ),
    );
  }
}

// ── Icon button with optional label ──────────────
class _IBtn extends StatefulWidget {
  final IconData icon;
  final String? label;
  final Color color, hoverBg, hoverText;
  final double width, height;
  final VoidCallback onTap;
  const _IBtn({
    required this.icon,
    required this.color,
    required this.onTap,
    this.label,
    this.hoverBg = kBtnSecHov,
    this.hoverText = kText,
    this.width = 36,
    this.height = 36,
  });
  @override
  State<_IBtn> createState() => _IBtnState();
}

class _IBtnState extends State<_IBtn> {
  bool _hov = false;

  @override
  Widget build(BuildContext context) {
    final fg = _hov ? widget.hoverText : widget.color;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: widget.width,
          height: widget.height,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: _hov ? widget.hoverBg : kBgCard,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _hov ? widget.hoverBg : kBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.label != null) ...[
                Text(
                  widget.label!,
                  style: TextStyle(
                    fontFamily: kFontSans,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: fg,
                  ),
                ),
                const SizedBox(width: 4),
              ],
              Icon(widget.icon, size: 14, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Expand toggle button ──────────────────────────
class _ExpandBtn extends StatefulWidget {
  final bool expanded;
  final Color color;
  final VoidCallback onTap;
  const _ExpandBtn({required this.expanded, required this.color, required this.onTap});
  @override
  State<_ExpandBtn> createState() => _ExpandBtnState();
}

class _ExpandBtnState extends State<_ExpandBtn> {
  bool _hov = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: _hov ? kBtnSec : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
          ),
          alignment: Alignment.center,
          child: Icon(
            widget.expanded ? Icons.keyboard_arrow_down_rounded : Icons.keyboard_arrow_right_rounded,
            size: 16,
            color: widget.color,
          ),
        ),
      ),
    );
  }
}
