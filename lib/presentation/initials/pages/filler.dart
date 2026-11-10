///
///
///
///
///
///
///
///
///
/*
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:trinetra_command_center/utils/theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  int _selectedNav = 0;
  bool _showWelcome = true;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return const _WideScreenRequired();
        }

        return Scaffold(
          backgroundColor: AppColors.glacier,
          body: Row(
            children: [
              _Sidebar(
                selectedIndex: _selectedNav,
                onSelect: (index) {
                  setState(() => _selectedNav = index);
                },
              ),
              Expanded(
                child: Column(
                  children: [
                    _TopBar(onRegister: _registerDevice),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          32, 28, 32, 40,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 1600,
                            ),
                            child: _selectedNav == 0
                                ? _buildDashboard()
                                : _buildPlaceholder(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDashboard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          child: _showWelcome
              ? _WelcomeBanner(
                  key: const ValueKey('welcome'),
                  onDismiss: () {
                    setState(() => _showWelcome = false);
                  },
                )
              : const SizedBox.shrink(key: ValueKey('empty')),
        ),
        const SizedBox(height: 28),

        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Energy overview',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your distributed energy ecosystem, at a glance.',
                    style: TextStyle(
                      color: AppColors.ink.withValues(alpha: 0.62),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            _LiveBadge(),
          ],
        ),
        const SizedBox(height: 22),

        const Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _MetricCard(
              icon: Icons.hub_rounded,
              label: 'Registered nodes',
              value: '04',
              footnote: 'Prototype environment',
              accent: AppColors.deepBlue,
            ),
            _MetricCard(
              icon: Icons.solar_power_rounded,
              label: 'Energy generation',
              value: '— kWh',
              footnote: 'Awaiting live telemetry',
              accent: Color(0xFF138A78),
            ),
            _MetricCard(
              icon: Icons.bolt_rounded,
              label: 'System status',
              value: 'Standby',
              footnote: 'Backend integration pending',
              accent: Color(0xFFB7791F),
            ),
            _MetricCard(
              icon: Icons.shield_rounded,
              label: 'Control mode',
              value: 'Local-first',
              footnote: 'Safety logic stays at the edge',
              accent: Color(0xFF6756B5),
            ),
          ],
        ),
        const SizedBox(height: 22),

        LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= 950;

            final network = _Panel(
              title: 'The energy network',
              subtitle: 'A preview of your connected infrastructure',
              trailing: const _SmallLabel('DEVELOPMENT'),
              child: _NetworkVisual(controller: _motion),
            );

            final activity = _Panel(
              title: 'Command center',
              subtitle: 'Your next operational steps',
              child: Column(
                children: [
                  _ActionRow(
                    icon: Icons.add_to_queue_rounded,
                    title: 'Register a device',
                    description: 'Prepare an ESP32 node for authentication.',
                    onTap: _registerDevice,
                  ),
                  const Divider(height: 24),
                  _ActionRow(
                    icon: Icons.cable_rounded,
                    title: 'Connect your backend',
                    description: 'Prepare the FastAPI connection.',
                    onTap: () => _showMessage(
                      'Backend connection setup is the next step.',
                    ),
                  ),
                  const Divider(height: 24),
                  _ActionRow(
                    icon: Icons.analytics_outlined,
                    title: 'Review telemetry',
                    description: 'Display measurements when devices connect.',
                    onTap: () => _showMessage(
                      'Telemetry will appear after integration.',
                    ),
                  ),
                ],
              ),
            );

            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: network),
                  const SizedBox(width: 20),
                  Expanded(flex: 5, child: activity),
                ],
              );
            }

            return Column(
              children: [
                network,
                const SizedBox(height: 20),
                activity,
              ],
            );
          },
        ),
        const SizedBox(height: 22),

        _Panel(
          title: 'Built for a bigger energy system',
          subtitle: 'From one Smart Box to a coordinated fleet.',
          child: const Row(
            children: [
              Expanded(
                child: _Feature(
                  icon: Icons.memory_rounded,
                  title: 'Edge intelligence',
                  detail: 'Measure locally. Enforce safety limits.',
                ),
              ),
              SizedBox(width: 20),
              Expanded(
                child: _Feature(
                  icon: Icons.cloud_sync_rounded,
                  title: 'Central coordination',
                  detail: 'Connect devices through a trusted backend.',
                ),
              ),
              SizedBox(width: 20),
              Expanded(
                child: _Feature(
                  icon: Icons.electric_bolt_rounded,
                  title: 'One energy ecosystem',
                  detail: 'Build towards smarter distributed energy.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: Text(
            'TRINETRA COMMAND CENTER  •  DEVELOPMENT BUILD',
            style: TextStyle(
              color: AppColors.ink.withValues(alpha: 0.42),
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    const names = [
      'Overview',
      'Devices',
      'Energy network',
      'Telemetry',
      'Settings',
    ];

    return _Panel(
      title: names[_selectedNav],
      subtitle: 'Your workspace is ready to be built.',
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(
          child: Icon(
            Icons.construction_rounded,
            size: 52,
            color: AppColors.deepBlue,
          ),
        ),
      ),
    );
  }

  void _registerDevice() {
    _showMessage(
      'Device registration UI is the next feature to implement.',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.ink,
        ),
      );
  }
}

class _Sidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _Sidebar({
    required this.selectedIndex,
    required this.onSelect,
  });

  static const items = [
    (Icons.space_dashboard_rounded, 'Overview'),
    (Icons.devices_other_rounded, 'Devices'),
    (Icons.hub_rounded, 'Energy network'),
    (Icons.monitor_heart_rounded, 'Telemetry'),
    (Icons.settings_rounded, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 238,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        border: Border(
          right: BorderSide(
            color: AppColors.deepBlue.withValues(alpha: 0.10),
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 14, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.deepBlue,
                          AppColors.commandBlue,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.bolt_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TRINETRA',
                          style: TextStyle(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.3,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'ENERGY SYSTEMS',
                          style: TextStyle(
                            color: AppColors.deepBlue,
                            fontSize: 9,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 44),
              const _NavLabel('WORKSPACE'),
              const SizedBox(height: 12),
              for (int i = 0; i < items.length; i++)
                _NavItem(
                  icon: items[i].$1,
                  label: items[i].$2,
                  selected: selectedIndex == i,
                  onTap: () => onSelect(i),
                ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.glacier,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.deepBlue.withValues(alpha: 0.12),
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.developer_board_rounded,
                      color: AppColors.deepBlue,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Prototype mode',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Live devices are not connected yet.',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: AppColors.skyBlue,
                    child: Icon(
                      Icons.person_rounded,
                      color: AppColors.deepBlue,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Administrator',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.more_horiz_rounded,
                    color: Colors.black54,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLabel extends StatelessWidget {
  final String text;
  const _NavLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Text(
          text,
          style: const TextStyle(
            color: Color(0xFF8393A5),
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
      );
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.skyBlue.withValues(alpha: 0.34)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.commandBlue.withValues(alpha: 0.20)
                : Colors.transparent,
          ),
        ),
        child: ListTile(
          dense: true,
          visualDensity: const VisualDensity(vertical: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          leading: Icon(
            icon,
            size: 20,
            color: selected
                ? AppColors.deepBlue
                : const Color(0xFF718096),
          ),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? AppColors.deepBlue : AppColors.ink,
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onRegister;
  const _TopBar({required this.onRegister});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        border: Border(
          bottom: BorderSide(
            color: AppColors.deepBlue.withValues(alpha: 0.10),
          ),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.grid_view_rounded,
            size: 18,
            color: AppColors.deepBlue,
          ),
          const SizedBox(width: 10),
          const Text(
            'Operations',
            style: TextStyle(
              color: AppColors.ink,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          const Spacer(),
          const _SmallLabel('LOCAL PREVIEW'),
          const SizedBox(width: 18),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: onRegister,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Register device'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepBlue,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 18,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  final VoidCallback onDismiss;

  const _WelcomeBanner({
    super.key,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - value)),
          child: child,
        ),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF176B96),
              Color(0xFF38A9DB),
              Color(0xFF82D8EB),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepBlue.withValues(alpha: 0.16),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          children: [
            const Padding(
              padding: EdgeInsets.only(right: 42),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SmallLabel('YOUR ENERGY ECOSYSTEM'),
                  SizedBox(height: 15),
                  Text(
                    'Many nodes.\nOne command center.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.13,
                      letterSpacing: -1.1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'A single workspace to register devices, monitor nodes, '
                    'and build towards a coordinated energy network.',
                    style: TextStyle(
                      color: Color(0xFFEAF9FF),
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              child: IconButton(
                onPressed: onDismiss,
                tooltip: 'Dismiss welcome panel',
                icon: const Icon(
                  Icons.close_rounded,
                  color: Colors.white70,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String footnote;
  final Color accent;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.footnote,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 255,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.94, end: 1),
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) => Transform.scale(
          scale: scale,
          alignment: Alignment.topLeft,
          child: child,
        ),
        child: Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: accent.withValues(alpha: 0.12),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepBlue.withValues(alpha: 0.045),
                blurRadius: 20,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accent, size: 21),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.north_east_rounded,
                    color: Color(0xFF9AA9B9),
                    size: 17,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF6B7D90),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                footnote,
                style: const TextStyle(
                  color: Color(0xFF8A9AA9),
                  fontSize: 10,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  const _Panel({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.deepBlue.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepBlue.withValues(alpha: 0.035),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF8292A2),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }
}

class _NetworkVisual extends StatelessWidget {
  final AnimationController controller;

  const _NetworkVisual({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Container(
          height: 265,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFFF2FAFE),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _GridPainter(),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _NetworkPainter(controller.value),
                ),
              ),
              Align(
                child: Container(
                  width: 98,
                  height: 98,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: AppColors.commandBlue.withValues(alpha: 0.25),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.commandBlue.withValues(
                          alpha: 0.10 + 0.08 * math.sin(
                            controller.value * 2 * math.pi,
                          ).abs(),
                        ),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        size: 34,
                        color: AppColors.deepBlue,
                      ),
                      SizedBox(height: 4),
                      Text(
                        'TRINETRA',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 9,
                          letterSpacing: 1,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const _NodeDot(
                left: 34,
                top: 36,
                icon: Icons.solar_power_rounded,
                label: 'Solar node',
              ),
              const _NodeDot(
                right: 28,
                top: 36,
                icon: Icons.factory_rounded,
                label: 'Site node',
              ),
              const _NodeDot(
                left: 36,
                bottom: 25,
                icon: Icons.home_work_rounded,
                label: 'Building',
              ),
              const _NodeDot(
                right: 30,
                bottom: 25,
                icon: Icons.memory_rounded,
                label: 'Smart Box',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.deepBlue.withValues(alpha: 0.055)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NetworkPainter extends CustomPainter {
  final double progress;

  _NetworkPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final nodes = [
      Offset(72, 65),
      Offset(size.width - 65, 65),
      Offset(75, size.height - 57),
      Offset(size.width - 70, size.height - 57),
    ];

    final linePaint = Paint()
      ..color = AppColors.commandBlue.withValues(alpha: 0.42)
      ..strokeWidth = 1.7
      ..style = PaintingStyle.stroke;

    for (final node in nodes) {
      canvas.drawLine(center, node, linePaint);

      final point = Offset(
        center.dx + (node.dx - center.dx) * progress,
        center.dy + (node.dy - center.dy) * progress,
      );

      canvas.drawCircle(
        point,
        3.5,
        Paint()..color = AppColors.commandBlue,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NetworkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _NodeDot extends StatelessWidget {
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;
  final IconData icon;
  final String label;

  const _NodeDot({
    this.left,
    this.right,
    this.top,
    this.bottom,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Container(
        width: 76,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.deepBlue.withValues(alpha: 0.13),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepBlue.withValues(alpha: 0.07),
              blurRadius: 12,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 19, color: AppColors.deepBlue),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5E5),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFF2D6A4)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.circle,
            size: 8,
            color: Color(0xFFB7791F),
          ),
          SizedBox(width: 8),
          Text(
            'Preview mode',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF8C5B12),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallLabel extends StatelessWidget {
  final String text;
  const _SmallLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.deepBlue,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _ActionRow({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.glacier,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: AppColors.deepBlue),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: const TextStyle(
                      color: Color(0xFF7C8B9B),
                      fontSize: 10,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Color(0xFF9AA9B9),
            ),
          ],
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;

  const _Feature({
    required this.icon,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.deepBlue, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                detail,
                style: const TextStyle(
                  color: Color(0xFF7C8B9B),
                  fontSize: 11,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WideScreenRequired extends StatelessWidget {
  const _WideScreenRequired();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.glacier,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(36),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: AppColors.deepBlue.withValues(alpha: 0.12),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.deepBlue.withValues(alpha: 0.08),
                    blurRadius: 36,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.skyBlue,
                          AppColors.commandBlue,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.desktop_windows_rounded,
                      size: 38,
                      color: AppColors.deepBlue,
                    ),
                  ),
                  const SizedBox(height: 26),
                  const Text(
                    'A wider view awaits.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Trinetra Command Center is designed for a full-width '
                    'laptop or desktop workspace. Please expand your '
                    'window to at least 600 pixels wide to continue.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF687B8E),
                      fontSize: 13,
                      height: 1.8,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.glacier,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.open_in_full_rounded,
                          size: 17,
                          color: AppColors.deepBlue,
                        ),
                        SizedBox(width: 9),
                        Text(
                          'MINIMUM WIDTH · 600 PX',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w900,
                            color: AppColors.deepBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
////
///
///
///
*/