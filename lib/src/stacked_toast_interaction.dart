import 'dart:async';

import 'package:flutter/material.dart';

import 'models/stacked_toast_item.dart';
import 'models/stacked_toast_style.dart';
import 'stacked_toast_card.dart';

/// A premium, interactive toast stack that appears from the top and stacks
/// multiple notifications with a card-stack effect.
class StackedToastInteraction extends StatefulWidget {
  /// Creates a [StackedToastInteraction].
  const StackedToastInteraction({super.key, this.controller, this.style = const StackedToastStyle(), this.animationDuration = const Duration(seconds: 3)});

  /// Localized controller to trigger toasts.
  final StackedToastController? controller;

  /// Optional style configuration for the whole stack.
  final StackedToastStyle style;

  /// Duration for individual toast entry/exit animations.
  final Duration animationDuration;

  @override
  State<StackedToastInteraction> createState() => _StackedToastInteractionState();
}

class _StackedToastInteractionState extends State<StackedToastInteraction> {
  final List<StackedToastItem> _activeToasts = [];
  final Set<String> _exitingToastIds = {};
  final Map<String, Timer> _toastTimers = {};

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(this);
  }

  @override
  void dispose() {
    widget.controller?._detach();
    for (var timer in _toastTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  void showToast(StackedToastItem item) {
    setState(() {
      _activeToasts.insert(0, item);
    });

    _toastTimers[item.id] = Timer(item.duration, () {
      _removeToast(item.id);
    });
  }

  void _removeToast(String id) {
    if (!mounted || _exitingToastIds.contains(id)) return;

    setState(() {
      _exitingToastIds.add(id);
    });

    Future.delayed(widget.animationDuration, () {
      if (!mounted) return;
      setState(() {
        _activeToasts.removeWhere((toast) => toast.id == id);
        _exitingToastIds.remove(id);
        _toastTimers.remove(id)?.cancel();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top + widget.style.topMargin;

    return Stack(
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      children: [
        ..._activeToasts
            .asMap()
            .entries
            .map((entry) {
              final index = entry.key;
              final toast = entry.value;
              final isExiting = _exitingToastIds.contains(toast.id);

              if (index > widget.style.maxStackedItems && !isExiting) {
                return const SizedBox.shrink();
              }

              return StackedToastAnimatedCard(
                key: ValueKey(toast.id),
                toast: toast,
                index: index,
                isExiting: isExiting,
                style: widget.style,
                duration: widget.animationDuration,
                topPadding: topPadding,
                onClose: () => _removeToast(toast.id),
              );
            })
            .toList()
            .reversed,
      ],
    );
  }
}

/// Controller used to programmatically show toasts in a [StackedToastInteraction].
class StackedToastController {
  _StackedToastInteractionState? _state;
  void _attach(_StackedToastInteractionState state) => _state = state;
  void _detach() => _state = null;

  /// Shows a new toast in the stack.
  void show(StackedToastItem toast) => _state?.showToast(toast);
}
