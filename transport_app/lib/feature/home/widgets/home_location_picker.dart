import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../controllers/home_controller.dart';
import '../models/home_location.dart';
import 'home_state_view.dart';

class HomeLocationPicker extends StatelessWidget {
  final String title;
  final HomeState state;
  final ValueChanged<HomeLocation> onSelected;
  final VoidCallback onRetry;

  const HomeLocationPicker({
    super.key,
    required this.title,
    required this.state,
    required this.onSelected,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(title, style: AppTextStyles.heading3),
          ),
          const Divider(height: 1),
          _buildBody(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (state.locationsStatus == HomeLoadStatus.loading ||
        state.locationsStatus == HomeLoadStatus.initial) {
      return const SizedBox(
        height: 240,
        child: HomeStateView(
          icon: Icons.location_searching,
          message: 'Loading locations...',
          isLoading: true,
        ),
      );
    }

    if (state.locationsStatus == HomeLoadStatus.error) {
      return SizedBox(
        height: 280,
        child: HomeStateView(
          icon: Icons.cloud_off_outlined,
          message: state.locationsError ?? 'Unable to load locations.',
          actionLabel: 'Retry',
          onAction: onRetry,
        ),
      );
    }

    if (state.locationsStatus == HomeLoadStatus.empty ||
        state.locations.isEmpty) {
      return SizedBox(
        height: 280,
        child: HomeStateView(
          icon: Icons.location_off_outlined,
          message: 'No locations are available.',
          actionLabel: 'Refresh',
          onAction: onRetry,
        ),
      );
    }

    return Flexible(
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: state.locations.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final location = state.locations[index];
          return ListTile(
            leading: const Icon(
              Icons.location_on_outlined,
              color: AppColors.primaryColor,
            ),
            title: Text(location.displayName),
            subtitle: location.address == null
                ? null
                : Text(
                    location.address!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
            onTap: () => onSelected(location),
          );
        },
      ),
    );
  }
}
