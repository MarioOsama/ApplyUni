import 'package:apply_uni_app/features/contact/presentation/bloc/contact_state.dart';
import 'package:flutter/widgets.dart';

/// The text controllers, focus nodes and keys of Contact us's fields, owned
/// by the page's state so they outlive rebuilds.
class ContactFieldControls {
  /// The controllers, one per field.
  final Map<ContactField, TextEditingController> text = {
    for (final field in ContactField.values) field: TextEditingController(),
  };

  /// The focus nodes, one per field.
  final Map<ContactField, FocusNode> focus = {
    for (final field in ContactField.values)
      field: FocusNode(debugLabel: field.name),
  };

  /// Keys on the whole fields, labels included, for keeping the focused one
  /// in view above the keyboard.
  final Map<ContactField, GlobalKey> keys = {
    for (final field in ContactField.values) field: GlobalKey(),
  };

  /// Sets each controller to the value [state] holds, where they differ:
  /// the form was filled from the profile. A controller that already
  /// matches is left alone, so typing keeps its caret.
  void sync(ContactState state) {
    void set(ContactField field, String value) {
      final controller = text[field];
      if (controller != null && controller.text != value) {
        controller.text = value;
      }
    }

    set(ContactField.name, state.name.value);
    set(ContactField.phone, state.phone.value.digits);
    set(ContactField.message, state.message.value);
  }

  /// Disposes the controllers and focus nodes.
  void dispose() {
    for (final controller in text.values) {
      controller.dispose();
    }
    for (final node in focus.values) {
      node.dispose();
    }
  }
}
