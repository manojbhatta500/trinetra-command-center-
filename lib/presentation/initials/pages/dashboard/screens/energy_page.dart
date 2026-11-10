
import 'package:flutter/material.dart';
import '../widgets/dashboard_widgets.dart';

class EnergyPage extends StatelessWidget {
  const EnergyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PagePadding(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageIntro(
            eyebrow: 'Power management',
            title: 'Energy system',
            subtitle:
                'Solar generation, battery storage, grid supply and compute demand.',
          ),
          const Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              SizedBox(
                width: 210,
                child: MetricCard(
                  label: 'Solar generation',
                  value: '2.4 kW',
                  detail: 'Illustrative output',
                  icon: Icons.wb_sunny_outlined,
                ),
              ),
              SizedBox(
                width: 210,
                child: MetricCard(
                  label: 'Battery',
                  value: '78%',
                  detail: 'Demo state of charge',
                  icon: Icons.battery_charging_full_rounded,
                  accent: Color(0xFF28A68A),
                ),
              ),
              SizedBox(
                width: 210,
                child: MetricCard(
                  label: 'Grid import',
                  value: '0.6 kW',
                  detail: 'Illustrative input',
                  icon: Icons.electrical_services_rounded,
                ),
              ),
              SizedBox(
                width: 210,
                child: MetricCard(
                  label: 'Compute load',
                  value: '0.42 kW',
                  detail: 'Illustrative workstation draw',
                  icon: Icons.memory_rounded,
                  accent: Color(0xFF28A68A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Panel(
            title: 'Energy flow',
            subtitle: 'Illustrative power balance · Not live inverter data',
            child: Column(
              children: [
                _FlowRow(
                  Icons.wb_sunny_outlined,
                  'Solar array',
                  '2.4 kW',
                  Color(0xFF329AC5),
                ),
                _FlowRow(
                  Icons.battery_charging_full_rounded,
                  'Battery charging',
                  '1.1 kW',
                  Color(0xFF28A68A),
                ),
                _FlowRow(
                  Icons.memory_rounded,
                  'GPU workstation',
                  '0.42 kW',
                  Color(0xFF329AC5),
                ),
                _FlowRow(
                  Icons.home_work_outlined,
                  'Other system loads',
                  '0.3 kW',
                  Color(0xFF8AA0AD),
                ),
                _FlowRow(
                  Icons.electrical_services_rounded,
                  'Grid import',
                  '0.6 kW',
                  Color(0xFFE0A044),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Panel(
            title: 'Solar generation profile',
            subtitle: 'Illustrative output across the day',
            child: MiniBarChart(
              values: [5, 12, 25, 42, 64, 82, 96, 88, 71, 49, 24, 8],
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _FlowRow(this.icon, this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withAlpha(18),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 17),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF526B79),
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: Color(0xFF304A58),
            ),
          ),
        ],
      ),
    );
  }
}
