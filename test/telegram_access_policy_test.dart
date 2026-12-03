import 'package:flutter_test/flutter_test.dart';
import 'package:nous/features/telegram/telegram_access_policy.dart';

void main() {
  test('polling guard invalidates work after disconnect or restart', () {
    final guard = TelegramPollingGuard();
    final firstRun = guard.begin();

    expect(guard.isCurrent(firstRun), isTrue);
    guard.invalidate();
    expect(guard.isCurrent(firstRun), isFalse);

    final secondRun = guard.begin();
    final replacementRun = guard.begin();
    expect(guard.isCurrent(secondRun), isFalse);
    expect(guard.isCurrent(replacementRun), isTrue);
  });

  group('Telegram chat ID validation', () {
    test('accepts positive user IDs and negative group IDs', () {
      expect(isValidTelegramChatId('987654321'), isTrue);
      expect(isValidTelegramChatId('-1001234567890'), isTrue);
      expect(isValidTelegramChatId(' 42 '), isTrue);
    });

    test('rejects blank, zero, and non-numeric IDs', () {
      for (final value in <String?>[
        null,
        '',
        '   ',
        '0',
        '-0',
        '+42',
        '01',
        '12.5',
        'chat-42',
      ]) {
        expect(isValidTelegramChatId(value), isFalse, reason: '$value');
      }
    });
  });

  group('Telegram update authorization', () {
    test('authorizes a matching message chat', () {
      final update = <String, dynamic>{
        'message': {
          'chat': {'id': 987654321},
        },
      };

      expect(telegramUpdateChatId(update), '987654321');
      expect(isTelegramUpdateAuthorized(update, '987654321'), isTrue);
      expect(isTelegramUpdateAuthorized(update, '123'), isFalse);
    });

    test('authorizes callback messages only for the matching chat', () {
      final update = <String, dynamic>{
        'callback_query': {
          'message': {
            'chat': {'id': -1001234567890},
          },
          'from': {'id': 987654321},
        },
      };

      expect(telegramUpdateChatId(update), '-1001234567890');
      expect(isTelegramUpdateAuthorized(update, '-1001234567890'), isTrue);
      expect(isTelegramUpdateAuthorized(update, '987654321'), isFalse);
    });

    test('uses callback sender ID when no callback message exists', () {
      final update = <String, dynamic>{
        'callback_query': {
          'from': {'id': 987654321},
        },
      };

      expect(telegramUpdateChatId(update), '987654321');
      expect(isTelegramUpdateAuthorized(update, '987654321'), isTrue);
    });

    test('fails closed for malformed updates and invalid configuration', () {
      for (final update in <Map<String, dynamic>>[
        {},
        {'message': null},
        {
          'message': {'chat': <String, dynamic>{}},
        },
        {
          'message': {
            'chat': {'id': 0},
          },
        },
        {'callback_query': 'invalid'},
      ]) {
        expect(telegramUpdateChatId(update), isNull);
        expect(isTelegramUpdateAuthorized(update, '987654321'), isFalse);
      }

      final validUpdate = <String, dynamic>{
        'message': {
          'chat': {'id': 987654321},
        },
      };
      expect(isTelegramUpdateAuthorized(validUpdate, null), isFalse);
      expect(isTelegramUpdateAuthorized(validUpdate, ''), isFalse);
      expect(isTelegramUpdateAuthorized(validUpdate, '0'), isFalse);
    });
  });
}
