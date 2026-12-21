import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_text_field.dart';
import '../cubit/auth_cubit.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().clearError();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().clearError();
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final name = _name.text.trim();
    final ok = await context.read<AuthCubit>().register(name, _email.text, _password.text);
    if (ok) {
      // Router redirects to Home once authenticated.
      EcoToast.showOn(messenger, 'Welcome to EcoGuide, ${name.split(' ').first}!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const EcoAppBar(title: ''),
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, EcoSpacing.xl),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Join EcoGuide', style: EcoText.display),
                    const SizedBox(height: EcoSpacing.s),
                    Text(
                      'Create your account to scan items, find centres and track your recycling habits.',
                      style: EcoText.bodySecondary.copyWith(fontSize: 15.5),
                    ),
                    const SizedBox(height: EcoSpacing.l),
                    if (state.errorMessage != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: EcoColors.errorTint,
                          borderRadius: BorderRadius.circular(EcoRadius.chip),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.error_outline_rounded, size: 20, color: EcoColors.error),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(state.errorMessage!,
                                  style: EcoText.body.copyWith(fontSize: 14, color: const Color(0xFF7A2A2A))),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: EcoSpacing.m),
                    ],
                    EcoTextField(
                      label: 'Full name',
                      controller: _name,
                      hint: 'e.g. Alex Tan',
                      prefixIcon: Icons.person_outline_rounded,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.name],
                      validator: Validators.fullName,
                      enabled: !state.isBusy,
                    ),
                    const SizedBox(height: EcoSpacing.m),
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
                      hint: 'At least 8 characters, with a number',
                      prefixIcon: Icons.lock_outline_rounded,
                      isPassword: true,
                      textInputAction: TextInputAction.next,
                      validator: Validators.password,
                      enabled: !state.isBusy,
                    ),
                    const SizedBox(height: EcoSpacing.m),
                    EcoTextField(
                      label: 'Confirm password',
                      controller: _confirm,
                      hint: 'Type your password again',
                      prefixIcon: Icons.lock_reset_rounded,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      validator: Validators.confirmPassword(() => _password.text),
                      onFieldSubmitted: (_) => _submit(),
                      enabled: !state.isBusy,
                    ),
                    const SizedBox(height: EcoSpacing.l),
                    EcoButton(label: 'Create account', onPressed: _submit, isLoading: state.isBusy),
                    const SizedBox(height: EcoSpacing.m),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('Already have an account?', style: EcoText.bodySecondary),
                          EcoTextButton(label: 'Log in', onPressed: state.isBusy ? null : () => context.pop()),
                        ],
                      ),
                    ),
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
