import 'dart:io';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import '../theme.dart';

// ── Shared fade route ─────────────────────────────
PageRouteBuilder fadeRoute(Widget page) => PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 160),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
    );

// ── Shared navbar ─────────────────────────────────
class SweepNavBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final String? doneLabel;
  final VoidCallback? onDone;
  final bool showDone;
  final bool showMinimize;
  final bool showMaximize;
  final bool showTitle;
  final bool showBorder;
  final Color backgroundColor;

  const SweepNavBar({
    super.key,
    this.title = 'Sweepe',
    this.onBack,
    this.doneLabel,
    this.onDone,
    this.showDone = false,
    this.showMinimize = true,
    this.showMaximize = true,
    this.showTitle = true,
    this.showBorder = true,
    this.backgroundColor = kBgNav,
  });

  Future<void> _toggleMaximize() async {
    if (await windowManager.isMaximized()) {
      await windowManager.unmaximize();
    } else {
      await windowManager.maximize();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onPanStart: (_) => windowManager.startDragging(),
      onDoubleTap: _toggleMaximize,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: backgroundColor,
          border: showBorder
              ? const Border(bottom: BorderSide(color: kBorder, width: 1))
              : null,
        ),
        child: Stack(
          children: [
            if (onBack != null)
              Positioned(
                left: 10,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _NavGhostBtn(
                    label: '← Back',
                    color: kTextDim,
                    hoverBg: kBtnSec,
                    onTap: onBack!,
                  ),
                ),
              ),
            if (showTitle)
              Center(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: kFontSans,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: kText,
                    letterSpacing: -0.1,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            Positioned(
              right: 8,
              top: 0,
              bottom: 0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showDone && onDone != null) ...[
                    _NavPillBtn(
                      label: doneLabel ?? 'Selesai →',
                      onTap: onDone!,
                    ),
                    const SizedBox(width: 10),
                    Container(width: 1, height: 16, color: kBorder),
                    const SizedBox(width: 6),
                  ],
                  if (showMinimize)
                    _WinBtn(
                      icon: Icons.remove,
                      onTap: () => windowManager.minimize(),
                    ),
                  if (showMaximize)
                    _WinBtn(
                      icon: Icons.crop_square,
                      onTap: _toggleMaximize,
                    ),
                  _WinBtn(
                    icon: Icons.close,
                    isClose: true,
                    onTap: () => windowManager.close(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavGhostBtn extends StatefulWidget {
  final String label;
  final Color color;
  final Color hoverBg;
  final VoidCallback onTap;

  const _NavGhostBtn({
    required this.label,
    required this.color,
    required this.hoverBg,
    required this.onTap,
  });

  @override
  State<_NavGhostBtn> createState() => _NavGhostBtnState();
}

class _NavGhostBtnState extends State<_NavGhostBtn> {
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _hov ? widget.hoverBg : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontFamily: kFontSans,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _hov ? kText : widget.color,
            ),
          ),
        ),
      ),
    );
  }
}

class _NavPillBtn extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _NavPillBtn({required this.label, required this.onTap});

  @override
  State<_NavPillBtn> createState() => _NavPillBtnState();
}

class _NavPillBtnState extends State<_NavPillBtn> {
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: _hov ? kInkHov : kInk,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            widget.label,
            style: const TextStyle(
              fontFamily: kFontSans,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _WinBtn extends StatefulWidget {
  final IconData icon;
  final bool isClose;
  final VoidCallback onTap;

  const _WinBtn({
    required this.icon,
    required this.onTap,
    this.isClose = false,
  });

  @override
  State<_WinBtn> createState() => _WinBtnState();
}

class _WinBtnState extends State<_WinBtn> {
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
          width: 36,
          height: 32,
          decoration: BoxDecoration(
            color: _hov ? (widget.isClose ? kRoseDim : kBtnSec) : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: Icon(
            widget.icon,
            size: 14,
            color: widget.isClose
                ? (_hov ? kRose : kTextMuted)
                : (_hov ? kText : kTextMuted),
          ),
        ),
      ),
    );
  }
}

// ── Shared dialog shell ───────────────────────────
class SweepDialogShell extends StatelessWidget {
  final double width;
  final Widget child;

