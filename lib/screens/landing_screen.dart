import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../theme.dart';
import '../models/app_state.dart';
import '../widgets/shared.dart';
import 'sort_screen.dart';
import 'viewer_screen.dart';
import 'date_browser_screen.dart';

// ── MTP-aware folder picker via platform channel ──
const _mtpChannel = MethodChannel('sweepe/mtp_picker');

Future<String?> _pickFolderMtp() async {
  try {
    final result = await _mtpChannel.invokeMethod<String>('pickFolder');
    return result;
  } on PlatformException {
    return null;
  }
}

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          const SweepNavBar(
            showTitle: false,
            showBorder: false,
            backgroundColor: kBg,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1040),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
                          child: LayoutBuilder(
                            builder: (context, box) {
                              final isWide = box.maxWidth >= 820;
                              final leftColumn = _HeroColumn(
                                state: state,
                                onPickFolder: () => _pickFolder(context, state),
                              );
                              const rightColumn = _IndexTable();

                              if (isWide) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(flex: 5, child: leftColumn),
                                    Container(
                                      width: 1,
                                      height: 360,
                                      color: kBorder,
                                      margin: const EdgeInsets.symmetric(horizontal: 48),
                                    ),
                                    Expanded(flex: 6, child: rightColumn),
                                  ],
                                );
                              }
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  leftColumn,
                                  const SizedBox(height: 32),
                                  const AmberRule(width: double.infinity),
                                  const SizedBox(height: 28),
                                  rightColumn,
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFolder(BuildContext context, AppState state) async {
    if (state.resumeSession != null) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (_) => _ConfirmDialog(
          title: 'Ganti folder?',
          body: 'Sesi sebelumnya yang belum selesai akan hilang.\nKamu tidak bisa melanjutkannya lagi.',
          confirmLabel: 'Ya, ganti folder',
          onConfirm: () => Navigator.pop(context, true),
        ),
      );
      if (confirm != true) return;
      state.clearResumeSession();
      state.clearGroupSession();
    }

    final result = await _pickFolderMtp();
    if (result != null && context.mounted) {
      Navigator.push(context, fadeRoute(SortScreen(folder: result)));
    }
  }
}

class _HeroColumn extends StatelessWidget {
  final AppState state;
  final VoidCallback onPickFolder;

  const _HeroColumn({required this.state, required this.onPickFolder});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sweepe',
          style: TextStyle(
            fontFamily: kFontSans,
            fontSize: 44,
            fontWeight: FontWeight.w700,
            color: kText,
            letterSpacing: -1.8,
            height: 1.08,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'bersihkan galerimu, effortless.',
          style: TextStyle(
            fontFamily: kFontSans,
            fontSize: 15,
            color: kTextDim,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 36),
        const Text(
          'MULAI SEKARANG',
          style: TextStyle(
            fontFamily: kFontSans,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: kTextMuted,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 12),
        _PickFolderButton(onPressed: onPickFolder),
        if (state.resumeSession != null) ...[
          const SizedBox(height: 28),
          _ResumeCard(state: state),
        ],
      ],
    );
  }
}

class _IndexTable extends StatelessWidget {
  const _IndexTable();

