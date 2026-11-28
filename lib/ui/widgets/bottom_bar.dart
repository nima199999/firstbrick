import 'package:flutter/material.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/strings.dart';

class AppBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final VoidCallback onHomeLongPress;

  AppBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.onHomeLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return _buildModernBar(context);
  }

  Widget _buildModernBar(BuildContext context) {
    final destinations = <({IconData icon, String label})>[
      (icon: Icons.bar_chart_rounded, label: AppStrings.report),
      (icon: Icons.inventory_2_outlined, label: ScreenNames.wares),
      (icon: Icons.home_outlined, label: AppStrings.home),
      (icon: Icons.payments_outlined, label: AppStrings.cheques),
      (icon: Icons.handshake_outlined, label: AppStrings.suppliers),
    ];

    return Container(
      color: const Color(0xFFF2F6FB),
      padding: EdgeInsets.fromLTRB(
        12,
        6,
        12,
        8 + MediaQuery.of(context).padding.bottom,
      ),
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(38),
          boxShadow: const [
            BoxShadow(
              color: Color(0x220A2342),
              blurRadius: 14,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          children: List.generate(destinations.length, (index) {
            final destination = destinations[index];
            final selected = index == selectedIndex;
            final icon = Icon(
              destination.icon,
              size: selected ? 26 : 25,
              color: selected
                  ? Colors.white
                  : const Color(0xFF0C1B35),
            );
            final item = selected
                ? Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 5,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF27599A),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        icon,
                        Text(
                          destination.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      icon,
                      const SizedBox(height: 3),
                      Text(
                        destination.label,
                        style: const TextStyle(
                          color: Color(0xFF0C1B35),
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  );

            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onItemSelected(index),
                onLongPress: index == 2 ? onHomeLongPress : null,
                child: item,
              ),
            );
          }),
        ),
      ),
    );
  }
}
