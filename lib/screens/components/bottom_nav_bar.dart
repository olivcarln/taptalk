import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:news_app/utils/app_colors.dart';

class BottomNavBar extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const BottomNavBar({
    Key? key,
    required this.selectedIndex,
    required this.onItemTapped,
  }) : super(key: key);

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int hoveredIndex = -1; // simpan index yang sedang dihover

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      alignment: Alignment.bottomCenter,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🔹 HOME ICON
            IconButton(
              onPressed: () => widget.onItemTapped(0),
              icon: Icon(
                Icons.home_rounded,
                size: 30,
                color: widget.selectedIndex == 0
                    ? AppColors.secondary
                    : Colors.black45,
              ),
              hoverColor: Colors.transparent,
              splashColor: Colors.transparent,
            ),

            const SizedBox(width: 20),

            // 🔹 BOOKMARK ICON (dengan hover)
            MouseRegion(
              onEnter: (_) => setState(() => hoveredIndex = 1),
              onExit: (_) => setState(() => hoveredIndex = -1),
              child: IconButton(
                onPressed: () => widget.onItemTapped(1),
                icon: Icon(
                  Icons.bookmark_rounded,
                  size: 30,
                  color: (widget.selectedIndex == 1 || hoveredIndex == 1)
                      ? AppColors.secondary
                      : Colors.black45,
                ),
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
