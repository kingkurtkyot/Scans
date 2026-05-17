import 'dart:async';
import 'package:flutter/foundation.dart';

/// A global rate limiter / debouncer to prevent duplicate actions
class ActionRateLimiter {
  static final Map<String, bool> _activeOperations = {};
  static final Map<String, Timer> _debouncers = {};

  /// Prevent an asynchronous action from running concurrently with itself.
  /// Excellent for form submissions and checkouts.
  static Future<T?> preventDoubleTap<T>(
    String actionId,
    Future<T> Function() action,
  ) async {
    if (_activeOperations[actionId] == true) {
      debugPrint('RateLimiter: Prevented double-tap for $actionId');
      return null; // Already running
    }

    _activeOperations[actionId] = true;
    try {
      return await action();
    } finally {
      _activeOperations[actionId] = false;
    }
  }

  /// Debounce an action (wait until no events are received for [duration]).
  /// Excellent for search bars or text input saves.
  static void debounce(
    String actionId,
    Duration duration,
    VoidCallback action,
  ) {
    if (_debouncers.containsKey(actionId)) {
      _debouncers[actionId]!.cancel();
    }
    _debouncers[actionId] = Timer(duration, action);
  }
}
