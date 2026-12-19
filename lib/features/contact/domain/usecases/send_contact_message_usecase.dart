import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_message.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_outcome.dart';
import 'package:apply_uni_app/features/contact/domain/repositories/contact_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Sends the contact form (spec 009 US7).
class SendContactMessageUseCase
    implements UseCase<ContactOutcome, ContactMessage> {
  /// Creates the use case.
  const SendContactMessageUseCase(this._repository);

  final ContactRepository _repository;

  @override
  Future<Either<Failure, ContactOutcome>> call(ContactMessage params) =>
      _repository.send(params);
}
