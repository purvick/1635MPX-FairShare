import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/chore.dart';
import '../models/member.dart';
import '../viewmodels/chore_viewmodel.dart';

class WheelPainter extends CustomPainter {
  WheelPainter(this.members);
  final List<Member> members;
  static const colors = [
    Color(0xFF3F51B5), Color(0xFF00695C), Color(0xFFBF360C),
    Color(0xFF6A1B9A), Color(0xFF2E7D32), Color(0xFFAD1457),
  ]; // dark enough for white text

  @override
  void paint(Canvas canvas, Size size) {
    if (members.isEmpty) return;
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final sweep = 2 * pi / members.length;
    for (var i = 0; i < members.length; i++) {
      // Slice 0 is centered at the top when rotation = 0.
      final start = -pi / 2 + i * sweep - sweep / 2;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, sweep,
          true, Paint()..color = colors[i % colors.length]);
      final mid = -pi / 2 + i * sweep;
      final tp = TextPainter(
        text: TextSpan(
          text: members[i].name,
          style: GoogleFonts.fredoka(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: radius * 0.6);
      final pos = center + Offset(cos(mid), sin(mid)) * radius * 0.62;
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(WheelPainter old) => old.members != members;
}

class WheelView extends StatefulWidget {
  const WheelView({super.key, required this.chore});
  final Chore chore;
  @override
  State<WheelView> createState() => _WheelViewState();
}

class _WheelViewState extends State<WheelView> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(seconds: 4));
  late final Animation<double> _curve =
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);

  double _angle = 0, _from = 0, _to = 0;
  int _lastTick = 0;
  bool _spinning = false;
  Member? _winner;

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _spin(ChoreViewModel vm) async {
    final members = vm.state.members;
    final winner = vm.pickFor(widget.chore); // pick first, then animate to it
    if (winner == null || _spinning) return;

    final sweep = 2 * pi / members.length;
    final idx = members.indexOf(winner);
    final landing = (2 * pi - idx * sweep) % (2 * pi);
    _from = _angle % (2 * pi);
    _to = 6 * 2 * pi + landing;
    _lastTick = ((_from + sweep / 2) / sweep).floor();
    setState(() { _spinning = true; _winner = null; });

    void listener() {
      final a = _from + (_to - _from) * _curve.value;
      final tick = ((a + sweep / 2) / sweep).floor();
      if (tick != _lastTick) {
        _lastTick = tick;
        HapticFeedback.selectionClick(); // tick as each slice passes
      }
      setState(() => _angle = a);
    }

    _ctrl.addListener(listener);
    await _ctrl.forward(from: 0);
    _ctrl.removeListener(listener);

    HapticFeedback.heavyImpact(); // landing thud
    await vm.assign(widget.chore, winner);
    if (mounted) setState(() { _spinning = false; _winner = winner; });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChoreViewModel>();
    final members = vm.state.members;
    return Scaffold(
      appBar: AppBar(title: Text(widget.chore.title)),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.arrow_drop_down, size: 48),
          SizedBox(
            width: 280, height: 280,
            child: Transform.rotate(
              angle: _angle,
              child: CustomPaint(painter: WheelPainter(members)),
            ),
          ),
          const SizedBox(height: 24),
          if (_winner != null)
            Text('${_winner!.name} got it!',
                style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _spinning
                ? null
                : _winner != null
                    ? () => Navigator.pop(context)
                    : () => _spin(vm),
            icon: Icon(_winner != null ? Icons.check : Icons.casino),
            label: Text(_winner != null ? 'Done' : 'Spin!'),
          ),
        ]),
      ),
    );
  }
}