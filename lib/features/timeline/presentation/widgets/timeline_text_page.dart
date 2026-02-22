import 'package:flutter/material.dart';
import 'package:memory/features/timeline/domain/timeline_page_data.dart';

class TimelineTextPage extends StatelessWidget {
  const TimelineTextPage({
    super.key,
    required this.pageData,
    required this.topInset,
    required this.controller,
    required this.onScrollNotification,
  });

  final TimelinePageData pageData;
  final double topInset;
  final ScrollController controller;
  final bool Function(ScrollNotification notification) onScrollNotification;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: onScrollNotification,
      child: SingleChildScrollView(
        key: Key('text_scroll_${pageData.id}'),
        controller: controller,
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, topInset + 12, 16, 28),
        child: SelectableText(
          pageData.body,
          style: const TextStyle(
            height: 1.45,
            fontSize: 15,
            color: Color(0xFFEAF2FF),
          ),
        ),
      ),
    );
  }
}
