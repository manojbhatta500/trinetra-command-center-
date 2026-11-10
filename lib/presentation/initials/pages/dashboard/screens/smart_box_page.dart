
import 'package:flutter/material.dart';
import '../widgets/dashboard_widgets.dart';

class SmartBoxPage extends StatelessWidget {
  const SmartBoxPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PagePadding(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageIntro(
            eyebrow: 'Edge intelligence',
            title: 'Smart Box',
            subtitle:
                'The local edge node reads equipment telemetry, maintains secure connectivity and applies safe control rules.',
          ),
          const Panel(
            title: 'Device overview',
            subtitle: 'Node 001 · ESP32 prototype',
            child: Column(
              children: [
                _DeviceRow('Device identity', 'JSH-NODE-001'),
                _DeviceRow('Hardware', 'ESP32 prototype'),
                _DeviceRow('Firmware', 'Not deployed'),
                _DeviceRow('Backend connection', 'Not configured'),
                _DeviceRow('MQTT broker', 'Planned'),
                Align(
                  alignment: Alignment.centerLeft,
                  child: StatusPill(
                    label: 'NOT CONNECTED',
                    good: false,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Panel(
            title: 'Communication flow',
            subtitle: 'Planned device communication path',
            child: Column(
              children: [
                _StepRow('01', 'Read equipment', 'RS485 / Modbus RTU'),
                _StepRow('02', 'Authenticate', 'Device ID + secret'),
                _StepRow('03', 'Send telemetry', 'Secure HTTPS initially'),
                _StepRow('04', 'Receive guidance', 'Local deterministic control'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Panel(
            title: 'Local safety',
            subtitle: 'Control principles for the edge device',
            child: Column(
              children: [
                _SafetyRow('Cloud-independent protection', true),
                _SafetyRow('Battery reserve threshold', true),
                _SafetyRow('Safe shutdown behaviour', false),
                _SafetyRow('Communication-loss handling', false),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Panel(
            title: 'Telemetry channels',
            subtitle: 'Proposed data points for Node 001',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ChannelChip('Solar voltage'),
                _ChannelChip('Solar power'),
                _ChannelChip('Battery SOC'),
                _ChannelChip('Battery voltage'),
                _ChannelChip('Grid import'),
                _ChannelChip('GPU load'),
                _ChannelChip('Device temperature'),
                _ChannelChip('Network status'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  final String label;
  final String value;
  const _DeviceRow(this.label, this.value);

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

class _StepRow extends StatelessWidget {
  final String number;
  final String title;
  final String detail;
  const _StepRow(this.number, this.title, this.detail);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            width: 29,
            height: 29,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF7FD),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                color: Color(0xFF329AC5),
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF344D5B),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 9,
                    color: Color(0xFF8195A0),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyRow extends StatelessWidget {
  final String label;
  final bool planned;
  const _SafetyRow(this.label, this.planned);

  @override
  Widget build(BuildContext context) {
    final color = planned
        ? const Color(0xFF28A68A)
        : const Color(0xFFE0A044);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(
            planned ? Icons.check_circle_rounded : Icons.pending_outlined,
            size: 15,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF526B79),
              ),
            ),
          ),
          Text(
            planned ? 'PLANNED' : 'TODO',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChannelChip extends StatelessWidget {
  final String label;
  const _ChannelChip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FD),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFDCEFF7)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: Color(0xFF477184),
        ),
      ),
    );
  }
}
