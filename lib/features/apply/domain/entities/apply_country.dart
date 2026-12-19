import 'package:equatable/equatable.dart';

/// One country the server accepts for an application (spec 006, data-model
/// §2.4a; research R17). Not personal data.
class ApplyCountry extends Equatable {
  /// Creates an [ApplyCountry].
  const ApplyCountry({required this.code, required this.serverName});

  /// The code the apply body takes: the entry's `id`, alpha-2 in capitals
  /// (`EG`).
  final String code;

  /// The server's own name for it (English, capitals). Only a fallback: the
  /// form shows the app's names.
  final String serverName;

  @override
  List<Object?> get props => [code, serverName];
}
