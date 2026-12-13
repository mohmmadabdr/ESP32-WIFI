import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../Features/Device/device.dart';

Color metricColor(MetricStatus? s, BuildContext context) => switch (s) {
      MetricStatus.good => const Color(0xFF0F6E56),
      MetricStatus.warn => const Color(0xFF854F0B),
      MetricStatus.bad => const Color(0xFFA32D2D),
      null => Theme.of(context).colorScheme.onSurfaceVariant,
    };

/// A titled card holding a list of [MetricRow]s.
class MetricSection extends StatelessWidget {
  const MetricSection({super.key, required this.title, required this.icon, required this.children});

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 6),
            ...children,
          ],
        ),
      ),
    );
  }
}

class MetricRow extends StatelessWidget {
  const MetricRow({super.key, required this.label, required this.value, this.status, this.hint});

  final String label;
  final String value;
  final MetricStatus? status;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = metricColor(status, context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: CircleAvatar(radius: 4, backgroundColor: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodyMedium),
                if (hint != null) Text(hint!, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(value, style: theme.textTheme.bodyLarge?.copyWith(color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Overall 0–100 score with the advice tips under it.
class ScoreCard extends StatelessWidget {
  const ScoreCard({super.key, required this.metrics});

  final IndoorMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = metricColor(metrics.scoreStatus, context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 76,
              height: 76,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: metrics.score / 100,
                    strokeWidth: 7,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.15),
                  ),
                  Center(
                    child: Text('${metrics.score}',
                        style: theme.textTheme.headlineSmall?.copyWith(color: color)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('kpi_score_title'.tr, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  for (final tip in metrics.tips)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text('• ${'kpi_tip_${tip.name}'.tr}', style: theme.textTheme.bodyMedium),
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

class TrendIcon extends StatelessWidget {
  const TrendIcon({super.key, required this.trend});
  final Trend trend;

  @override
  Widget build(BuildContext context) {
    final (icon, tip) = switch (trend) {
      Trend.up => (Icons.trending_up, 'kpi_trend_up'),
      Trend.down => (Icons.trending_down, 'kpi_trend_down'),
      Trend.stable => (Icons.trending_flat, 'kpi_trend_stable'),
    };
    return Tooltip(message: tip.tr, child: Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant));
  }
}
