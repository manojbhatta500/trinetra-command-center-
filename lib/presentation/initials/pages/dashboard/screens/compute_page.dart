
import 'package:flutter/material.dart';
import '../widgets/dashboard_widgets.dart';

class ComputePage extends StatelessWidget {
  const ComputePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PagePadding(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageIntro(
            eyebrow: 'Compute infrastructure',
            title: 'GPU compute',
            subtitle:
                'Monitor the workstation, GPU utilisation and rental performance.',
          ),
          const Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              SizedBox(
                width: 220,
                child: MetricCard(
                  label: 'GPU model',
                  value: 'RTX 3090',
                  detail: '24 GB VRAM · Demo',
                  icon: Icons.memory_rounded,
                ),
              ),
              SizedBox(
                width: 220,
                child: MetricCard(
                  label: 'Utilisation',
                  value: '42%',
                  detail: 'Illustrative workload',
                  icon: Icons.speed_rounded,
                ),
              ),
              SizedBox(
                width: 220,
                child: MetricCard(
                  label: 'Host revenue',
                  value: '£3.84',
                  detail: 'Illustrative month-to-date',
                  icon: Icons.payments_outlined,
                  accent: Color(0xFF28A68A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Panel(
            title: 'GPU workload',
            subtitle: 'Illustrative utilisation trend',
            child: MiniBarChart(
              values: [25, 32, 28, 48, 42, 55, 39, 63, 50, 42, 58, 42],
            ),
          ),
          const SizedBox(height: 16),
          const Panel(
            title: 'Machine details',
            subtitle: 'Node 001 · Single-GPU workstation',
            child: Column(
              children: [
                _SpecRow('GPU model', 'NVIDIA RTX 3090'),
                _SpecRow('GPU memory', '24 GB'),
                _SpecRow('GPU power rating', '350 W'),
                _SpecRow('Host platform', 'Not connected'),
                _SpecRow('Driver status', 'Not verified'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Panel(
            title: 'Rental performance',
            subtitle: 'No marketplace account is connected yet',
            child: Column(
              children: [
                _SpecRow('Marketplace', 'Vast.ai · Not connected'),
                _SpecRow('Example asking rate', r'$0.21 / GPU-hour'),
                _SpecRow('Paid utilisation', 'Not measured'),
                _SpecRow('Net profitability', 'Not established'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;

  const _SpecRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF8195A0),
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Color(0xFF344D5B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
