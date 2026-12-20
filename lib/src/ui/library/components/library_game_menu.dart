import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class LibraryGameMenu extends StatelessWidget {
  const LibraryGameMenu({
    super.key,
    required this.tooltip,
    required this.onSetUp,
    required this.onRemove,
    required this.onShowGameInFiles,
    required this.onShowPrefixInFiles,
  });

  final String tooltip;
  final VoidCallback onSetUp;
  final VoidCallback onRemove;
  final VoidCallback onShowGameInFiles;

  final VoidCallback? onShowPrefixInFiles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(Icons.tune),
          onPressed: onSetUp,
          child: Text(l10n.set_up_again),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.folder_open_outlined),
          onPressed: onShowGameInFiles,
          child: Text(l10n.show_game_in_files),
        ),
        if (onShowPrefixInFiles != null)
          MenuItemButton(
            leadingIcon: const Icon(Icons.inventory_2_outlined),
            onPressed: onShowPrefixInFiles,
            child: Text(l10n.show_wine_prefix_in_files),
          ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.delete_outline),
          onPressed: onRemove,
          child: Text(l10n.remove_from_library),
        ),
      ],
      builder: (context, menuController, child) {
        return IconButton(
          tooltip: tooltip,
          icon: const Icon(Icons.more_vert),
          onPressed: () {
            if (menuController.isOpen) {
              menuController.close();

              return;
            }

            menuController.open();
          },
        );
      },
    );
  }
}
