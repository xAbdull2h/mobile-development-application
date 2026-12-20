import 'package:flutter/material.dart';

// The class for one item in the catalog (from A1)
class CatalogItem {
  final String name;
  final String category;
  final double price;
  final IconData icon;

  const CatalogItem({
    required this.name,
    required this.category,
    required this.price,
    required this.icon,
  });
}

// The data for the catalog screen (10 items)
const List<CatalogItem> catalogItems = [
  CatalogItem(
    name: 'Laptop',
    category: 'Computers',
    price: 3500,
    icon: Icons.laptop,
  ),
  CatalogItem(
    name: 'Smartphone',
    category: 'Phones',
    price: 2800,
    icon: Icons.smartphone,
  ),
  CatalogItem(
    name: 'Headphones',
    category: 'Audio',
    price: 350,
    icon: Icons.headphones,
  ),
  CatalogItem(
    name: 'Keyboard',
    category: 'Accessories',
    price: 180,
    icon: Icons.keyboard,
  ),
  CatalogItem(
    name: 'Mouse',
    category: 'Accessories',
    price: 90,
    icon: Icons.mouse,
  ),
  CatalogItem(
    name: 'Monitor',
    category: 'Computers',
    price: 1200,
    icon: Icons.monitor,
  ),
  CatalogItem(
    name: 'Smart Watch',
    category: 'Wearables',
    price: 950,
    icon: Icons.watch,
  ),
  CatalogItem(
    name: 'Tablet',
    category: 'Computers',
    price: 1900,
    icon: Icons.tablet,
  ),
  CatalogItem(
    name: 'Camera',
    category: 'Photography',
    price: 2400,
    icon: Icons.camera_alt,
  ),
  CatalogItem(
    name: 'Printer',
    category: 'Office',
    price: 600,
    icon: Icons.print,
  ),
];
