import 'package:flutter/material.dart';
import '../config/theme_config.dart';

class SidebarItem {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;
  final List<SidebarItem>? children;

  SidebarItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isActive = false,
    this.children,
  });
}

class AppSidebar extends StatefulWidget {
  final List<SidebarItem> items;
  final VoidCallback? onClose;

  const AppSidebar({
    super.key,
    required this.items,
    this.onClose,
  });

  @override
  State<AppSidebar> createState() => _AppSidebarState();
}

class _AppSidebarState extends State<AppSidebar> {
  late List<bool> _expandedStates;

  @override
  void initState() {
    super.initState();
    _expandedStates = List<bool>.filled(widget.items.length, false);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: ThemeConfig.primaryColor,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Header
            DrawerHeader(
              decoration: BoxDecoration(
                color: ThemeConfig.primaryDark,
                border: Border(
                  bottom: BorderSide(
                    color: ThemeConfig.primaryLight,
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: ThemeConfig.secondaryColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.psychology,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Mental Health App',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            // Menu Items
            ...List.generate(
              widget.items.length,
              (index) => _buildSidebarItem(
                item: widget.items[index],
                index: index,
              ),
            ),
            const Spacer(),
            // Footer
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ThemeConfig.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Version 1.0.0',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '© 2025 All rights reserved',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarItem({
    required SidebarItem item,
    required int index,
  }) {
    final hasChildren = item.children != null && item.children!.isNotEmpty;
    final isExpanded = _expandedStates[index];

    return Column(
      children: [
        ListTile(
          leading: Icon(
            item.icon,
            color: item.isActive ? ThemeConfig.secondaryColor : Colors.white70,
          ),
          title: Text(
            item.label,
            style: TextStyle(
              color: item.isActive ? ThemeConfig.secondaryColor : Colors.white70,
              fontWeight: item.isActive ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
          trailing: hasChildren
              ? Icon(
                  isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: Colors.white70,
                )
              : null,
          onTap: hasChildren
              ? () => setState(() => _expandedStates[index] = !isExpanded)
              : item.onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          selectedTileColor: ThemeConfig.primaryLight,
          selected: item.isActive,
        ),
        // Nested items
        if (hasChildren && isExpanded)
          ...item.children!.map((child) => Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: ListTile(
              leading: Icon(
                child.icon,
                color: child.isActive ? ThemeConfig.secondaryColor : Colors.white60,
                size: 18,
              ),
              title: Text(
                child.label,
                style: TextStyle(
                  color: child.isActive ? ThemeConfig.secondaryColor : Colors.white60,
                  fontWeight: child.isActive ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 14,
                ),
              ),
              onTap: child.onTap,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          )),
      ],
    );
  }
}