  static const _steps = [
    ('01', 'Pilih Folder', 'Pilih folder galeri\nyang mau dibersihkan', Icons.folder_open_rounded),
    ('02', 'Sort Foto', 'Urutkan by nama,\nukuran, atau tanggal', Icons.sort_rounded),
    ('03', 'Review', '← Hapus  →  Simpan\n↓  Undo    ↑  Skip', Icons.swipe_rounded),
    ('04', 'Konfirmasi', 'Cek daftar hapus\nsebelum eksekusi', Icons.checklist_rounded),
    ('05', 'Recycle Bin', 'Aman di Bin, hapus\nmanual kapanpun', Icons.delete_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CARA PAKAI',
          style: TextStyle(
            fontFamily: kFontSans,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: kTextMuted,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: kBgCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: kBorder),
          ),
          child: Column(
            children: [
              for (var i = 0; i < _steps.length; i++)
                _StepRow(
                  num: _steps[i].$1,
                  title: _steps[i].$2,
                  desc: _steps[i].$3,
                  icon: _steps[i].$4,
                  showArrow: i < _steps.length - 1,
                  showDivider: i < _steps.length - 1,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  final String num, title, desc;
  final IconData icon;
  final bool showArrow, showDivider;
  const _StepRow({
    required this.num,
    required this.title,
    required this.desc,
    required this.icon,
    required this.showArrow,
    required this.showDivider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: kBorder))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 26,
            child: Text(
              num,
              style: const TextStyle(
                fontFamily: kFontCode,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: kTextMuted,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: kBgCard2,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: kBorder),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 16, color: kTextDim),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 108,
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: kFontSans,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: kText,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    desc,
                    style: const TextStyle(
                      fontFamily: kFontSans,
                      fontSize: 12,
                      color: kTextMuted,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showArrow) ...[
            const SizedBox(width: 8),
            const Text(
              '›',
              style: TextStyle(
                fontFamily: kFontSans,
                fontSize: 16,
                color: kBorderLt,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ResumeCard extends StatelessWidget {
  final AppState state;
  const _ResumeCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.resumeSession!;
    final isGroup = s['_is_group'] == true;
    final folder = (s['folder'] as String? ?? '').split(RegExp(r'[/\\]')).last;
    String hint;
    if (isGroup) {
      hint = '${state.reviewedAll} / ${state.totalAll} foto direview  ·  per tanggal';
    } else {
      final ri = (s['resume_index'] as int? ?? 0);
      final remaining = (s['remaining'] as List?)?.length ?? 0;
      hint = '${remaining - ri} belum direview  ·  $ri / $remaining selesai';
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kBgCard,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: kAmberGlow,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Resume  "$folder"',
                  style: const TextStyle(
                    fontFamily: kFontSans,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: kText,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            hint,
            style: const TextStyle(
              fontFamily: kFontSans,
              fontSize: 12,
              color: kTextMuted,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  state.clearResumeSession();
                  state.clearGroupSession();
                },
                style: TextButton.styleFrom(
                  foregroundColor: kTextMuted,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  minimumSize: Size.zero,
                ),
                child: const Text(
                  'Buang',
                  style: TextStyle(
                    fontFamily: kFontSans,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SweepButton(
                label: 'Lanjut →',
                bg: kInk,
                hover: kInkHov,
                textColor: Colors.white,
                height: 34,
                width: 96,
                onPressed: () => _resume(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _resume(BuildContext context) {
    final isGroup = state.resumeSession?['_is_group'] == true;
    if (isGroup) {
      Navigator.push(context, fadeRoute(const DateBrowserScreen()));
    } else {
      state.resumeFlat();
      Navigator.push(context, fadeRoute(const ViewerScreen()));
    }
  }
}

class _ConfirmDialog extends StatelessWidget {
  final String title, body, confirmLabel;
  final VoidCallback onConfirm;
  const _ConfirmDialog({
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return SweepDialogShell(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: kFontSans,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: kText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              fontFamily: kFontSans,
              fontSize: 13,
              color: kTextDim,
              height: 1.5,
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
                label: confirmLabel,
                bg: kInk,
                hover: kInkHov,
                textColor: Colors.white,
                height: 36,
                width: 154,
                onPressed: onConfirm,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PickFolderButton extends StatefulWidget {
  final VoidCallback onPressed;
  const _PickFolderButton({required this.onPressed});
  @override
  State<_PickFolderButton> createState() => _PickFolderButtonState();
}

class _PickFolderButtonState extends State<_PickFolderButton> {
  bool _hov = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 268,
          height: 48,
          decoration: BoxDecoration(
            color: _hov ? kInkHov : kInk,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.folder_open_rounded, size: 18, color: Colors.white),
              const SizedBox(width: 10),
              const Text(
                'Pilih Folder Sekarang',
                style: TextStyle(
                  fontFamily: kFontSans,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              AnimatedSlide(
                duration: const Duration(milliseconds: 140),
                offset: _hov ? const Offset(0.18, 0) : Offset.zero,
                child: const Text(
                  '→',
                  style: TextStyle(
                    fontFamily: kFontSans,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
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
