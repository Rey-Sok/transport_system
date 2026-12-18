import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../controllers/home_controller.dart';
import '../controllers/home_search_validator.dart';
import '../models/home_location.dart';
import '../widgets/home_location_picker.dart';
import '../widgets/home_search_card.dart';
import 'home_search_results_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeController _controller;
  DateTime _departDate = DateUtils.dateOnly(DateTime.now());
  HomeLocation? _selectedOrigin;
  HomeLocation? _selectedDestination;
  HomeSearchValidationError? _validationError;

  @override
  void initState() {
    super.initState();
    _controller = HomeController()..addListener(_onControllerChanged);
    _controller.loadLocations();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickLocation({required bool isOrigin}) async {
    final selected = await showModalBottomSheet<HomeLocation>(
      context: context,
      backgroundColor: AppColors.surfaceColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: HomeLocationPicker(
                title: isOrigin ? 'Select origin' : 'Select destination',
                state: _controller.state,
                onSelected: (location) => Navigator.pop(sheetContext, location),
                onRetry: _controller.retryLocations,
              ),
            );
          },
        );
      },
    );

    if (selected == null || !mounted) return;
    setState(() {
      if (isOrigin) {
        _selectedOrigin = selected;
      } else {
        _selectedDestination = selected;
      }
      _validationError = null;
    });
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _departDate,
      firstDate: today,
      lastDate: DateUtils.addMonthsToMonthDate(today, 24),
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryColor,
              onPrimary: AppColors.textOnPrimary,
              surface: AppColors.surfaceColor,
              onSurface: AppColors.textColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null || !mounted) return;
    setState(() {
      _departDate = DateUtils.dateOnly(picked);
      _validationError = null;
    });
  }

  Future<void> _search() async {
    final validationError = HomeSearchValidator.validate(
      originId: _selectedOrigin?.locationId,
      destinationId: _selectedDestination?.locationId,
      departureDate: _departDate,
    );

    if (validationError != null) {
      setState(() => _validationError = validationError);
      return;
    }

    setState(() => _validationError = null);
    final origin = _selectedOrigin!;
    final destination = _selectedDestination!;
    final success = await _controller.searchTrips(
      originId: origin.locationId,
      destinationId: destination.locationId,
      departureDate: _departDate,
    );

    if (!mounted || !success) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HomeSearchResultsPage(
          trips: _controller.state.trips,
          originLabel: origin.displayName,
          destinationLabel: destination.displayName,
          departureDate: _departDate,
        ),
      ),
    );
  }

  String? get _errorMessage {
    final validationError = _validationError;
    if (validationError != null) {
      return switch (validationError) {
        HomeSearchValidationError.originRequired =>
          'Please select an origin.',
        HomeSearchValidationError.destinationRequired =>
          'Please select a destination.',
        HomeSearchValidationError.sameLocation =>
          'Origin and destination must be different.',
        HomeSearchValidationError.departureDateRequired =>
          'Please select a departure date.',
      };
    }
    if (_controller.state.searchStatus == HomeLoadStatus.error) {
      return _controller.state.searchError;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = _controller.state;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.peddingY,
            vertical: AppSizes.peddingX,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              HomeSearchCard(
                origin: _selectedOrigin,
                destination: _selectedDestination,
                departureDate: _departDate,
                isSearching: state.searchStatus == HomeLoadStatus.loading,
                errorMessage: _errorMessage,
                onOriginTap: () => _pickLocation(isOrigin: true),
                onDestinationTap: () => _pickLocation(isOrigin: false),
                onDateTap: _pickDate,
                onSearch: _search,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Row(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.surfaceColor,
          child: Icon(Icons.person, color: AppColors.textSecondary),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: AppSizes.fontLG,
                ),
              ),
              Text(
                'Where would you like to go today?',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: AppSizes.fontMD,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 48, height: 48),
      ],
    );
  }
}
