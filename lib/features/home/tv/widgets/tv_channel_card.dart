import 'package:flutter/material.dart';

import '../../../../models/channel.dart';
import '../../../../shared/widgets/channel_logo.dart';
import '../../../../shared/widgets/focusable_card.dart';

class TvChannelCard extends StatelessWidget {
  const TvChannelCard({
    required this.channel,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  final Channel channel;
  final VoidCallback onPressed;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return FocusableCard(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      borderRadius: 10,
      child: Container(
        width: 180,
        height: 120,
        color: const Color(0xFF141828),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ChannelLogo(
              logoUrl: channel.logoUrl,
              channelName: channel.displayName,
              size: 52,
              borderRadius: 6,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                channel.displayName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              channel.groupTitle,
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
