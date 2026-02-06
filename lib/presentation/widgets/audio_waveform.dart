import 'dart:math';

import 'package:flutter/material.dart';

class AudioWaveform extends StatefulWidget {
  const AudioWaveform({
    super.key,
    this.barCount = 18,
    this.height = 48,
  });

  final int barCount;
  final double height;

  @override
  State<AudioWaveform> createState() => _AudioWaveformState();
}

class _AudioWaveformState extends State<AudioWaveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final bars = List.generate(widget.barCount, (index) {
            final base = (_random.nextDouble() * 0.6) + 0.2;
            final pulse = 0.5 + 0.5 * _controller.value;
            return base * pulse;
          });
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final value in bars)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 4,
                  height: widget.height * value,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
