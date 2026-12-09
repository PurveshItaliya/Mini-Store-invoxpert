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
}
