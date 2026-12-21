import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_text_field.dart';
import '../../authentication/cubit/auth_cubit.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _location;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthCubit>().state.user;
    _name = TextEditingController(text: user?.fullName ?? '');
    _email = TextEditingController(text: user?.email ?? '');
    _location = TextEditingController(text: user?.preferredLocation ?? AppConfig.defaultLocationLabel);
    context.read<AuthCubit>().clearError();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await context.read<AuthCubit>().updateProfile(
          fullName: _name.text.trim(),
          email: _email.text.trim(),
          preferredLocation: _location.text.trim(),
        );
    if (!mounted) return;
    if (ok) {
      EcoToast.showOn(messenger, 'Profile updated.');
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const EcoAppBar(title: 'Edit profile'),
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
                    Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 48,
                            backgroundColor: EcoColors.forest,
                            child: Text(state.user?.initials ?? '?', style: EcoText.display.copyWith(color: Colors.white)),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Material(
                              color: Colors.white,
                              shape: const CircleBorder(side: BorderSide(color: EcoColors.border)),
                              child: IconButton(
                                tooltip: 'Change profile photo',
                                icon: const Icon(Icons.photo_camera_outlined, size: 20),
                                onPressed: () => EcoToast.show(
                                  context,
                                  'Profile photo upload will be available once the backend supports it.',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: EcoSpacing.l),
                    if (state.errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: EcoColors.errorTint, borderRadius: BorderRadius.circular(EcoRadius.chip)),
                        child: Text(state.errorMessage!, style: EcoText.body.copyWith(fontSize: 14, color: const Color(0xFF7A2A2A))),
                      ),
                      const SizedBox(height: EcoSpacing.m),
                    ],
                    EcoTextField(
                      label: 'Full name',
                      controller: _name,
                      prefixIcon: Icons.person_outline_rounded,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: Validators.fullName,
                      enabled: !state.isBusy,
                    ),
                    const SizedBox(height: EcoSpacing.m),
                    EcoTextField(
                      label: 'Email',
                      controller: _email,
                      prefixIcon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: Validators.email,
                      enabled: !state.isBusy,
                    ),
                    const SizedBox(height: EcoSpacing.m),
                    EcoTextField(
                      label: 'Preferred location',
                      controller: _location,
                      prefixIcon: Icons.location_on_outlined,
                      textInputAction: TextInputAction.done,
                      validator: (v) => Validators.required(v, field: 'Location'),
                      onFieldSubmitted: (_) => _save(),
                      enabled: !state.isBusy,
                    ),
                    const SizedBox(height: EcoSpacing.l),
                    EcoButton(label: 'Save changes', onPressed: _save, isLoading: state.isBusy),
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
