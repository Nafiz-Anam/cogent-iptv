import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ChannelLogo extends StatelessWidget {
  const ChannelLogo({
    required this.logoUrl,
    required this.channelName,
    this.size = 48,
    this.borderRadius = 8,
    super.key,
  });

  final String logoUrl;
  final String channelName;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: size,
        height: size,
        child: logoUrl.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: logoUrl,
                fit: BoxFit.contain,
                placeholder: (_, __) => _placeholder(context),
                errorWidget: (_, __, ___) => _placeholder(context),
                memCacheWidth: (size * 2).toInt(),
                memCacheHeight: (size * 2).toInt(),
              )
            : _placeholder(context),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    final initials = channelName.isNotEmpty
        ? channelName[0].toUpperCase()
        : '?';
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A3A6B), Color(0xFF2E7DD1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.4,
        ),
      ),
    );
  }
}
