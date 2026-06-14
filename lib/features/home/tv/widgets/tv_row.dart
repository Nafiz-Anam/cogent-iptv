import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../models/channel.dart';
import 'tv_channel_card.dart';

/// A horizontally scrollable row of TV channel cards with proper DPAD focus management.
class TvRow extends StatefulWidget {
  const TvRow({
    required this.title,
    required this.channels,
    required this.onChannelSelected,
    this.isFirstRow = false,
    super.key,
  });

  final String title;
  final List<Channel> channels;
  final void Function(Channel) onChannelSelected;
  final bool isFirstRow;

  @override
  State<TvRow> createState() => _TvRowState();
}

class _TvRowState extends State<TvRow> {
  final _scrollController = ScrollController();
  final List<FocusNode> _focusNodes = [];


  @override
  void initState() {
    super.initState();
    _buildFocusNodes();
  }

  @override
  void didUpdateWidget(TvRow old) {
    super.didUpdateWidget(old);
    if (old.channels.length != widget.channels.length) {
      _disposeFocusNodes();
      _buildFocusNodes();
    }
  }

  void _buildFocusNodes() {
    _focusNodes.clear();
    for (int i = 0; i < widget.channels.length; i++) {
      final node = FocusNode(debugLabel: '${widget.title}_card_$i');
      node.addListener(() {
        if (node.hasFocus) {
          // tracks last focused index for scroll: $i
          _scrollToIndex(i);
        }
      });
      _focusNodes.add(node);
    }
  }

  void _disposeFocusNodes() {
    for (final node in _focusNodes) {
      node.dispose();
    }
  }

  void _scrollToIndex(int index) {
    const cardWidth = 180.0 + 12.0;
    final offset = (index * cardWidth - 60).clamp(0.0, double.infinity);
    _scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _disposeFocusNodes();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.channels.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(48, 16, 48, 12),
          child: Text(
            widget.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
        ),
        SizedBox(
          height: 140,
          child: ListView.separated(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 48),
            itemCount: widget.channels.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) => TvChannelCard(
              channel: widget.channels[i],
              onPressed: () => widget.onChannelSelected(widget.channels[i]),
              focusNode: _focusNodes[i],
              autofocus: widget.isFirstRow && i == 0,
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
