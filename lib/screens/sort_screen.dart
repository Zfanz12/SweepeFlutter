import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme.dart';
import '../models/app_state.dart';
import '../widgets/shared.dart';
import 'viewer_screen.dart';
import 'date_browser_screen.dart';

class SortScreen extends StatefulWidget {
  final String folder;
  const SortScreen({super.key, required this.folder});

  @override
  State<SortScreen> createState() => _SortScreenState();
}

class _SortScreenState extends State<SortScreen> {
  bool _groupMode = false;
  bool _loading = false;
  String _loadingLabel = '';

  final _sorts = const [
    ('Nama', 'nama file', Icons.sort_by_alpha_rounded,
        [('A → Z', 'name_asc'), ('Z → A', 'name_desc')]),
    ('Ukuran', 'ukuran file', Icons.storage_rounded,
        [('Terkecil', 'size_asc'), ('Terbesar', 'size_desc')]),
    ('Tanggal', 'tanggal foto', Icons.calendar_today_rounded,
        [('Terbaru', 'date_desc'), ('Terlama', 'date_asc')]),
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: kBg,
          body: Column(
            children: [
              SweepNavBar(onBack: _loading ? null : () => Navigator.pop(context)),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 880),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  LayoutBuilder(
                                    builder: (_, hdrBox) {
                                      const headerText = Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Urutkan Foto',
                                            style: TextStyle(
                                              fontFamily: kFontSans,
                                              fontSize: 28,
                                              fontWeight: FontWeight.w700,
                                              color: kText,
                                              letterSpacing: -0.8,
                                            ),
                                          ),
                                          SizedBox(height: 6),
                                          Text(
                                            'Pilih urutan sebelum mulai bersih-bersih',
                                            style: TextStyle(
                                              fontFamily: kFontSans,
                                              fontSize: 14,
                                              color: kTextDim,
                                            ),
                                          ),
                                        ],
                                      );

                                      final toggleBar = AnimatedContainer(
                                        duration: const Duration(milliseconds: 140),
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                        decoration: BoxDecoration(
                                          color: kBgCard,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: _groupMode ? kInk : kBorder,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.calendar_view_week_rounded,
                                              size: 18,
                                              color: _groupMode ? kInk : kTextMuted,
                                            ),
                                            const SizedBox(width: 12),
                                            Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Kelompokkan per Tanggal',
                                                  style: TextStyle(
                                                    fontFamily: kFontSans,
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: _groupMode ? kInk : kText,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                const Text(
                                                  'review per tahun / bulan / minggu',
                                                  style: TextStyle(
                                                    fontFamily: kFontSans,
                                                    fontSize: 11.5,
                                                    color: kTextMuted,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(width: 16),
                                            Switch(
                                              value: _groupMode,
                                              onChanged: (v) => setState(() => _groupMode = v),
                                              activeThumbColor: Colors.white,
                                              activeTrackColor: kInk,
                                              inactiveThumbColor: kTextMuted,
                                              inactiveTrackColor: kBgDeep,
                                              trackOutlineColor: WidgetStateProperty.all(kBorder),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (hdrBox.maxWidth >= 680) {
                                        return Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Expanded(child: headerText),
                                            const SizedBox(width: 24),
                                            toggleBar,
                                          ],
                                        );
                                      }
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          headerText,
                                          const SizedBox(height: 18),
                                          toggleBar,
                                        ],
                                      );
                                    },
                                  ),

                                  const SizedBox(height: 24),
                                  const AmberRule(width: double.infinity),
                                  const SizedBox(height: 28),

                                  // ── Unified 3-column segmented panel ──────
                                  Container(
                                    clipBehavior: Clip.antiAlias,
                                    decoration: BoxDecoration(
                                      color: kBgCard,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: kBorder),
                                    ),
                                    child: LayoutBuilder(
                                      builder: (_, box) {
                                        final cols = [
                                          for (final s in _sorts)
                                            _SortColumn(
                                              title: s.$1,
                                              desc: s.$2,
                                              icon: s.$3,
                                              buttons: s.$4,
                                              onSelect: _startWith,
                                            ),
                                        ];
                                        if (box.maxWidth >= 660) {
                                          return IntrinsicHeight(
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.stretch,
                                              children: [
                                                for (var i = 0; i < cols.length; i++) ...[
                                                  Expanded(child: cols[i]),
                                                  if (i < cols.length - 1)
                                                    const VerticalDivider(width: 1, thickness: 1, color: kBorder),
                                                ],
                                              ],
                                            ),
                                          );
                                        }
                                        return Column(
                                          children: [
                                            for (var i = 0; i < cols.length; i++) ...[
                                              cols[i],
                                              if (i < cols.length - 1)
                                                const Divider(height: 1, thickness: 1, color: kBorder),
                                            ],
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ],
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
        ),
        if (_loading) _LoadingOverlay(label: _loadingLabel),
      ],
    );
  }

  Future<void> _startWith(String mode) async {
    setState(() {
      _loading = true;
      _loadingLabel = _groupMode ? 'Mengelompokkan foto...' : 'Memuat foto...';
    });

    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;

    if (!mounted) return;
    final state = context.read<AppState>();

    if (_groupMode) {
      state.startGroupMode(widget.folder, mode);
      if (mounted) Navigator.pushReplacement(context, fadeRoute(const DateBrowserScreen()));
    } else {
      state.loadImages(widget.folder, mode);
      if (mounted) Navigator.pushReplacement(context, fadeRoute(const ViewerScreen()));
    }
  }
}

// ── Loading overlay ───────────────────────────────
class _LoadingOverlay extends StatefulWidget {
  final String label;
  const _LoadingOverlay({required this.label});
  @override
  State<_LoadingOverlay> createState() => _LoadingOverlayState();
}

class _LoadingOverlayState extends State<_LoadingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: Container(
        color: kBg.withAlpha(235),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: kInk,
                  strokeWidth: 2,
                  backgroundColor: kBorder,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.label,
                style: const TextStyle(
                  fontFamily: kFontSans,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: kText,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Mohon tunggu sebentar...',
                style: TextStyle(
                  fontFamily: kFontSans,
                  fontSize: 12,
                  color: kTextMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sort column ───────────────────────────────────
class _SortColumn extends StatelessWidget {
  final String title, desc;
  final IconData icon;
  final List<(String, String)> buttons;
  final void Function(String mode) onSelect;
  const _SortColumn({
    required this.title,
    required this.desc,
    required this.icon,
    required this.buttons,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: kBgCard2,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: kBorder),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 17, color: kText),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontFamily: kFontSans,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: kText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Urutkan dari $desc',
            style: const TextStyle(
              fontFamily: kFontSans,
              fontSize: 12.5,
              color: kTextMuted,
            ),
          ),
          const SizedBox(height: 24),
          for (var i = 0; i < buttons.length; i++) ...[
            _SortBtn(
              label: buttons[i].$1,
              onTap: () => onSelect(buttons[i].$2),
            ),
            if (i < buttons.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

// ── Sort button ───────────────────────────────────
class _SortBtn extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _SortBtn({required this.label, required this.onTap});

  @override
  State<_SortBtn> createState() => _SortBtnState();
}

class _SortBtnState extends State<_SortBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          width: double.infinity,
          height: 38,
          decoration: BoxDecoration(
            color: _hovered ? kInk : kBg,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: _hovered ? kInk : kBorder),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: TextStyle(
              fontFamily: kFontSans,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: _hovered ? Colors.white : kText,
            ),
          ),
        ),
      ),
    );
  }
}
