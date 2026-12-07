import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import '../theme.dart';
import '../models/app_state.dart';
import '../widgets/shared.dart';
import 'summary_screen.dart';
import 'group_summary_screen.dart';
import 'date_browser_screen.dart';
import 'landing_screen.dart';

class ViewerScreen extends StatefulWidget {
  final bool isGroupMode;
  const ViewerScreen({super.key, this.isGroupMode = false});
  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  bool _leftFlash = false, _rightFlash = false, _undoFlash = false, _skipFlash = false;
  final FocusNode _focus = FocusNode();
  final ScrollController _carouselCtrl = ScrollController();
  static const double _itemW = 66.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      windowManager.maximize();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    _carouselCtrl.dispose();
    super.dispose();
  }

  void _scrollToIndex(int idx) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_carouselCtrl.hasClients) return;
      final viewport = _carouselCtrl.position.viewportDimension;
      final target = (idx * _itemW) - (viewport / 2) + (_itemW / 2);
      _carouselCtrl.animateTo(
        target.clamp(0.0, _carouselCtrl.position.maxScrollExtent),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final images = state.images;
    final idx = state.index;
    final isGroup = widget.isGroupMode || state.groupMode;

    if (idx >= images.length && images.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        if (isGroup) {
          state.saveGroupViewerProgress();
          Navigator.pushReplacement(context, fadeRoute(const GroupSummaryScreen()));
        } else {
          Navigator.pushReplacement(context, fadeRoute(const SummaryScreen()));
        }
      });
      return const Scaffold(backgroundColor: kBg);
    }

    if (images.isEmpty) return const Scaffold(backgroundColor: kBg);

    final path = images[idx];
    final total = images.length;
    _scrollToIndex(idx);

    // Header label
    String headerLabel;
    if (isGroup) {
      final gk = state.currentGroupKey;
      if (gk != null) {
        if (gk.week != 0) {
          headerLabel = 'Week ${gk.week}  ·  ${AppState.monthName(gk.month)} ${gk.year}';
        } else if (gk.month != 0) {
          headerLabel = '${AppState.monthName(gk.month)} ${gk.year}';
        } else {
          headerLabel = '${gk.year}';
        }
      } else {
        headerLabel = 'Grup';
      }
    } else {
      headerLabel = state.currentFolder?.split(RegExp(r'[/\\]')).last ?? '';
    }

    return KeyboardListener(
      focusNode: _focus..requestFocus(),
      autofocus: true,
      onKeyEvent: _handleKey,
      child: Scaffold(
        backgroundColor: kBgDeep,
        body: Column(
          children: [
            SweepNavBar(
              title: headerLabel.isEmpty ? 'Sweepe' : headerLabel,
              onBack: () => _handleBack(context, state, isGroup),
              showDone: true,
              doneLabel: 'Selesai →',
              onDone: () => _handleDone(context, state, isGroup),
            ),
            _ProgressBar(value: total > 0 ? idx / total : 0),
            // ── Gallery mat stage ────────────────────────────
            Expanded(
              child: Container(
                color: kBgDeep,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SidePanel(
                      label: 'HAPUS',
                      arrow: '←',
                      color: kRose,
                      dimColor: kRoseDim,
                      hint: '[ ← ]',
                      flashing: _leftFlash,
                      onTap: () => _doDelete(state),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                        child: _buildImage(path, state),
                      ),
                    ),
                    _SidePanel(
                      label: 'SIMPAN',
                      arrow: '→',
                      color: kTeal,
                      dimColor: kTealDim,
                      hint: '[ → ]',
                      flashing: _rightFlash,
                      onTap: () => _doKeep(state),
                    ),
                  ],
                ),
              ),
            ),
            // ── Unified white bottom studio dock ─────────────
            Container(
              decoration: const BoxDecoration(
                color: kBgNav,
                border: Border(top: BorderSide(color: kBorder)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                path.split(RegExp(r'[/\\]')).last,
                                style: const TextStyle(
                                  fontFamily: kFontCode,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: kText,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              _ImageInfo(path: path),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: kBtnSec,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: kBorder),
                          ),
                          child: Text(
                            '${idx + 1}  /  $total',
                            style: const TextStyle(
                              fontFamily: kFontCode,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: kText,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              _ActionBtn(
                                label: 'UNDO  ↓',
                                flashing: _undoFlash,
                                flashColor: kAmberDim,
                                onTap: () => _doUndo(state),
                              ),
                              const SizedBox(width: 8),
                              _ActionBtn(
                                label: 'SKIP  ↑',
                                flashing: _skipFlash,
                                flashColor: kAmberDim,
                                onTap: () => _doSkip(state),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildCarousel(images, idx, state),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarousel(List<String> images, int idx, AppState state) {
    return Container(
      height: 76,
      decoration: const BoxDecoration(
        color: kBg,
        border: Border(top: BorderSide(color: Color(0xFFEFEFED))),
      ),
      child: Scrollbar(
        controller: _carouselCtrl,
        thumbVisibility: true,
        child: Listener(
          onPointerSignal: (e) {
            if (e is PointerScrollEvent) {
              final newIdx = e.scrollDelta.dy > 0
                  ? (idx + 1).clamp(0, images.length - 1)
                  : (idx - 1).clamp(0, images.length - 1);
              state.index = newIdx;
              // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
              state.notifyListeners();
            }
          },
          child: ListView.builder(
            controller: _carouselCtrl,
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            itemExtent: _itemW,
            padding: const EdgeInsets.only(top: 6, bottom: 10, left: 10, right: 10),
            itemBuilder: (_, i) {
              final isCurrent = i == idx;
              final isDel = state.toDelete.contains(images[i]);
              final isKeep = state.toKeep.contains(images[i]);
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () {
                    state.index = i;
                    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
                    state.notifyListeners();
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 10,
                        width: 58,
                        child: isCurrent
                            ? const Center(
                                child: Text(
                                  '▼',
                                  style: TextStyle(fontSize: 8, color: kInk, height: 1),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      Container(
                        width: 58,
                        height: 44,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: isCurrent
                                ? kInk
                                : isDel
                                    ? kRose
                                    : isKeep
                                        ? kTeal
                                        : kBorder,
                            width: isCurrent ? 2 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3.5),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                File(images[i]),
                                fit: BoxFit.cover,
                                cacheWidth: 136,
                                errorBuilder: (_, __, ___) => Container(color: kBgCard2),
                              ),
                              if (isDel) Container(color: kRose.withAlpha(55)),
                              if (isKeep) Container(color: kTeal.withAlpha(45)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildImage(String path, AppState state) {
    final isDel = state.toDelete.contains(path);
    final isKeep = state.toKeep.contains(path);
    return Center(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: (isDel || isKeep)
              ? Border.all(color: isDel ? kRose : kTeal, width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(18),
              blurRadius: 24,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.file(
                File(path),
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(Icons.broken_image_outlined, color: kTextMuted, size: 48),
                ),
              ),
              if (isDel) Positioned.fill(child: Container(color: kRose.withAlpha(32))),
              if (isKeep) Positioned.fill(child: Container(color: kTeal.withAlpha(24))),
            ],
          ),
        ),
      ),
    );
  }

  void _doDelete(AppState s) {
    setState(() => _leftFlash = true);
    Future.delayed(const Duration(milliseconds: 180), () {
      if (mounted) setState(() => _leftFlash = false);
    });
    s.swipeDelete();
  }

  void _doKeep(AppState s) {
    setState(() => _rightFlash = true);
    Future.delayed(const Duration(milliseconds: 180), () {
      if (mounted) setState(() => _rightFlash = false);
    });
    s.swipeKeep();
  }

  void _doUndo(AppState s) {
    setState(() => _undoFlash = true);
    Future.delayed(const Duration(milliseconds: 180), () {
      if (mounted) setState(() => _undoFlash = false);
    });
    s.undo();
  }

  void _doSkip(AppState s) {
    setState(() => _skipFlash = true);
    Future.delayed(const Duration(milliseconds: 180), () {
      if (mounted) setState(() => _skipFlash = false);
    });
    s.skip();
  }

  void _handleKey(KeyEvent e) {
    if (e is! KeyDownEvent) return;
    final s = context.read<AppState>();
    if (e.logicalKey == LogicalKeyboardKey.arrowLeft) _doDelete(s);
    if (e.logicalKey == LogicalKeyboardKey.arrowRight) _doKeep(s);
    if (e.logicalKey == LogicalKeyboardKey.arrowDown) _doUndo(s);
    if (e.logicalKey == LogicalKeyboardKey.arrowUp) _doSkip(s);
  }

  void _handleBack(BuildContext ctx, AppState s, bool isGroup) {
    if (isGroup) {
      s.saveGroupViewerProgress();
      s.persistGroupSession();
      _toWindowed(() {
        if (ctx.mounted) Navigator.pushReplacement(ctx, fadeRoute(const DateBrowserScreen()));
      });
    } else {
      showDialog(
        context: ctx,
        builder: (_) => _BackDialog(
          state: s,
          onExit: () async {
            await _toWindowedAsync();
          },
          onNavigateHome: () {
            if (ctx.mounted) Navigator.pushAndRemoveUntil(ctx, fadeRoute(const LandingScreen()), (_) => false);
          },
        ),
      );
    }
  }

  void _handleDone(BuildContext ctx, AppState s, bool isGroup) {
    if (isGroup) {
      showDialog(
        context: ctx,
        builder: (_) => _GroupDoneDialog(
          onContinue: () => Navigator.pop(ctx),
          onDone: () {
            Navigator.pop(ctx);
            s.saveGroupViewerProgress();
            _toWindowed(() {
              if (ctx.mounted) Navigator.pushReplacement(ctx, fadeRoute(const GroupSummaryScreen()));
            });
          },
        ),
      );
    } else {
      showDialog(
        context: ctx,
        builder: (_) => _DoneDialog(
          onContinue: () => Navigator.pop(ctx),
          onDone: () {
            Navigator.pop(ctx);
            _toWindowed(() {
              if (ctx.mounted) Navigator.pushReplacement(ctx, fadeRoute(const SummaryScreen()));
            });
          },
        ),
      );
    }
  }

  void _toWindowed(VoidCallback after) async {
    await _toWindowedAsync();
    after();
  }

  Future<void> _toWindowedAsync() async {}
}

// ── Progress bar ───────────────────────────────────
class _ProgressBar extends StatelessWidget {
  final double value;
  const _ProgressBar({required this.value});
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, c) => SizedBox(
        height: 2,
        child: Stack(
          children: [
            Container(color: kBgDeep),
            Container(width: c.maxWidth * value.clamp(0.0, 1.0), color: kInk),
          ],
        ),
      ),
    );
  }
}

// ── Side panel ─────────────────────────────────────
class _SidePanel extends StatefulWidget {
  final String label, arrow, hint;
  final Color color, dimColor;
  final bool flashing;
  final VoidCallback onTap;
  const _SidePanel({
    required this.label,
    required this.arrow,
    required this.color,
    required this.dimColor,
    required this.hint,
    required this.flashing,
    required this.onTap,
  });
  @override
  State<_SidePanel> createState() => _SidePanelState();
}

class _SidePanelState extends State<_SidePanel> {
  bool _hov = false;
  @override
  Widget build(BuildContext context) {
    final active = widget.flashing || _hov;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 112,
          color: active ? widget.dimColor.withAlpha(150) : Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: active ? widget.color : kBgCard,
                  shape: BoxShape.circle,
                  border: Border.all(color: active ? widget.color : kBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  widget.arrow,
                  style: TextStyle(
                    fontFamily: kFontSans,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: active ? Colors.white : widget.color,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.label,
                style: TextStyle(
                  fontFamily: kFontSans,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                  color: active ? widget.color : kTextDim,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: kBgCard,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: kBorder),
                ),
                child: Text(
                  widget.hint,
                  style: const TextStyle(
                    fontFamily: kFontCode,
                    fontSize: 10,
                    color: kTextMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Action button ──────────────────────────────────
class _ActionBtn extends StatefulWidget {
  final String label;
  final bool flashing;
  final Color flashColor;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.label,
    required this.flashing,
    required this.flashColor,
    required this.onTap,
  });
  @override
  State<_ActionBtn> createState() => _ActionBtnState();
}

class _ActionBtnState extends State<_ActionBtn> {
  bool _hov = false;
  @override
  Widget build(BuildContext context) {
    final active = widget.flashing || _hov;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 108,
          height: 34,
          decoration: BoxDecoration(
            color: active ? kInk : kBg,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: active ? kInk : kBorder),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: TextStyle(
              fontFamily: kFontSans,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              color: active ? Colors.white : kTextDim,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Image info ─────────────────────────────────────
class _ImageInfo extends StatelessWidget {
  final String path;
  const _ImageInfo({required this.path});
  static const _mo = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  @override
  Widget build(BuildContext context) {
    String info = '';
    try {
      final st = File(path).statSync();
      final kb = st.size / 1024;
      final sz = kb < 1024 ? '${kb.toStringAsFixed(1)} KB' : '${(kb / 1024).toStringAsFixed(1)} MB';
      final d = st.modified;
      info = '$sz   ·   ${d.day.toString().padLeft(2, '0')} ${_mo[d.month]} ${d.year}';
    } catch (_) {}
    return Text(
      info,
      style: const TextStyle(
        fontFamily: kFontCode,
        fontSize: 11,
        color: kTextMuted,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
    );
  }
}

// ── Dialogs ────────────────────────────────────────
class _BackDialog extends StatelessWidget {
  final AppState state;
  final Future<void> Function() onExit;
  final VoidCallback onNavigateHome;
  const _BackDialog({
    required this.state,
    required this.onExit,
    required this.onNavigateHome,
  });

  @override
  Widget build(BuildContext context) {
    return SweepDialogShell(
      width: 500,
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
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: kBg,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: kBorder),
            ),
            child: Text(
              '${state.toDelete.length}  dihapus  ·  ${state.toKeep.length}  disimpan  ·  ${state.index}  direview',
              style: const TextStyle(
                fontFamily: kFontCode,
                fontSize: 11.5,
                color: kAmber,
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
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
                  label: 'Keluar tanpa simpan',
                  outlined: true,
                  borderColor: kRose,
                  textColor: kRose,
                  height: 36,
                  width: 158,
                  onPressed: () async {
                    state.clearResumeSession();
                    Navigator.pop(context);
                    await onExit();
                    onNavigateHome();
                  },
                ),
                SweepButton(
                  label: 'Lanjut beberes',
                  height: 36,
                  width: 126,
                  onPressed: () => Navigator.pop(context),
                ),
                SweepButton(
                  label: 'Simpan & keluar',
                  bg: kInk,
                  hover: kInkHov,
                  textColor: Colors.white,
                  height: 36,
                  width: 142,
                  onPressed: () async {
                    state.persistFlatSession(resumeIndex: state.index);
                    Navigator.pop(context);
                    await onExit();
                    onNavigateHome();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DoneDialog extends StatelessWidget {
  final VoidCallback onContinue, onDone;
  const _DoneDialog({required this.onContinue, required this.onDone});
  @override
  Widget build(BuildContext context) {
    return SweepDialogShell(
      width: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Berhenti di sini?',
            style: TextStyle(
              fontFamily: kFontSans,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: kText,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Foto yang belum dipilih akan dilewati.',
            style: TextStyle(
              fontFamily: kFontSans,
              fontSize: 13,
              color: kTextDim,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SweepButton(label: 'Belum deh', height: 36, width: 110, onPressed: onContinue),
              const SizedBox(width: 10),
              SweepButton(
                label: 'Ya, selesai →',
                bg: kInk,
                hover: kInkHov,
                textColor: Colors.white,
                height: 36,
                width: 132,
                onPressed: onDone,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GroupDoneDialog extends StatelessWidget {
  final VoidCallback onContinue, onDone;
  const _GroupDoneDialog({required this.onContinue, required this.onDone});
  @override
  Widget build(BuildContext context) {
    return SweepDialogShell(
      width: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selesai grup ini?',
            style: TextStyle(
              fontFamily: kFontSans,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: kText,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Foto yang belum dipilih akan dilewati.',
            style: TextStyle(
              fontFamily: kFontSans,
              fontSize: 13,
              color: kTextDim,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SweepButton(label: 'Belum deh', height: 36, width: 110, onPressed: onContinue),
              const SizedBox(width: 10),
              SweepButton(
                label: 'Ya, lihat summary →',
                bg: kInk,
                hover: kInkHov,
                textColor: Colors.white,
                height: 36,
                width: 170,
                onPressed: onDone,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
