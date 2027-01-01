import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_illustrations.dart';
import '../../../core/widgets/eco_states.dart';
import '../../../core/widgets/eco_text_field.dart';
import '../cubit/auth_cubit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().clearError();
    if (!_formKey.currentState!.validate()) return;
    // On success AuthCubit emits `authenticated` and the router redirects to Home.
    await context.read<AuthCubit>().login(_email.text, _password.text);
  }

  Future<void> _openAdminPanel() async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await ExternalLinks.openAdminPanel()) {
      messenger.showSnackBar(const SnackBar(content: Text('The admin page could not be opened.')));
    }
  }

  void _useDemoAccount() {
    _email.text = AppConfig.demoEmail;
    _password.text = AppConfig.demoPassword;
    context.read<AuthCubit>().clearError();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, EcoSpacing.l, EcoSpacing.screen, EcoSpacing.xl),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const EcoLogo(size: 44),
                        const SizedBox(width: 12),
                        Text(AppConfig.appName, style: EcoText.section.copyWith(color: EcoColors.forest)),
                      ],
                    ),
                    const SizedBox(height: EcoSpacing.xl),
                    Text('Welcome back!', style: EcoText.display),
                    const SizedBox(height: EcoSpacing.s),
                    Text(
                      'Good to see you again. Log in to keep sorting smarter and greener.',
                      style: EcoText.bodySecondary.copyWith(fontSize: 15.5),
                    ),
                    const SizedBox(height: EcoSpacing.l),
                    if (state.notice != null) ...[
                      EcoDemoNotice(message: state.notice!),
                      const SizedBox(height: EcoSpacing.m),
                    ],
                    if (state.errorMessage != null) ...[
                      _ErrorBanner(message: state.errorMessage!),
                      const SizedBox(height: EcoSpacing.m),
                    ],
                    EcoTextField(
                      label: 'Email',
                      controller: _email,
                      hint: 'name@example.com',
                      prefixIcon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: Validators.email,
                      enabled: !state.isBusy,
                    ),
                    const SizedBox(height: EcoSpacing.m),
                    EcoTextField(
                      label: 'Password',
                      controller: _password,
                      hint: 'Your password',
                      prefixIcon: Icons.lock_outline_rounded,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      validator: Validators.loginPassword,
                      onFieldSubmitted: (_) => _submit(),
                      enabled: !state.isBusy,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Forgot password? Password recovery is a future feature and needs backend support.',
                      style: EcoText.caption,
                    ),
                    const SizedBox(height: EcoSpacing.l),
                    EcoButton(label: 'Log in', onPressed: _submit, isLoading: state.isBusy),
                    const SizedBox(height: EcoSpacing.m),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('New to EcoGuide?', style: EcoText.bodySecondary),
                          EcoTextButton(
                            label: 'Create an account',
                            onPressed: state.isBusy ? null : () => context.push(Routes.register),
                          ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: EcoTextButton(label: 'Admin login', onPressed: _openAdminPanel),
                    ),
                    if (AppConfig.useMockData) ...[
                      const SizedBox(height: EcoSpacing.m),
                      Container(
                        padding: const EdgeInsets.all(EcoSpacing.m),
                        decoration: BoxDecoration(color: EcoColors.cream, borderRadius: BorderRadius.circular(EcoRadius.card)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Demonstration mode', style: EcoText.cardTitle),
                            const SizedBox(height: 4),
                            Text(
                              'No backend is connected, so sign-in is simulated. Try ${AppConfig.demoEmail} / ${AppConfig.demoPassword}, or register a new demo account.',
                              style: EcoText.caption,
                            ),
                            const SizedBox(height: 8),
                            EcoOutlinedButton(
                              label: 'Fill demo account',
                              icon: Icons.auto_fix_high_rounded,
                              onPressed: state.isBusy ? null : _useDemoAccount,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: EcoColors.errorTint,
          borderRadius: BorderRadius.circular(EcoRadius.chip),
          border: Border.all(color: EcoColors.error.withValues(alpha: 0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.error_outline_rounded, size: 20, color: EcoColors.error),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: EcoText.body.copyWith(fontSize: 14, color: const Color(0xFF7A2A2A)))),
          ],
        ),
      ),
    );
  }
}
