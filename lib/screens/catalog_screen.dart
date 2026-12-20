import 'package:flutter/material.dart';

import '../models/catalog_item.dart';
import '../widgets/theme_toggle_button.dart';

// Screen 2: Catalog (from A1, restyled with theme values only)
// The same data is shown as a list or as a grid.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  // false = show the list, true = show the grid
  bool showGrid = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalog'),
        actions: [
          // button to switch between the list and the grid
          IconButton(
            tooltip: showGrid ? 'Show as list' : 'Show as grid',
            icon: Icon(showGrid ? Icons.list : Icons.grid_view),
            onPressed: () {
              setState(() {
                showGrid = !showGrid;
              });
            },
          ),
          const ThemeToggleButton(),
        ],
      ),
      body: SafeArea(child: showGrid ? buildGrid() : buildList()),
    );
  }

  // View 1: ListView.builder with a Card and a ListTile for each item
  Widget buildList() {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: catalogItems.length,
      itemBuilder: (context, index) {
        final CatalogItem item = catalogItems[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              child: Icon(item.icon),
            ),
            title: Text(item.name, style: text.titleMedium),
            subtitle: Text(
              item.category,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            trailing: Text(
              '${item.price.toStringAsFixed(0)} SAR',
              style: text.titleSmall?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  // View 2: the same data in a GridView
  Widget buildGrid() {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    // GridView.extent puts more columns when the window is wider
    return GridView.extent(
      maxCrossAxisExtent: 200,
      padding: const EdgeInsets.all(8),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: catalogItems.map((item) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, size: 40, color: colors.primary),
                const SizedBox(height: 8),
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${item.price.toStringAsFixed(0)} SAR',
                  style: text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
