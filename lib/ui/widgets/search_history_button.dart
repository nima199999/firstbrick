import 'package:flutter/material.dart';

class SearchHistoryList extends StatelessWidget {
  final List<String> history;
  final ValueChanged<String> onSelected;
  final bool horizontal;

  const SearchHistoryList({
    super.key,
    required this.history,
    required this.onSelected,
    this.horizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return const SizedBox.shrink();
    final items = history
        .map(
          (item) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelected(item),
            child: horizontal
                ? _HistoryChip(label: item)
                : ListTile(
                    dense: true,
                    visualDensity: const VisualDensity(vertical: -2),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 13),
                    leading: const Icon(
                      Icons.history_rounded,
                      size: 17,
                      color: Color(0xFF6C7A8D),
                    ),
                    title: _HistoryText(label: item),
                  ),
          ),
        )
        .toList();

    return Container(
      height: horizontal ? 53 : null,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFD3DDEB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x180A2342),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: horizontal
            ? SizedBox(
                height: 53,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (_, index) => items[index],
                  ),
                ),
              )
            : Column(mainAxisSize: MainAxisSize.min, children: items),
      ),
    );
  }
}

class _HistoryChip extends StatelessWidget {
  final String label;

  const _HistoryChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 190),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6FA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD3DDEB)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.history_rounded,
            size: 16,
            color: Color(0xFF6C7A8D),
          ),
          const SizedBox(width: 5),
          // Keep short labels compact while limiting long labels so they are
          // ellipsized instead of overflowing the chip.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 145),
            child: _HistoryText(label: label),
          ),
        ],
      ),
    );
  }
}

class _HistoryText extends StatelessWidget {
  final String label;

  const _HistoryText({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
      style: const TextStyle(
        color: Color(0xFF23344D),
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
