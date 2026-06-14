import 'package:flutter/material.dart';

import '../../../../services/player/player_state.dart';

class PlayerControls extends StatelessWidget {
  const PlayerControls({
    required this.playerState,
    required this.onPrevious,
    required this.onNext,
    required this.onFavoriteToggle,
    required this.isFavorite,
    super.key,
  });

  final PlayerState playerState;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onFavoriteToggle;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withOpacity(0.8),
            Colors.transparent,
          ],
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + 16,
        left: 16,
        right: 16,
        top: 32,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ControlButton(
            icon: Icons.skip_previous,
            onPressed: onPrevious,
            tooltip: 'Previous Channel',
          ),
          _ControlButton(
            icon: isFavorite ? Icons.favorite : Icons.favorite_border,
            onPressed: onFavoriteToggle,
            tooltip: isFavorite ? 'Remove Favorite' : 'Add Favorite',
            color: isFavorite ? Colors.red : Colors.white,
          ),
          _ControlButton(
            icon: Icons.skip_next,
            onPressed: onNext,
            tooltip: 'Next Channel',
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.color = Colors.white,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: color, size: 32),
          ),
        ),
      ),
    );
  }
}
