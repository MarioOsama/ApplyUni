import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_message.dart';
import 'package:apply_uni_app/features/settings/domain/entities/contact_target.dart';
import 'package:flutter_test/flutter_test.dart';

// The value objects of spec 009 compare by their fields (Equatable), which
// the cubits' `emit` and the tests rely on.
void main() {
  test('ContactTarget compares by channel and address', () {
    expect(
      const ContactTarget.call('+201000000000'),
      const ContactTarget.call('+201000000000'),
    );
    expect(
      const ContactTarget.call('+201000000000'),
      isNot(const ContactTarget.whatsApp('+201000000000')),
    );
    expect(
      const ContactTarget.email('a@example.com').props,
      [ContactChannel.email, 'a@example.com'],
    );
  });

  test('ContactPoint compares by every field, including its display', () {
    const point = ContactPoint(
      countryCode: 'EG',
      e164: '+201000000000',
      display: '+20 100 000 0000',
    );

    expect(
      point,
      const ContactPoint(
        countryCode: 'EG',
        e164: '+201000000000',
        display: '+20 100 000 0000',
      ),
    );
    expect(
      point,
      isNot(const ContactPoint(countryCode: 'EG', e164: '+201000000000')),
    );
  });

  test('ContactMessage compares by name, phone and text', () {
    const message = ContactMessage(
      name: 'Sara',
      phoneE164: '+201000000000',
      message: 'Hello',
    );

    expect(
      message,
      const ContactMessage(
        name: 'Sara',
        phoneE164: '+201000000000',
        message: 'Hello',
      ),
    );
    expect(
      message,
      isNot(
        const ContactMessage(
          name: 'Sara',
          phoneE164: '+201000000000',
          message: 'Hi',
        ),
      ),
    );
  });
}
