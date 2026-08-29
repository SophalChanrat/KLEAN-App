import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/models/user_preference_model.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/user_preferences/viewmodels/user_preferences_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/display/async_state_view.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:provider/provider.dart';

class UserPreferencesIntroScreen extends StatelessWidget {
  final bool returnToPrevious;

  const UserPreferencesIntroScreen({super.key, this.returnToPrevious = false});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UserPreferencesViewModel()..load(),
      child: _UserPreferencesIntroView(returnToPrevious: returnToPrevious),
    );
  }
}

class _UserPreferencesIntroView extends StatelessWidget {
  final bool returnToPrevious;

  const _UserPreferencesIntroView({required this.returnToPrevious});

  Future<void> _submit(BuildContext context) async {
    final vm = context.read<UserPreferencesViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);

    final saved = await vm.save();

    if (!saved) {
      final message = vm.errorMessage;
      if (message != null) {
        messenger.showSnackBar(SnackBar(content: Text(message)));
      }
      return;
    }

    if (returnToPrevious && navigator.canPop()) {
      navigator.pop();
    } else {
      router.go(returnToPrevious ? AppRouter.profile : AppRouter.home);
    }
  }

  Widget _chipSection({
    required String title,
    required List<String> options,
    required Set<String> selected,
    required void Function(String) onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: KleanTextStyles.body.copyWith(
            fontWeight: FontWeight.w600,
            color: KleanColors.textPrimary,
          ),
        ),
        const SizedBox(height: KleanSpacings.s),
        Wrap(
          spacing: KleanSpacings.xs,
          runSpacing: KleanSpacings.xs,
          children: options.map((option) {
            final isSelected = selected.contains(option);
            return FilterChip(
              selected: isSelected,
              label: Text(option),
              selectedColor: KleanColors.primary.withAlpha(80),
              checkmarkColor: KleanColors.textPrimary,
              onSelected: (_) => onToggle(option),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UserPreferencesViewModel>();

    return Scaffold(
      backgroundColor: KleanColors.textWhite,
      appBar: AppBar(
        title: const Text('Your Dining Preferences'),
        backgroundColor: KleanColors.textWhite,
      ),
      body: SafeArea(
        child: vm.isLoading
            ? const KleanLoader()
            : SingleChildScrollView(
                padding: const EdgeInsets.all(KleanSpacings.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(KleanSpacings.m),
                      decoration: BoxDecoration(
                        color: KleanColors.primary.withAlpha(35),
                        borderRadius: BorderRadius.circular(
                          KleanSpacings.radiusLarge,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Help us personalize your recommendations',
                            style: KleanTextStyles.heading.copyWith(
                              fontSize: 24,
                            ),
                          ),
                          const SizedBox(height: KleanSpacings.s),
                          Text(
                            'Pick your favorite cuisines, vibes, budget, and must-have features.',
                            style: KleanTextStyles.label.copyWith(
                              color: KleanColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: KleanSpacings.l),
                    _chipSection(
                      title: 'Favorite Categories',
                      options: UserPreference.cuisineTypes,
                      selected: vm.selectedCuisines,
                      onToggle: (v) => vm.toggle(vm.selectedCuisines, v),
                    ),
                    const SizedBox(height: KleanSpacings.l),
                    _chipSection(
                      title: 'Vibe',
                      options: UserPreference.ambienceTypes,
                      selected: vm.selectedAmbience,
                      onToggle: (v) => vm.toggle(vm.selectedAmbience, v),
                    ),
                    const SizedBox(height: KleanSpacings.l),
                    _chipSection(
                      title: 'Features You Care About',
                      options: UserPreference.featureOptions,
                      selected: vm.selectedFeatures,
                      onToggle: (v) => vm.toggle(vm.selectedFeatures, v),
                    ),
                    const SizedBox(height: KleanSpacings.l),
                    Text(
                      'Budget',
                      style: KleanTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: KleanColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: KleanSpacings.s),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment<String>(value: 'low', label: Text('Low')),
                        ButtonSegment<String>(
                          value: 'medium',
                          label: Text('Medium'),
                        ),
                        ButtonSegment<String>(
                          value: 'high',
                          label: Text('High'),
                        ),
                      ],
                      selected: {vm.budgetTier},
                      onSelectionChanged: (value) {
                        vm.setBudgetTier(value.first);
                      },
                    ),
                    const SizedBox(height: KleanSpacings.l),
                    Text(
                      'Max distance: ${vm.maxDistance.round()} km',
                      style: KleanTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: KleanColors.textPrimary,
                      ),
                    ),
                    Slider(
                      value: vm.maxDistance,
                      min: 1,
                      max: 30,
                      divisions: 29,
                      label: '${vm.maxDistance.round()} km',
                      activeColor: KleanColors.primary,
                      onChanged: (value) {
                        vm.setMaxDistance(value);
                      },
                    ),
                    const SizedBox(height: KleanSpacings.m),
                    AppButton(
                      text: 'Save & Continue',
                      onPressed: () => _submit(context),
                      isLoading: vm.isSaving,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
