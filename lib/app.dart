import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'core/constants/app_colors.dart';
import 'core/constants/app_text_styles.dart';
import 'core/state/app_cubit.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/views/auth_screen.dart';
import 'features/home/presentation/views/home_screen.dart';

class MestreProApp extends StatelessWidget {
  const MestreProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppCubit>(
      create: (_) => AppCubit()..checkAuth(),
      child: MaterialApp(
        title: 'MestrePro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const _AppRoot(),
      ),
    );
  }
}

class _AppRoot extends StatelessWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppCubit, AppStateModel>(
      builder: (context, state) {
        if (!state.authChecked) {
          return Scaffold(
            backgroundColor: AppColors.surfaceDark,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.hardHat,
                      color: AppColors.primary, size: 64),
                  const SizedBox(height: 16),
                  Text(
                    'MestrePro',
                    style: AppTextStyles.displayMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const CircularProgressIndicator(color: AppColors.primary),
                ],
              ),
            ),
          );
        }

        if (state.isAuthenticated) {
          return const HomeScreen();
        }

        return const AuthScreen();
      },
    );
  }
}
