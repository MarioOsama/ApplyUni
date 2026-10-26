import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

// Material overlays are drawn inline, never through showDialog,
// showModalBottomSheet or ScaffoldMessenger, so the gallery page needs no
// route or messenger and every theme value is visible at once.

/// A `SnackBar` with an action, drawn at rest.
class SnackBarSample extends StatelessWidget {
  /// Creates the sample.
  const SnackBarSample({super.key});

  @override
  Widget build(BuildContext context) {
    return SnackBar(
      content: const Text('Saved to your list'),
      action: SnackBarAction(label: 'Undo', onPressed: () {}),
      // The messenger normally drives this; a stopped animation at its end
      // draws the settled snack bar.
      animation: const AlwaysStoppedAnimation<double>(1),
    );
  }
}

/// An `AlertDialog` drawn in place.
class AlertDialogSample extends StatelessWidget {
  /// Creates the sample.
  const AlertDialogSample({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete document?'),
      content: const Text('This cannot be undone.'),
      actions: [
        TextButton(onPressed: () {}, child: const Text('Cancel')),
        TextButton(onPressed: () {}, child: const Text('Delete')),
      ],
    );
  }
}

/// A `BottomSheet` drawn in place with its drag handle.
class BottomSheetSample extends StatelessWidget {
  /// Creates the sample.
  const BottomSheetSample({super.key});

  @override
  Widget build(BuildContext context) {
    return BottomSheet(
      onClosing: () {},
      // No controller drives the sheet here, so dragging is off.
      enableDrag: false,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsetsDirectional.all(AppSpacing.s20),
        child: const Text('Sort by'),
      ),
    );
  }
}

/// `Radio`, `Switch` and `Checkbox` in their on, off and disabled looks.
class SelectionControlsSample extends StatelessWidget {
  /// Creates the sample.
  const SelectionControlsSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RadioGroup<int>(
          groupValue: 1,
          onChanged: (_) {},
          child: const Row(
            children: [
              Radio<int>(value: 1),
              Radio<int>(value: 2),
              Radio<int>(value: 3, enabled: false),
            ],
          ),
        ),
        Row(
          children: [
            Switch(value: true, onChanged: (_) {}),
            Switch(value: false, onChanged: (_) {}),
            const Switch(value: true, onChanged: null),
          ],
        ),
        Row(
          children: [
            Checkbox(value: true, onChanged: (_) {}),
            Checkbox(value: false, onChanged: (_) {}),
            const Checkbox(value: true, onChanged: null),
            const Checkbox(value: false, onChanged: null),
          ],
        ),
      ],
    );
  }
}

/// A `Scrollbar` thumb over a short scrolling list.
class ScrollbarSample extends StatefulWidget {
  /// Creates the sample.
  const ScrollbarSample({super.key});

  @override
  State<ScrollbarSample> createState() => _ScrollbarSampleState();
}

class _ScrollbarSampleState extends State<ScrollbarSample> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.photoFull,
      child: Scrollbar(
        controller: _controller,
        thumbVisibility: true,
        child: ListView(
          controller: _controller,
          children: [
            for (var i = 1; i <= _rows; i++) ListTile(title: Text('Row $i')),
          ],
        ),
      ),
    );
  }

  static const int _rows = 8;
}
