import 'package:apply_uni_app/features/contact/domain/entities/contact_message.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_request_model.g.dart';

/// The body of `POST /api/ContactUs/PostContactUs`: `{name, phone, message}`
/// (spec 009 contracts/account-api.md; Swagger `ContactUsRequest`).
@JsonSerializable(createFactory: false)
class ContactRequestModel {
  /// Creates a [ContactRequestModel].
  const ContactRequestModel({
    required this.name,
    required this.phone,
    required this.message,
  });

  /// Builds the body from [contact].
  factory ContactRequestModel.fromEntity(ContactMessage contact) =>
      ContactRequestModel(
        name: contact.name,
        phone: contact.phoneE164,
        message: contact.message,
      );

  /// The sender's name.
  final String name;

  /// The phone number in E.164 form.
  final String phone;

  /// The text.
  final String message;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$ContactRequestModelToJson(this);

  // Every field is personal data (FR-062).
  @override
  String toString() => 'ContactRequestModel(…)';
}
