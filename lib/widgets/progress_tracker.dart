import 'package:flutter/material.dart';

class ProgressTracker extends StatelessWidget {
  final double progress; // 0.0 -> 1.0
  final String milestoneMessage;

  const ProgressTracker({
    super.key,
    required this.progress,
    required this.milestoneMessage,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).round();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.deepPurple.shade100, width: 1),
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            color: Colors.deepPurple.withOpacity(0.06),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.explore, color: Colors.deepPurple),
              const SizedBox(width: 8),
              Text('Adventure Progress',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple[800],
                      )),
              const Spacer(),
              Text('$pct%',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.deepPurple)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.deepPurple.shade50,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.deepPurple),
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: milestoneMessage.isEmpty
                ? const SizedBox.shrink()
                : Text(
                    milestoneMessage,
                    key: ValueKey(milestoneMessage),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.deepPurple,
                    ),
                  ),
          ),
          const SizedBox(height: 4),
          const _MilestoneDots(),
        ],
      ),
    );
  }
}

class _MilestoneDots extends StatelessWidget {
  const _MilestoneDots();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        _Dot(label: '25%'),
        SizedBox(width: 6),
        _Dot(label: '50%'),
        SizedBox(width: 6),
        _Dot(label: '75%'),
        SizedBox(width: 6),
        _Dot(label: '100%'),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  final String label;
  const _Dot({required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      visualDensity: VisualDensity.compact,
      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
      backgroundColor: Colors.deepPurple.shade50,
      side: BorderSide(color: Colors.deepPurple.shade100),
      label: Text(label, style: const TextStyle(color: Colors.deepPurple)),
    );
  }
}
