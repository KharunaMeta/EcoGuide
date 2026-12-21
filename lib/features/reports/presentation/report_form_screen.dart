import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/dependencies.dart';
import '../../../app/router.dart';
import '../../../core/network/connectivity_cubit.dart';
import '../../../core/permissions/permission_service.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_states.dart';
import '../../../core/widgets/eco_text_field.dart';
import '../cubit/reports_cubit.dart';
import '../data/report_models.dart';
import '../data/report_repository.dart';

class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({super.key, this.initialCategory});

  /// ReportCategory.apiValue passed from the intro screen.
  final String? initialCategory;

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _locationText = TextEditingController();

  late ReportCategory _category = ReportCategory.fromApi(widget.initialCategory);
  String? _imagePath;
  String? _imageError;
  double? _lat;
  double? _lng;
  bool _locating = false;
  String? _locationMessage;
  bool _submittedOnce = false;

  bool get _photoRequired =>
      _category == ReportCategory.illegalDumping || _category == ReportCategory.overflowingBin;

  @override
  void initState() {
    super.initState();
    context.read<ReportsCubit>().clearSubmitError();
  }

  @override
  void dispose() {
    _description.dispose();
    _locationText.dispose();
    super.dispose();
  }

  Future<void> _pickImage({required bool camera}) async {
    final images = context.read<AppDependencies>().images;
    try {
      final path = camera ? await images.capture() : await images.pickFromGallery();
      if (path == null) return;
      final problem = ImageService.validate(path);
      setState(() {
        _imagePath = problem == null ? path : null;
        _imageError = problem;
      });
    } on PermissionDeniedException catch (e) {
      setState(() => _imageError = e.message);
    } on AppException catch (e) {
      setState(() => _imageError = e.message);
    }
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _locating = true;
      _locationMessage = null;
    });
    final result = await context.read<AppDependencies>().location.currentPosition();
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (result.isSuccess) {
        _lat = result.latitude;
        _lng = result.longitude;
        if (_locationText.text.trim().isEmpty) _locationText.text = 'Current location (GPS)';
      } else {
        _locationMessage = result.message;
      }
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _submittedOnce = true);
    final formOk = _formKey.currentState!.validate();
    final photoOk = !_photoRequired || _imagePath != null;
    if (!photoOk && _imageError == null) {
      setState(() => _imageError = 'A photo is needed for this type of report. Take one or choose from your gallery.');
    }
    if (!formOk || !photoOk) return;

    final cubit = context.read<ReportsCubit>();
    final created = await cubit.submit(NewReport(
      category: _category,
      description: _description.text.trim(),
      locationDescription: _locationText.text.trim(),
      imagePath: _imagePath ?? '',
      latitude: _lat,
      longitude: _lng,
    ));
    if (created != null && mounted) {
      context.pushReplacement(Routes.reportConfirmation(created.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final online = context.watch<ConnectivityCubit>().state;
    return Scaffold(
      appBar: const EcoAppBar(title: 'New report'),
      body: SafeArea(
        child: BlocBuilder<ReportsCubit, ReportsState>(
          builder: (context, state) {
            final busy = state.isSubmitting;
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, EcoSpacing.xl),
              child: Form(
                key: _formKey,
                autovalidateMode: _submittedOnce ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!online) ...[
                      const EcoOfflineBanner(message: "You're offline. Reports need an internet connection, so you can fill this in but not send it yet."),
                      const SizedBox(height: 12),
                    ],
                    if (state.submitError != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: EcoColors.errorTint, borderRadius: BorderRadius.circular(EcoRadius.chip)),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.error_outline_rounded, color: EcoColors.error, size: 20),
                            const SizedBox(width: 10),
                            Expanded(child: Text(state.submitError!, style: EcoText.body.copyWith(fontSize: 14, color: const Color(0xFF7A2A2A)))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    _SectionLabel('1. Type of report', required: true),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in ReportCategory.values)
                          EcoFilterChip(
                            label: c.label,
                            icon: c.icon,
                            selected: _category == c,
                            onSelected: busy ? () {} : () => setState(() => _category = c),
                          ),
                      ],
                    ),
                    const SizedBox(height: EcoSpacing.l),
                    _SectionLabel(_photoRequired ? '2. Photo' : '2. Photo (optional)', required: _photoRequired),
                    const SizedBox(height: 10),
                    EcoImageUpload(
                      imagePath: _imagePath,
                      errorText: _imageError,
                      onCamera: busy ? () {} : () => _pickImage(camera: true),
                      onGallery: busy ? () {} : () => _pickImage(camera: false),
                      onRemove: () => setState(() {
                        _imagePath = null;
                        _imageError = null;
                      }),
                    ),
                    const SizedBox(height: EcoSpacing.l),
                    _SectionLabel('3. Details', required: true),
                    const SizedBox(height: 10),
                    EcoTextField(
                      label: 'What did you see?',
                      controller: _description,
                      hint: 'Describe the issue so a reviewer can understand it.',
                      minLines: 3,
                      maxLines: 5,
                      maxLength: 500,
                      requiredMark: true,
                      textCapitalization: TextCapitalization.sentences,
                      validator: Validators.minLength(10, field: 'Description'),
                      enabled: !busy,
                    ),
                    const SizedBox(height: EcoSpacing.l),
                    _SectionLabel('4. Location', required: true),
                    const SizedBox(height: 10),
                    EcoOutlinedButton(
                      label: _lat == null ? 'Use my current location' : 'Update my location',
                      icon: _lat == null ? Icons.my_location_rounded : Icons.check_circle_rounded,
                      onPressed: (_locating || busy) ? null : _useCurrentLocation,
                    ),
                    if (_locating)
                      const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
                    if (_lat != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, size: 18, color: EcoColors.success),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Location captured (${_lat!.toStringAsFixed(4)}, ${_lng!.toStringAsFixed(4)}). Please confirm the description below.',
                                style: EcoText.caption.copyWith(color: EcoColors.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_locationMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('$_locationMessage Describe the place below instead.',
                            style: EcoText.caption.copyWith(color: EcoColors.error)),
                      ),
                    const SizedBox(height: 12),
                    EcoTextField(
                      label: 'Where is it? (street, landmark)',
                      controller: _locationText,
                      hint: 'e.g. Behind the market, near the drain',
                      prefixIcon: Icons.place_outlined,
                      requiredMark: true,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (v) => Validators.required(v, field: 'Location'),
                      enabled: !busy,
                    ),
                    const SizedBox(height: EcoSpacing.l),
                    EcoCard(
                      color: EcoColors.cream,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline_rounded, size: 18, color: EcoColors.textSecondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Your report is reviewed by EcoGuide administrators. Fields marked * are required.',
                              style: EcoText.caption,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: EcoSpacing.m),
                    EcoButton(
                      label: 'Submit report',
                      icon: Icons.send_rounded,
                      isLoading: busy,
                      onPressed: online ? _submit : null,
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {this.required = false});
  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: text,
        style: EcoText.section,
        children: [if (required) const TextSpan(text: ' *', style: TextStyle(color: EcoColors.error))],
      ),
    );
  }
}
