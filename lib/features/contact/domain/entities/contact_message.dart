import 'package:equatable/equatable.dart';

/// What a student or guest writes on Contact us (spec 009, US7): a name, a
/// phone number in E.164 form and a message.
///
/// It is sent once and never kept (spec Key Entities). The values are
/// personal data, so nothing prints them (FR-062).
class ContactMessage extends Equatable {
  /// Creates a [ContactMessage]. The texts are sent as given: the form
  /// trims them before it builds this.
  const ContactMessage({
    required this.name,
    required this.phoneE164,
    required this.message,
  });

  /// Who is writing, trimmed, 1 to 100 characters.
  final String name;

  /// The phone number in E.164 form, such as `+201001234567`.
  final String phoneE164;

  /// The text, trimmed, 1 to 500 characters.
  final String message;

  @override
  List<Object?> get props => [name, phoneE164, message];

  @override
  String toString() => 'ContactMessage(…)';
}
