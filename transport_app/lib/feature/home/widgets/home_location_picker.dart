import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/pedding.dart';
import '../controllers/home_controller.dart';
import '../localization/home_localizations.dart';
import '../models/home_location.dart';
import 'home_state_view.dart';

class HomeLocationPicker extends StatefulWidget {
  final String title;
  final HomeState state;
  final int? selectedLocationId;
  final ValueChanged<HomeLocation> onSelected;
  final VoidCallback onRetry;
  final HomeLocalizations strings;

  const HomeLocationPicker({
    super.key,
    required this.title,
    required this.state,
    this.selectedLocationId,
    required this.onSelected,
    required this.onRetry,
    this.strings = const HomeLocalizations(Locale('km')),
  });

  @override
  State<HomeLocationPicker> createState() => _HomeLocationPickerState();
}

class _HomeLocationPickerState extends State<HomeLocationPicker> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showSearch =
        widget.state.locationsStatus == HomeLoadStatus.success &&
        widget.state.locations.isNotEmpty;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderColor,
              borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.md,
              14,
              AppSizes.md,
              10,
            ),
            child: Text(widget.title, style: AppTextStyles.heading3),
          ),
          if (showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.md,
                0,
                AppSizes.md,
                AppPadding.md,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: widget.strings.tr('search_location_hint'),
                  hintStyle: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                  filled: true,
                  fillColor: AppColors.iconBackground,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppPadding.md,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          const Divider(height: 1),
          _buildBody(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (widget.state.locationsStatus == HomeLoadStatus.loading ||
        widget.state.locationsStatus == HomeLoadStatus.initial) {
      return SizedBox(
        height: 240,
        child: HomeStateView(
          icon: Icons.location_searching,
          message: widget.strings.tr('loading_locations'),
          isLoading: true,
        ),
      );
    }

    if (widget.state.locationsStatus == HomeLoadStatus.error) {
      return SizedBox(
        height: 280,
        child: HomeStateView(
          icon: Icons.cloud_off_outlined,
          message: widget.state.locationsError ??
              widget.strings.tr('unable_load_locations'),
          actionLabel: widget.strings.tr('retry'),
          onAction: widget.onRetry,
        ),
      );
    }

    if (widget.state.locationsStatus == HomeLoadStatus.empty ||
        widget.state.locations.isEmpty) {
      return SizedBox(
        height: 280,
        child: HomeStateView(
          icon: Icons.location_off_outlined,
          message: widget.strings.tr('no_locations'),
          actionLabel: widget.strings.tr('refresh'),
          onAction: widget.onRetry,
        ),
      );
    }

    final filtered = _query.isEmpty
        ? widget.state.locations
        : widget.state.locations.where((loc) {
            final nameMatch = loc.displayName.toLowerCase().contains(_query);
            final addrMatch =
                loc.address?.toLowerCase().contains(_query) ?? false;
            return nameMatch || addrMatch;
          }).toList();

    if (filtered.isEmpty) {
      return SizedBox(
        height: 200,
        child: HomeStateView(
          icon: Icons.search_off_rounded,
          message: widget.strings.tr('no_matching_locations'),
        ),
      );
    }

    return Flexible(
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: filtered.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final location = filtered[index];
          final isSelected = location.locationId == widget.selectedLocationId;
          return ListTile(
            tileColor: isSelected ? AppColors.timerBackground : null,
            leading: Icon(
              Icons.location_on_outlined,
              color: isSelected
                  ? AppColors.primaryColor
                  : AppColors.textSecondary,
            ),
            title: Text(
              location.displayName,
              style: AppTextStyles.body.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color:
                    isSelected ? AppColors.primaryColor : AppColors.textColor,
              ),
            ),
            subtitle: location.address == null
                ? null
                : Text(
                    location.address!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
            trailing: isSelected
                ? const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.primaryColor,
                  )
                : null,
            onTap: () => widget.onSelected(location),
          );
        },
      ),
    );
  }
}
