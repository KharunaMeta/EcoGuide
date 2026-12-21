import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/data_result.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_states.dart';
import '../../../core/widgets/eco_text_field.dart';
import '../../settings/cubit/settings_cubit.dart';
import '../cubit/reminders_cubit.dart';
import '../data/reminder_models.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  Future<void> _addReminder(BuildContext context) async {
    final result = await showModalBottomSheet<(String, DateTime)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AddReminderSheet(),
    );
    if (result != null && context.mounted) {
      await context.read<RemindersCubit>().addPersonal(result.$1, result.$2);
      if (context.mounted) EcoToast.show(context, 'Reminder added.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const EcoAppBar(title: 'Collection reminders'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addReminder(context),
        backgroundColor: EcoColors.forest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_alarm_rounded),
        label: Text('Add reminder', style: EcoText.button.copyWith(color: Colors.white)),
      ),
      body: SafeArea(
        child: BlocBuilder<RemindersCubit, RemindersState>(
          builder: (context, state) {
            final cubit = context.read<RemindersCubit>();
            if (state.status == ViewStatus.initial || state.status == ViewStatus.loading) {
              return const EcoLoadingState();
            }
            if (state.status == ViewStatus.error) {
              return EcoErrorState(message: state.errorMessage ?? 'We could not load reminders.', onRetry: cubit.load);
            }

            final upcoming = state.upcoming;
            // Group by calendar day.
            final days = <DateTime, List<CollectionReminder>>{};
            for (final r in upcoming) {
              days.putIfAbsent(EcoFormat.dayOnly(r.scheduledDateTime), () => []).add(r);
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, 96),
              children: [
                const EcoDemoNotice(
                  message:
                      'Sample schedules are for demonstration only and are not official collection dates. Add a personal reminder for dates you know.',
                ),
                const SizedBox(height: EcoSpacing.m),
                const EcoSectionHeader(title: 'Upcoming'),
                const SizedBox(height: 8),
                if (upcoming.isEmpty)
                  EcoCard(
                    child: EcoInlineEmpty(
                      message: 'No upcoming reminders. Add a personal reminder to get a nudge before collection day.',
                      actionLabel: 'Add reminder',
                      onAction: () => _addReminder(context),
                    ),
                  )
                else
                  for (final entry in days.entries) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      child: Text(EcoFormat.dayLabel(entry.key),
                          style: EcoText.label.copyWith(color: EcoColors.textSecondary, fontSize: 13.5)),
                    ),
                    for (final r in entry.value)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: EcoReminderCard(
                          reminder: r,
                          onToggle: (v) => cubit.setEnabled(r.id, v),
                          onDelete: r.source == ReminderSource.personal ? () => cubit.remove(r.id) : null,
                        ),
                      ),
                  ],
                const SizedBox(height: EcoSpacing.l),
                const EcoSectionHeader(title: 'Notification preferences'),
                const SizedBox(height: 8),
                BlocBuilder<SettingsCubit, SettingsState>(
                  builder: (context, s) {
                    final settings = context.read<SettingsCubit>();
                    return EcoCard(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Column(
                        children: [
                          SwitchListTile(
                            value: s.collectionReminders,
                            activeColor: EcoColors.forest,
                            title: Text('Collection reminders', style: EcoText.cardTitle),
                            subtitle: Text('Alerts before collection days', style: EcoText.caption),
                            onChanged: settings.setCollectionReminders,
                          ),
                          const Divider(),
                          SwitchListTile(
                            value: s.reportUpdates,
                            activeColor: EcoColors.forest,
                            title: Text('Report updates', style: EcoText.cardTitle),
                            subtitle: Text('When a report changes status', style: EcoText.caption),
                            onChanged: settings.setReportUpdates,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AddReminderSheet extends StatefulWidget {
  const _AddReminderSheet();

  @override
  State<_AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<_AddReminderSheet> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  DateTime get _when => DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(now) ? now : _date,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (!_when.isAfter(DateTime.now())) {
      setState(() => _error = 'Choose a time in the future so the reminder can alert you.');
      return;
    }
    Navigator.of(context).pop((_title.text.trim(), _when));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, EcoSpacing.l),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Add personal reminder', style: EcoText.section),
              const SizedBox(height: EcoSpacing.m),
              EcoTextField(
                label: 'Reminder',
                controller: _title,
                hint: 'e.g. Put out recycling',
                maxLength: 60,
                requiredMark: true,
                textCapitalization: TextCapitalization.sentences,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Give your reminder a short name.' : null,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: EcoOutlinedButton(
                      label: EcoFormat.weekdayDate(_date),
                      icon: Icons.calendar_today_rounded,
                      onPressed: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: EcoOutlinedButton(
                      label: _time.format(context),
                      icon: Icons.schedule_rounded,
                      onPressed: _pickTime,
                    ),
                  ),
                ],
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_error!, style: EcoText.caption.copyWith(color: EcoColors.error)),
                ),
              const SizedBox(height: EcoSpacing.m),
              EcoButton(label: 'Save reminder', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
