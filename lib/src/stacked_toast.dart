import 'dart:async';

import 'package:flutter/material.dart';

import 'models/stacked_toast_item.dart';
import 'models/stacked_toast_style.dart';
import 'stacked_toast_card.dart';

/// Displays toast notifications via the [Overlay], without requiring a
/// dedicated widget in the tree.
///
/// Requires a [BuildContext] that is a descendant of [MaterialApp] (or any
/// widget that provides an [Overlay]).
///
/// ```dart
/// StackedToast.show(
///   context,
///   StackedToastItem(id: '1', title: 'Salvo', message: 'Suas alterações foram salvas.'),
/// );
/// ```
class StackedToast {
  StackedToast._();

  static final _StackedToastManager _manager = _StackedToastManager._();

  /// Shows a toast notification above all other content.
  ///
  /// The [style] and [animationDuration] passed on the first call that creates
  /// the overlay session are used for all toasts in that session. Subsequent
  /// calls with different values take effect on the next session (after all
  /// toasts have been dismissed).
  static void show(
    BuildContext context,
    StackedToastItem item, {
    StackedToastStyle style = const StackedToastStyle(),
    Duration animationDuration = const Duration(milliseconds: 500),
  }) {
    _manager._show(
      Overlay.of(context),
      item,
      style: style,
      animationDuration: animationDuration,
    );
  }

  /// Dismisses the toast with the given [id], if currently visible.
  static void dismiss(String id) => _manager._dismiss(id);

  /// Dismisses all currently visible toasts.
  static void dismissAll() => _manager._dismissAll();
}

// ---------------------------------------------------------------------------
// Internal: manager
// ---------------------------------------------------------------------------

class _StackedToastManager {
  _StackedToastManager._();

  _StackedToastOverlayState? _widgetState;
  OverlayEntry? _entry;

  // Toasts queued before the overlay widget has mounted.
  final List<StackedToastItem> _pending = [];

  void _attach(_StackedToastOverlayState state) {
    _widgetState = state;
    for (final item in _pending) {
      state.addToast(item);
    }
    _pending.clear();
  }

  void _detach() => _widgetState = null;

  void _show(
    OverlayState overlay,
    StackedToastItem item, {
    required StackedToastStyle style,
    required Duration animationDuration,
  }) {
    if (_entry == null) {
      _entry = OverlayEntry(
        builder: (_) => _StackedToastOverlay(
          manager: this,
          style: style,
          animationDuration: animationDuration,
        ),
      );
      overlay.insert(_entry!);
    }

    if (_widgetState != null) {
      _widgetState!.addToast(item);
    } else {
      // Widget not yet mounted — queue and flush in _attach().
      _pending.add(item);
    }
  }

  void _dismiss(String id) => _widgetState?.removeToast(id);

  void _dismissAll() => _widgetState?.removeAll();

  void _onEmpty() {
    _entry?.remove();
    _entry = null;
    _pending.clear();
  }
}

// ---------------------------------------------------------------------------
// Internal: overlay widget
// ---------------------------------------------------------------------------

class _StackedToastOverlay extends StatefulWidget {
  const _StackedToastOverlay({
    required this.manager,
    required this.style,
    required this.animationDuration,
  });

  final _StackedToastManager manager;
  final StackedToastStyle style;
  final Duration animationDuration;

  @override
  State<_StackedToastOverlay> createState() => _StackedToastOverlayState();
}

class _StackedToastOverlayState extends State<_StackedToastOverlay> {
  final List<StackedToastItem> _activeToasts = [];
  final Set<String> _exitingToastIds = {};
  final Map<String, Timer> _toastTimers = {};

  @override
  void initState() {
    super.initState();
    widget.manager._attach(this);
  }

  @override
  void dispose() {
    widget.manager._detach();
    for (final timer in _toastTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  void addToast(StackedToastItem item) {
    if (!mounted) return;
    setState(() {
      _activeToasts.insert(0, item);
    });
    _toastTimers[item.id] = Timer(item.duration, () => removeToast(item.id));
  }

  void removeToast(String id) {
    if (!mounted || _exitingToastIds.contains(id)) return;
    setState(() {
      _exitingToastIds.add(id);
    });
    Future.delayed(widget.animationDuration, () {
      if (!mounted) return;
      setState(() {
        _activeToasts.removeWhere((t) => t.id == id);
        _exitingToastIds.remove(id);
        _toastTimers.remove(id)?.cancel();
      });
      if (_activeToasts.isEmpty) {
        widget.manager._onEmpty();
      }
    });
  }

  void removeAll() {
    for (final toast in List.of(_activeToasts)) {
      removeToast(toast.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top + widget.style.topMargin;

    return Stack(
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      children: _activeToasts
          .asMap()
          .entries
          .map((entry) {
            final index = entry.key;
            final toast = entry.value;
            final isExiting = _exitingToastIds.contains(toast.id);

            if (index > widget.style.maxStackedItems && !isExiting) {
              return SizedBox.shrink(key: ValueKey('hidden_${toast.id}'));
            }

            return StackedToastAnimatedCard(
              key: ValueKey(toast.id),
              toast: toast,
              index: index,
              isExiting: isExiting,
              style: widget.style,
              duration: widget.animationDuration,
              topPadding: topPadding,
              onClose: () => removeToast(toast.id),
            );
          })
          .toList()
          .reversed
          .toList(),
    );
  }
}
