import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/models/user_preference.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/services/recommendation.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';

class UserPreferencesIntroScreen extends StatefulWidget {
  final bool returnToPrevious;

  const UserPreferencesIntroScreen({super.key, this.returnToPrevious = false});

  @override
  State<UserPreferencesIntroScreen> createState() =>
      _UserPreferencesIntroScreenState();
}

class _UserPreferencesIntroScreenState
    extends State<UserPreferencesIntroScreen> {
  final RecommendationService _recommendationService = RecommendationService();

  final Set<String> _selectedCuisines = {};
  final Set<String> _selectedAmbience = {};
  final Set<String> _selectedFeatures = {};
  String _budgetTier = 'medium';
  double _maxDistance = 5;
  bool _isSaving = false;
  bool _isLoadingExisting = true;

  @override
  void initState() {
    super.initState();
    _loadExistingPreferences();
  }

  Future<void> _loadExistingPreferences() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (!mounted) return;
      setState(() {
        _isLoadingExisting = false;
      });
      return;
    }

    try {
      final existing = await _recommendationService.getUserPreference(user.uid);
      if (!mounted) return;

      if (existing != null) {
        _selectedCuisines
          ..clear()
          ..addAll(existing.preferredCuisines);
        _selectedAmbience
          ..clear()
          ..addAll(existing.preferredAmbience);
        _selectedFeatures
          ..clear()
          ..addAll(existing.favoriteFeatures);
        _budgetTier = existing.budgetTier;
        _maxDistance = existing.maxDistance;
      }
    } catch (_) {
      // Keep defaults when existing preferences cannot be loaded.
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingExisting = false;
        });
      }
    }
  }

  Future<void> _submitPreferences() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in again and try saving.')),
      );
      return;
    }

    if (_isSaving) {
      return;
    }

    if (_selectedCuisines.isEmpty || _selectedAmbience.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one cuisine and one vibe.'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final preference = UserPreference(
        userId: user.uid,
        preferredCuisines: _selectedCuisines.toList(),
        preferredAmbience: _selectedAmbience.toList(),
        budgetTier: _budgetTier,
        favoriteFeatures: _selectedFeatures.toList(),
        maxDistance: _maxDistance,
      );

      await _recommendationService.saveUserPreference(preference);

      if (!mounted) {
        return;
      }

      if (widget.returnToPrevious) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        } else {
          context.go(AppRouter.profile);
        }
      } else {
        context.go(AppRouter.home);
      }
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_mapPreferenceSaveError(error))));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _mapPreferenceSaveError(Object error) {
    final errorText = error.toString().toLowerCase();

    if (errorText.contains('permission-denied')) {
      return 'Permission denied while saving. Please sign out and sign in again.';
    }

    if (errorText.contains('unavailable') ||
        errorText.contains('network') ||
        errorText.contains('timeout')) {
      return 'Network issue while saving preferences. Please try again.';
    }

    return 'Failed to save preferences. Please try again.';
  }

  Widget _chipSection({
    required String title,
    required List<String> options,
    required Set<String> selected,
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
              onSelected: (value) {
                setState(() {
                  if (value) {
                    selected.add(option);
                  } else {
                    selected.remove(option);
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KleanColors.textWhite,
      appBar: AppBar(
        title: const Text('Your Dining Preferences'),
        backgroundColor: KleanColors.textWhite,
      ),
      body: SafeArea(
        child: _isLoadingExisting
            ? const Center(child: CircularProgressIndicator())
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
                      selected: _selectedCuisines,
                    ),
                    const SizedBox(height: KleanSpacings.l),
                    _chipSection(
                      title: 'Vibe',
                      options: UserPreference.ambienceTypes,
                      selected: _selectedAmbience,
                    ),
                    const SizedBox(height: KleanSpacings.l),
                    _chipSection(
                      title: 'Features You Care About',
                      options: UserPreference.featureOptions,
                      selected: _selectedFeatures,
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
                      selected: {_budgetTier},
                      onSelectionChanged: (value) {
                        setState(() {
                          _budgetTier = value.first;
                        });
                      },
                    ),
                    const SizedBox(height: KleanSpacings.l),
                    Text(
                      'Max distance: ${_maxDistance.round()} km',
                      style: KleanTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: KleanColors.textPrimary,
                      ),
                    ),
                    Slider(
                      value: _maxDistance,
                      min: 1,
                      max: 30,
                      divisions: 29,
                      label: '${_maxDistance.round()} km',
                      activeColor: KleanColors.primary,
                      onChanged: (value) {
                        setState(() {
                          _maxDistance = value;
                        });
                      },
                    ),
                    const SizedBox(height: KleanSpacings.m),
                    AppButton(
                      text: _isSaving ? 'Saving...' : 'Save & Continue',
                      onPressed: _isSaving ? () {} : _submitPreferences,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
