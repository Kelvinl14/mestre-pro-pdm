import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/state/app_cubit.dart';
import '../../../../core/ui/components/app_button.dart';
import '../../../../core/ui/components/app_text_field.dart';

enum AuthMode { login, signupMaster, signupWorker }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthMode _mode = AuthMode.login;

  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final cubit = context.read<AppCubit>();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();
    final code = _codeController.text.trim();

    if (_mode == AuthMode.login) {
      cubit.login(email, password);
    } else if (_mode == AuthMode.signupMaster) {
      cubit.registerMaster(name, email, password);
    } else {
      cubit.registerWorkerWithCode(name, email, password, code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: BlocConsumer<AppCubit, AppStateModel>(
                listener: (context, state) {
                  if (state.errorMessage != null &&
                      state.errorMessage!.isNotEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.errorMessage!),
                        backgroundColor: AppColors.danger,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  return Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ── Logo MestrePro ─────────────────────────────────
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(LucideIcons.hardHat,
                                  color: AppColors.primary, size: 28),
                              const SizedBox(width: 8),
                              Text(
                                'MestrePro',
                                style: AppTextStyles.displaySmall.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // ── Segmented Control (Abas) ───────────────────────
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.borderLight,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                _modeTab('Entrar', AuthMode.login),
                                _modeTab(
                                    'Cadastrar MASTER', AuthMode.signupMaster),
                                _modeTab(
                                    'Sou Funcionário', AuthMode.signupWorker),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // ── Campos dinâmicos por modo ─────────────────────
                          if (_mode != AuthMode.login) ...[
                            AppTextField(
                              label: 'Nome Completo',
                              hintText: 'Seu nome completo',
                              controller: _nameController,
                              prefixIcon:
                                  const Icon(LucideIcons.user, size: 18),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Informe seu nome';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                          ],

                          if (_mode == AuthMode.signupWorker) ...[
                            AppTextField(
                              label: 'Código de Acesso',
                              hintText: 'Código gerado pelo Mestre',
                              controller: _codeController,
                              prefixIcon: const Icon(LucideIcons.key, size: 18),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Informe o código de acesso';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                          ],

                          AppTextField(
                            label: 'E-mail',
                            hintText: 'exemplo@email.com',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: const Icon(LucideIcons.mail, size: 18),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Informe seu e-mail';
                              }
                              if (!val.contains('@')) {
                                return 'E-mail inválido';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),

                          AppTextField(
                            label: 'Senha',
                            hintText: 'Mínimo de 6 dígitos',
                            controller: _passwordController,
                            obscureText: true,
                            prefixIcon: const Icon(LucideIcons.lock, size: 18),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Informe sua senha';
                              }
                              if (val.length < 6) {
                                return 'A senha deve ter pelo menos 6 caracteres';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // ── Botão Principal ────────────────────────────────
                          AppButton(
                            label: _buttonLabel,
                            onPressed: _submit,
                            isLoading: state.isLoading,
                            fullWidth: true,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _modeTab(String label, AuthMode mode) {
    final isSelected = _mode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _mode = mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? AppColors.textHeadline : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  String get _buttonLabel {
    switch (_mode) {
      case AuthMode.login:
        return 'Entrar';
      case AuthMode.signupMaster:
        return 'Criar conta MASTER';
      case AuthMode.signupWorker:
        return 'Criar acesso WORKER';
    }
  }
}
