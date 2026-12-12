// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

/// Centralized icon references.
/// Use these constants instead of referencing Icons.xyz directly,
/// so icons can be swapped globally in one place.
class AppIcons {
  AppIcons._();

  // ── Toast & Alert Messages ────────────────────────────
  static const IconData check = Icons.check_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData lightbulb = Icons.lightbulb_outline_rounded;
  static const IconData priorityHigh = Icons.priority_high_rounded;

  // ── Bottom Navigation Bar ─────────────────────────────
  static const IconData homeActive = Icons.home_rounded;
  static const IconData homeInactive = Icons.home_outlined;
  static const IconData categoryActive = Icons.grid_view_rounded;
  static const IconData categoryInactive = Icons.grid_view_outlined;
  static const IconData orderActive = Icons.receipt_long_rounded;
  static const IconData orderInactive = Icons.receipt_long_outlined;
  static const IconData cartActive = Icons.shopping_cart_rounded;
  static const IconData cartInactive = Icons.shopping_cart_outlined;
  static const IconData profileActive = Icons.person_rounded;
  static const IconData profileInactive = Icons.person_outline_rounded;

  // ── Common UI ─────────────────────────────────────────
  static const IconData search = Icons.search_rounded;
  static const IconData chevronRight = Icons.chevron_right_rounded;
  static const IconData store = Icons.storefront_rounded;
  static const IconData addShoppingCart = Icons.add_shopping_cart_rounded;
}
