import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme.dart';
import '../models/app_state.dart';
import '../widgets/shared.dart';
import 'date_browser_screen.dart';
import 'landing_screen.dart';

class GlobalSummaryScreen extends StatefulWidget {
  const GlobalSummaryScreen({super.key});
  @override
  State<GlobalSummaryScreen> createState() => _GlobalSummaryScreenState();
}

class _GlobalSummaryScreenState extends State<GlobalSummaryScreen> {
  bool _deleting = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final allDel = state.allDeleteList;
    final allTot = state.totalAll;
    final nDel = allDel.length;
    final nKeep = state.groupProgress.values.expand((gp) => gp.keep).toSet().length;
    final nRev = nDel + nKeep;
    final nSkip = allTot - nRev;
    final tb = _totalBytes(allDel);
    final ts = AppState.formatSize(tb);

    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          const SweepNavBar(),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 28),
                      const Text(
                        'Summary Keseluruhan',
                        style: TextStyle(
                          fontFamily: kFontSans,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: kText,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const AmberRule(width: double.infinity),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FreedCard(size: ts),
                          StatPill(label: 'Total', value: allTot, color: kAmber, width: 104),
                          StatPill(label: 'Direview', value: nRev, color: kAmberGlow, width: 104),
                          StatPill(label: 'Disimpan', value: nKeep, color: kTeal, width: 104),
                          StatPill(label: 'Dihapus', value: nDel, color: kRose, width: 104),
                          if (nSkip > 0)
                            StatPill(label: 'Dilewati', value: nSkip, color: kTextMuted, width: 104),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Expanded(child: DeleteListCard(files: allDel)),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.only(top: 16, bottom: 22),
                        decoration: const BoxDecoration(
                          border: Border(top: BorderSide(color: kBorder)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              spacing: 12,
                              runSpacing: 10,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                SweepButton(
                                  label: '← Kembali ke grup',
                                  height: 38,
                                  width: 164,
                                  onPressed: () => Navigator.pushReplacement(
                                    context,
                                    fadeRoute(const DateBrowserScreen()),
                                  ),
                                ),
                                SweepButton(
                                  label: _deleting ? 'Menghapus...' : 'Hapus semua sekarang',
                                  bg: kRose,
                                  hover: kRoseHov,
                                  textColor: Colors.white,
                                  height: 38,
                                  width: 210,
                                  onPressed: _deleting
                                      ? null
                                      : () async {
                                          final confirm = await showDialog<bool>(
                                            context: context,
                                            builder: (_) => _ConfirmDeleteDialog(count: nDel),
                                          );
                                          if (confirm == true && context.mounted) {
                                            _doDeleteAll(context, state);
                                          }
                                        },
                                ),
                              ],
                            ),
                            if (nSkip > 0) ...[
                              const SizedBox(height: 10),
                              Text(
                                '$nSkip foto dilewati — bisa di-review lagi dari halaman utama',
                                style: const TextStyle(
                                  fontFamily: kFontSans,
                                  fontSize: 11.5,
                                  color: kTextMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _doDeleteAll(BuildContext context, AppState state) async {
    setState(() => _deleting = true);
    final allDel = state.allDeleteList;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DeletingDialog(total: allDel.length),
    );

    final count = await state.deleteFiles(
      List.from(allDel),
      onProgress: (done, total) {
        if (context.mounted) _DeletingDialog.update(done, total);
      },
    );
    if (!mounted) return;

    Navigator.of(context, rootNavigator: true).pop();

    final nRev = state.reviewedAll;
    final allTot = state.totalAll;
    final allReviewed = (allTot - nRev) <= 0;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _SuccessDialog(
        count: count,
        allReviewed: allReviewed,
        onHomeClean: () {
          state.clearGroupSession();
          state.clearResumeSession();
          Navigator.pushAndRemoveUntil(context, fadeRoute(const LandingScreen()), (_) => false);
        },
        onHomeSave: () {
          state.persistGroupSession();
          Navigator.pushAndRemoveUntil(context, fadeRoute(const LandingScreen()), (_) => false);
        },
      ),
    );
  }

  int _totalBytes(List<String> paths) {
    int t = 0;
    for (final p in paths) {
      try {
        t += File(p).lengthSync();
      } catch (_) {}
    }
    return t;
  }
}

// ── Confirm delete dialog ─────────────────────────
class _ConfirmDeleteDialog extends StatelessWidget {
  final int count;
  const _ConfirmDeleteDialog({required this.count});

  @override
  Widget build(BuildContext context) {
    return SweepDialogShell(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Konfirmasi Hapus',
            style: TextStyle(
              fontFamily: kFontSans,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: kText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$count foto akan dipindahkan ke Recycle Bin.',
            style: const TextStyle(
              fontFamily: kFontSans,
              fontSize: 13,
              color: kTextDim,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tindakan ini tidak dapat di-undo dari aplikasi.',
            style: TextStyle(
              fontFamily: kFontSans,
              fontSize: 12,
              color: kTextMuted,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SweepButton(
                label: 'Batal',
                height: 36,
                width: 96,
                onPressed: () => Navigator.pop(context, false),
              ),
              const SizedBox(width: 10),
              SweepButton(
                label: 'Ya, hapus sekarang',
                bg: kRose,
                hover: kRoseHov,
                textColor: Colors.white,
                height: 36,
                width: 170,
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Deleting progress dialog ──────────────────────
class _DeletingDialog extends StatefulWidget {
  final int total;
  const _DeletingDialog({required this.total});

  static final _notifier = ValueNotifier<(int, int)>((0, 0));
  static void update(int done, int total) => _notifier.value = (done, total);

  @override
  State<_DeletingDialog> createState() => _DeletingDialogState();
}

class _DeletingDialogState extends State<_DeletingDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Stopwatch _stopwatch;
  late final Timer _ticker;
  int _elapsed = 0;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _stopwatch = Stopwatch()..start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed = _stopwatch.elapsed.inSeconds);
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _ticker.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  String get _elapsedLabel {
    final h = _elapsed ~/ 3600;
    final m = (_elapsed % 3600) ~/ 60;
    final s = _elapsed % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return SweepDialogShell(
      width: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FadeTransition(
                opacity: Tween(begin: 0.55, end: 1.0).animate(_pulse),
                child: const Text(
                  'Menghapus...',
                  style: TextStyle(
                    fontFamily: kFontSans,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: kText,
                  ),
                ),
              ),
              Text(
                _elapsedLabel,
                style: const TextStyle(
                  fontFamily: kFontCode,
                  fontSize: 12,
                  color: kTextMuted,
                  letterSpacing: 0.8,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ValueListenableBuilder<(int, int)>(
            valueListenable: _DeletingDialog._notifier,
            builder: (_, val, __) {
              final done = val.$1;
              final total = val.$2 == 0 ? widget.total : val.$2;
              final target = total > 0 ? done / total : 0.0;
              return Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: target),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    builder: (_, v, __) => ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: Stack(
                        children: [
                          Container(height: 6, color: kBgDeep),
                          FractionallySizedBox(
                            widthFactor: v,
                            child: Container(height: 6, color: kRose),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$done foto dihapus',
                        style: const TextStyle(
                          fontFamily: kFontCode,
                          fontSize: 11.5,
                          color: kTextDim,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        '$total total',
                        style: const TextStyle(
                          fontFamily: kFontCode,
                          fontSize: 11.5,
                          color: kTextMuted,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SuccessDialog extends StatelessWidget {
  final int count;
  final bool allReviewed;
  final VoidCallback onHomeClean, onHomeSave;
  const _SuccessDialog({
    required this.count,
    required this.allReviewed,
    required this.onHomeClean,
    required this.onHomeSave,
  });

  @override
  Widget build(BuildContext context) {
    return SweepDialogShell(
      width: allReviewed ? 390 : 470,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Berhasil dihapus',
            style: TextStyle(
              fontFamily: kFontSans,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: kTeal,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$count foto dipindahkan ke Recycle Bin.',
            style: const TextStyle(
              fontFamily: kFontSans,
              fontSize: 13,
              color: kTextDim,
            ),
          ),
          const SizedBox(height: 22),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.end,
              children: [
                SweepButton(
                  label: 'Ke Halaman Utama',
                  height: 36,
                  width: 158,
                  onPressed: onHomeClean,
                ),
                if (!allReviewed)
                  SweepButton(
                    label: 'Simpan sesi & ke Utama →',
                    bg: kInk,
                    hover: kInkHov,
                    textColor: Colors.white,
                    height: 36,
                    width: 210,
                    onPressed: onHomeSave,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
