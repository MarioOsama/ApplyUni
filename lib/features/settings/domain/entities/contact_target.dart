import 'package:equatable/equatable.dart';

/// Which app a reach-us entry opens (spec 009, US8).
enum ContactChannel {
  /// A WhatsApp chat with a number.
  whatsApp,

  /// The phone's dialler with a number ready.
  call,

  /// A new mail in the mail app.
  email,
}

/// Where a reach-us entry leads: a [channel] and the [address] it opens.
class ContactTarget extends Equatable {
  /// Creates a target.
  const ContactTarget(this.channel, this.address);

  /// A WhatsApp chat with [e164], a number such as `+966535233261`.
  const ContactTarget.whatsApp(String e164)
    : this(ContactChannel.whatsApp, e164);

  /// The dialler with [e164] ready.
  const ContactTarget.call(String e164) : this(ContactChannel.call, e164);

  /// A new mail to [address].
  const ContactTarget.email(String address)
    : this(ContactChannel.email, address);

  /// The app this target opens.
  final ContactChannel channel;

  /// A number in E.164 form for [ContactChannel.whatsApp] and
  /// [ContactChannel.call], a mail address for [ContactChannel.email].
  final String address;

  @override
  List<Object?> get props => [channel, address];
}

/// What opening a [ContactTarget] came to.
sealed class ContactOpenOutcome extends Equatable {
  const ContactOpenOutcome();

  @override
  List<Object?> get props => const [];
}

/// The target's app opened.
final class ContactOpened extends ContactOpenOutcome {
  /// Creates the outcome.
  const ContactOpened();
}

/// The phone had no app that could open [target], or the launcher failed:
/// the screen shows the CT.8 toast and stays put.
final class ContactCouldNotOpen extends ContactOpenOutcome {
  /// Creates the outcome for [target].
  const ContactCouldNotOpen(this.target);

  /// What could not be opened.
  final ContactTarget target;

  @override
  List<Object?> get props => [target];
}
