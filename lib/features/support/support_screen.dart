import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../shared/providers/branding_provider.dart';

class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollBy(double pixels) {
    _scrollController.animateTo(
      (_scrollController.offset + pixels).clamp(
        0.0,
        _scrollController.position.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final branding = ref.watch(brandingProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      body: KeyboardListener(
        focusNode: FocusNode()..requestFocus(),
        onKeyEvent: (event) {
          if (event is! KeyDownEvent) return;
          if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
            _scrollBy(120);
          } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
            _scrollBy(-120);
          }
        },
        child: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App bar
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF1A3A6B),
            foregroundColor: Colors.white,
            leading: BackButton(
              color: Colors.white,
              onPressed: () => context.pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0D2447), Color(0xFF1A3A6B), Color(0xFF2E7DD1)],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      // Logo — rectangular with rounded corners
                      Container(
                        width: 140,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Image.asset(
                              'assets/images/imgi_1_cogent-logo.jpg',
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.live_tv,
                                size: 40,
                                color: Color(0xFF1A3A6B),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        branding.appName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Customer Support',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 13,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),

                  // Contact us section
                  _SectionLabel(label: 'Contact Us'),
                  const SizedBox(height: 12),

                  _ContactCard(
                    icon: Icons.phone_rounded,
                    color: const Color(0xFF1A7A4A),
                    label: 'Phone',
                    value: branding.supportPhone,
                    onTap: () => _launch('tel:${branding.supportPhone}'),
                    onLongPress: () => _copy(context, branding.supportPhone),
                  ),
                  const SizedBox(height: 12),

                  _ContactCard(
                    icon: Icons.email_rounded,
                    color: const Color(0xFF1A3A6B),
                    label: 'Email',
                    value: branding.supportEmail,
                    onTap: () => _launch('mailto:${branding.supportEmail}'),
                    onLongPress: () => _copy(context, branding.supportEmail),
                  ),
                  const SizedBox(height: 12),

                  _ContactCard(
                    icon: Icons.language_rounded,
                    color: const Color(0xFF7B3FA0),
                    label: 'Website',
                    value: 'cogentbroadband.net',
                    onTap: () => _launch('http://cogentbroadband.net'),
                    onLongPress: () => _copy(context, 'cogentbroadband.net'),
                  ),

                  const SizedBox(height: 28),

                  // Help section
                  _SectionLabel(label: 'Quick Help'),
                  const SizedBox(height: 12),

                  _HelpCard(
                    icon: Icons.wifi_off_rounded,
                    title: 'Channels not loading?',
                    body: 'Make sure your device is connected to the Cogent Broadband network. Pull down to refresh on the home screen.',
                  ),
                  const SizedBox(height: 12),
                  _HelpCard(
                    icon: Icons.play_circle_outline_rounded,
                    title: 'Stream not playing?',
                    body: 'Try switching to another channel and coming back. If the issue persists, contact support.',
                  ),
                  const SizedBox(height: 12),
                  _HelpCard(
                    icon: Icons.update_rounded,
                    title: 'Missing channels?',
                    body: 'Tap the refresh icon on the home screen to fetch the latest channel list from our servers.',
                  ),

                  const SizedBox(height: 28),

                  // App info section
                  _SectionLabel(label: 'App Info'),
                  const SizedBox(height: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF1A3A6B).withValues(alpha: 0.08),
                      ),
                    ),
                    child: Column(
                      children: [
                        _InfoRow(label: 'App Name', value: branding.appName),
                        _Divider(),
                        _InfoRow(label: 'Provider', value: 'Cogent Broadband'),
                        _Divider(),
                        _InfoRow(label: 'Version', value: '1.0.0'),
                        _Divider(),
                        _InfoRow(label: 'Support Hours', value: 'Sat–Thu, 9am–9pm'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                  const _AgiloBadge(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
        ), // CustomScrollView
        ), // KeyboardListener
    );
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  void _copy(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied: $text'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1A3A6B),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: const Color(0xFF1A3A6B),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1A3A6B),
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.onTap,
    required this.onLongPress,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0D1B2A),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded,
                    size: 14, color: color.withValues(alpha: 0.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF1A3A6B).withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF1A3A6B).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF1A3A6B), size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0D1B2A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0D1B2A),
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: const Color(0xFF1A3A6B).withValues(alpha: 0.07),
    );
  }
}

class _AgiloBadge extends StatelessWidget {
  const _AgiloBadge();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Thin divider line with label
        Row(
          children: [
            Expanded(
              child: Divider(
                color: const Color(0xFF1A3A6B).withValues(alpha: 0.12),
                thickness: 1,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'DEVELOPED BY',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1A3A6B).withValues(alpha: 0.35),
                  letterSpacing: 1.5,
                ),
              ),
            ),
            Expanded(
              child: Divider(
                color: const Color(0xFF1A3A6B).withValues(alpha: 0.12),
                thickness: 1,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Agilo IT card
        GestureDetector(
          onTap: () async {
            final uri = Uri.parse('https://agiloit.com');
            if (await canLaunchUrl(uri)) launchUrl(uri);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon badge
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A3A6B), Color(0xFF2E7DD1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.code_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),

              // Name + URL
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Agilo IT',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0D1B2A),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Row(
                    children: [
                      const Icon(
                        Icons.link_rounded,
                        size: 12,
                        color: Color(0xFF2E7DD1),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'agiloit.com',
                        style: TextStyle(
                          fontSize: 12,
                          color: const Color(0xFF2E7DD1).withValues(alpha: 0.85),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(width: 8),
              Icon(
                Icons.open_in_new_rounded,
                size: 14,
                color: const Color(0xFF1A3A6B).withValues(alpha: 0.3),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Copyright line
        Text(
          '© 2025 Cogent Broadband · All rights reserved',
          style: TextStyle(
            fontSize: 11,
            color: const Color(0xFF1A3A6B).withValues(alpha: 0.35),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
