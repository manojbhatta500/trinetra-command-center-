
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import 'package:trinetra_command_center/blocs/my_cred/my_cred_cubit.dart';
import 'package:trinetra_command_center/utils/storage_manager.dart' show StorageManager;
import 'package:trinetra_command_center/utils/theme.dart';

import 'dashboard_home_page.dart';
import 'compute_page.dart';
import 'energy_page.dart';
import 'smart_box_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int selected = 0;
  bool collapsed = false;

  final destinations = const [
    (title: 'Dashboard', icon: Icons.grid_view_rounded),
    (title: 'Compute', icon: Icons.memory_rounded),
    (title: 'Energy', icon: Icons.bolt_rounded),
    (title: 'Smart Box', icon: Icons.developer_board_rounded),
  ];

  final pages = const [
    DashboardHomePage(),
    ComputePage(),
    EnergyPage(),
    SmartBoxPage(),
  ];
bool hasToken = false;
late final MyCredCubit _myCredCubit;

@override
void initState() {
  super.initState();
  _myCredCubit = MyCredCubit();
  _checkTokenAndLoadCred();
}

Future<void> _checkTokenAndLoadCred() async {
  final token = await StorageManager.get(StorageManager.tokenKey);
  final validToken = token != null && token.isNotEmpty;
  if (!mounted) return;
  setState(() => hasToken = validToken);

  if (validToken) {
    await _myCredCubit.get_my_cred(token);
  }
}

@override
void dispose() {
  _myCredCubit.close();
  super.dispose();
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.glacier,
      body: SafeArea(
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: collapsed ? 78 : 238,
              margin: const EdgeInsets.all(14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(225),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF245B77).withAlpha(12),
                    blurRadius: 25,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.deepBlue,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                      if (!collapsed) ...[
                        const SizedBox(width: 12),
                        Text(
                          'JASHALING',
                          style: TextStyle(
                            color: AppColors.black,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 36),
                  if (!collapsed)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10, bottom: 12),
                        child: Text(
                          'WORKSPACE',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.6,
                          ),
                        ),
                      ),
                    ),
                  ...List.generate(destinations.length, (i) {
                    final item = destinations[i];
                    final active = selected == i;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Tooltip(
                        message: item.title,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(13),
                          onTap: () => setState(() => selected = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            height: 48,
                            padding: EdgeInsets.symmetric(
                              horizontal: collapsed ? 0 : 13,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.deepBlue.withAlpha(13)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: active
                                    ? AppColors.skyBlue.withAlpha(55)
                                    : Colors.transparent,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: collapsed
                                  ? MainAxisAlignment.center
                                  : MainAxisAlignment.start,
                              children: [
                                Icon(
                                  item.icon,
                                  color: active
                                      ? AppColors.deepBlue
                                      : AppColors.secondaryText,
                                  size: 20,
                                ),
                                if (!collapsed) ...[
                                  const SizedBox(width: 13),
                                  Text(
                                    item.title,
                                    style: TextStyle(
                                      color: active
                                          ? AppColors.deepBlue
                                          : AppColors.secondaryText,
                                      fontSize: 13,
                                      fontWeight: active
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (active)
                                    const CircleAvatar(
                                      radius: 3,
                                      backgroundColor: Color(0xFF49B9E9),
                                    ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  const Spacer(),
                  if (!collapsed)
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F9FD),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: const Color(0xFFDDEFF8)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.hub_rounded,
                            color: Color(0xFF329AC5),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Many nodes. One purpose.',
                            style: TextStyle(
                              color: AppColors.deepBlue,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Energy, intelligence and connection.',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  IconButton(
                    tooltip: 'Collapse sidebar',
                    onPressed: () =>
                        setState(() => collapsed = !collapsed),
                    icon: Icon(
                      collapsed
                          ? Icons.keyboard_double_arrow_right
                          : Icons.keyboard_double_arrow_left,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 76,
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Row(
                      children: [
                        Text(
                          destinations[selected].title,
                          style: TextStyle(
                            color: AppColors.black,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        Container(
                         
                          child:  Row(
                            children: [
                              CircleAvatar(
                                radius: 3,
                                backgroundColor: Color(0xFFE8A33D),
                              ),
                              SizedBox(width: 7),

                             _buildTokenStatusBadge()

                              // Text(
                              //   'DEMO MODE',
                              //   style: TextStyle(
                              //     fontSize: 9,
                              //     fontWeight: FontWeight.w900,
                              //     color: Color(0xFF6F8795),
                              //     letterSpacing: 1,
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        CircleAvatar(
                          backgroundColor: AppColors.deepBlue.withAlpha(15),
                          child: Icon(
                            Icons.person_outline,
                            color: AppColors.deepBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: KeyedSubtree(
                        key: ValueKey(selected),
                        // Lets pages check the logged-in user's role.
                        child: BlocProvider.value(
                          value: _myCredCubit,
                          child: pages[selected],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


Widget _buildTokenStatusBadge() {
  return BlocBuilder<MyCredCubit, MyCredState>(
    bloc: _myCredCubit,
    builder: (context, state) {
      if (state is MyCredLoading) {
        return Shimmer.fromColors(
          baseColor: const Color(0xFFE0ECF2),
          highlightColor: Colors.white,
          child: Container(
            width: 148,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
      }

      if (state is MyCredSuccess) {
        final user = state.data.user;
        final email = user?.email ?? 'Unknown user';
        final userType = (user?.userType ?? 'User').toUpperCase();

        return Container(
           padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(190),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white),
                          ),
          
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
             
              Text(
                ' $email',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.commandBlue,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(
                  color: AppColors.deepBlue.withAlpha(16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  userType,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: AppColors.deepBlue,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return const SizedBox.shrink();
    },
  );
}}