import 'package:flutter/material.dart';
import 'package:trinetra_command_center/blocs/auth/auth_cubit.dart';
import 'package:trinetra_command_center/blocs/my_cred/my_cred_cubit.dart';
import 'package:trinetra_command_center/presentation/initials/pages/homepage/homepage.dart';
import 'package:trinetra_command_center/utils/theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.commandBlue,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.deepBlue,
          onPrimary: AppColors.white,
          secondary: AppColors.skyBlue,
          onSecondary: AppColors.black,
          surface: AppColors.white,
          onSurface: AppColors.black,
        );

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthCubit()),
        BlocProvider(create: (context) => MyCredCubit()),

      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Shankar Energy Command Center',

        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          colorScheme: colorScheme,

          scaffoldBackgroundColor: AppColors.glacier,

          textTheme: const TextTheme(
            headlineLarge: TextStyle(
              color: AppColors.black,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.2,
            ),
            headlineMedium: TextStyle(
              color: AppColors.black,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
            titleLarge: TextStyle(
              color: AppColors.black,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
            bodyLarge: TextStyle(color: AppColors.black, fontSize: 16),
            bodyMedium: TextStyle(color: AppColors.secondaryText, fontSize: 14),
          ),

          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.glacier,
            foregroundColor: AppColors.black,
            elevation: 0,
            centerTitle: false,
          ),

          cardTheme: CardThemeData(
            color: AppColors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.border),
            ),
          ),

          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.commandBlue,
              foregroundColor: AppColors.black,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),

          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.white,
            hintStyle: const TextStyle(color: AppColors.secondaryText),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.commandBlue,
                width: 2,
              ),
            ),
          ),
        ),

        home: HomePage(),
      ),
    );
  }
}