  const SweepDialogShell({
    super.key,
    required this.width,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: kBgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(22),
                blurRadius: 32,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

// ── Stat pill ─────────────────────────────────────
class StatPill extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final double width;
  const StatPill({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.width = 118,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: width),
      height: 74,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: kBgCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: kFontSans,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: kTextMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$value',
            style: const TextStyle(
              fontFamily: kFontCode,
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: kText,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Freed card (reward display) ───────────────────
class FreedCard extends StatelessWidget {
  final String size;
  const FreedCard({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    final parts = size.split(' ');
    final number = parts.isNotEmpty ? parts[0] : size;
    final unit = parts.length > 1 ? parts[1] : '';

    return Container(
      constraints: const BoxConstraints(minWidth: 184),
      height: 74,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: kBgCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: kTeal,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'dikosongkan',
                style: TextStyle(
                  fontFamily: kFontSans,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: kTextMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                number,
                style: const TextStyle(
                  fontFamily: kFontCode,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: kTeal,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: const TextStyle(
                    fontFamily: kFontCode,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: kTeal,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ── Hairline rule ─────────────────────────────────
class AmberRule extends StatelessWidget {
  final double width;
  const AmberRule({super.key, this.width = 320});
  @override
  Widget build(BuildContext context) => Container(width: width, height: 1, color: kBorder);
}

// ── Sweep button with hover ───────────────────────
class SweepButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color bg, hover, textColor;
  final double height, width;
  final bool outlined;
  final Color? borderColor;
  const SweepButton({
    super.key,
    required this.label,
    this.onPressed,
    this.bg = kBtnSec,
    this.hover = kBtnSecHov,
    this.textColor = kText,
    this.height = 38,
    this.width = 160,
    this.outlined = false,
    this.borderColor,
  });

  @override
  State<SweepButton> createState() => _SweepButtonState();
}

class _SweepButtonState extends State<SweepButton> {
  bool _hov = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null;
    final isSecondary = widget.bg == kBtnSec && !widget.outlined;

    Color backgroundColor;
    if (widget.outlined) {
      backgroundColor = (!disabled && _hov)
          ? (widget.borderColor ?? kBorderLt).withAlpha(24)
          : Colors.transparent;
    } else {
      backgroundColor = (!disabled && _hov) ? widget.hover : widget.bg;
    }

    Border? border;
    if (widget.outlined) {
      border = Border.all(color: widget.borderColor ?? kBorder);
    } else if (isSecondary) {
      border = Border.all(color: (!disabled && _hov) ? kBorderLt : kBorder);
    }

    return Opacity(
      opacity: disabled ? 0.45 : 1.0,
      child: MouseRegion(
        cursor: disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hov = true),
        onExit: (_) => setState(() => _hov = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: widget.width,
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(7),
              border: border,
            ),
            alignment: Alignment.center,
            child: Text(
              widget.label,
              style: TextStyle(
                fontFamily: kFontSans,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: widget.textColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Delete list card (grouped by month) ──────────
class DeleteListCard extends StatefulWidget {
  final List<String> files;
  final double height;
  const DeleteListCard({super.key, required this.files, this.height = 220});

  @override
  State<DeleteListCard> createState() => _DeleteListCardState();
}

class _DeleteListCardState extends State<DeleteListCard> {
  final Set<String> _collapsed = {};

  static const _months = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  List<({String key, String label, List<String> paths, int totalBytes})> _buildGroups() {
    final map = <String, List<String>>{};
    for (final path in widget.files) {
      String gKey;
      try {
        final dt = File(path).lastModifiedSync();
        gKey = '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
      } catch (_) {
        gKey = '0000-00';
      }
      map.putIfAbsent(gKey, () => []).add(path);
    }
    final sorted = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return sorted.map((k) {
      String label;
      if (k == '0000-00') {
        label = 'Tanggal tidak diketahui';
      } else {
        final parts = k.split('-');
        final mo = int.tryParse(parts[1]) ?? 0;
        label = '${_months[mo]}  ${parts[0]}';
      }
      final paths = map[k]!;
      int tb = 0;
      for (final p in paths) {
        try {
          tb += File(p).lengthSync();
        } catch (_) {}
      }
      return (key: k, label: label, paths: paths, totalBytes: tb);
    }).toList();
  }

  static String _fmtSize(int bytes) {
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(0)} KB';
    final mb = kb / 1024;
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    return '${(mb / 1024).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    final groups = _buildGroups();

    return Container(
      height: widget.height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: kBgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
            decoration: const BoxDecoration(
              color: kBg,
              border: Border(bottom: BorderSide(color: kBorder)),
            ),
            child: Row(
              children: [
                const Text(
                  'Files yang akan dihapus',
                  style: TextStyle(
                    fontFamily: kFontSans,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: kText,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: kRoseDim,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${widget.files.length}',
                    style: const TextStyle(
                      fontFamily: kFontCode,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: kRose,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: widget.files.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada foto yang ditandai untuk dihapus.',
                      style: TextStyle(
                        fontFamily: kFontSans,
                        fontSize: 12,
                        color: kTextMuted,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: _itemCount(groups),
                    itemBuilder: (_, i) => _buildItem(i, groups),
                  ),
          ),
        ],
      ),
    );
  }

  int _itemCount(List<({String key, String label, List<String> paths, int totalBytes})> groups) {
    int count = 0;
    for (final g in groups) {
      count++;
      if (!_collapsed.contains(g.key)) count += g.paths.length;
    }
    return count;
  }

  Widget _buildItem(int index, List<({String key, String label, List<String> paths, int totalBytes})> groups) {
    int cursor = 0;
    for (final g in groups) {
      if (index == cursor) {
        return _GroupHeader(
          label: g.label,
          count: g.paths.length,
          sizeLabel: _fmtSize(g.totalBytes),
          collapsed: _collapsed.contains(g.key),
          onTap: () => setState(() {
            if (_collapsed.contains(g.key)) {
              _collapsed.remove(g.key);
            } else {
              _collapsed.add(g.key);
            }
          }),
        );
      }
      cursor++;
      if (!_collapsed.contains(g.key)) {
        if (index < cursor + g.paths.length) {
          return _FileRow(path: g.paths[index - cursor]);
        }
        cursor += g.paths.length;
      }
    }
    return const SizedBox.shrink();
  }
}

// ── Group header row ──────────────────────────────
class _GroupHeader extends StatefulWidget {
  final String label;
  final int count;
  final String sizeLabel;
  final bool collapsed;
  final VoidCallback onTap;
  const _GroupHeader({
    required this.label,
    required this.count,
    required this.sizeLabel,
    required this.collapsed,
    required this.onTap,
  });

  @override
  State<_GroupHeader> createState() => _GroupHeaderState();
}

class _GroupHeaderState extends State<_GroupHeader> {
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
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: _hov ? const Color(0xFFECECE7) : kBgCard2,
            border: const Border(bottom: BorderSide(color: kBorder)),
          ),
          child: Row(
            children: [
              Icon(
                widget.collapsed
                    ? Icons.keyboard_arrow_right_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: kTextDim,
              ),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: const TextStyle(
                  fontFamily: kFontSans,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: kText,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${widget.count} foto',
                style: const TextStyle(
                  fontFamily: kFontSans,
                  fontSize: 11,
                  color: kTextMuted,
                ),
              ),
              const Spacer(),
              Text(
                widget.sizeLabel,
                style: const TextStyle(
                  fontFamily: kFontCode,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: kTeal,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── File row ──────────────────────────────────────
class _FileRow extends StatelessWidget {
  final String path;
  const _FileRow({required this.path});

  @override
  Widget build(BuildContext context) {
    final name = path.split(RegExp(r'[/\\]')).last;
    String size = '?';
    try {
      final bytes = File(path).lengthSync();
      final kb = bytes / 1024;
      size = kb < 1024 ? '${kb.toStringAsFixed(0)} KB' : '${(kb / 1024).toStringAsFixed(1)} MB';
    } catch (_) {}
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: kBgCard,
        border: Border(bottom: BorderSide(color: Color(0xFFF2F2EE))),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Text(
            '—',
            style: TextStyle(
              fontFamily: kFontCode,
              fontSize: 10,
              color: kRose.withAlpha(190),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontFamily: kFontCode,
                fontSize: 12,
                color: kText,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 68,
            child: Text(
              size,
              style: const TextStyle(
                fontFamily: kFontCode,
                fontSize: 11,
                color: kTextMuted,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
