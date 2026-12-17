import 'package:crypto_app/core/error/app_exception.dart';
import 'package:crypto_app/core/error/error_mapper.dart';
import 'package:crypto_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  void showSnack(String message, {SnackBarAction? action, IconData? icon}) {
    final messenger = ScaffoldMessenger.of(this)..hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 12)],
            Expanded(child: Text(message)),
          ],
        ),
        action: action,
      ),
    );
  }
}

extension ErrorMessageX on Object {
  /// Friendly, localized description of any thrown object.
  String userMessage(AppLocalizations l10n) => switch (ErrorMapper.map(this)) {
    NetworkException() => l10n.errorNetwork,
    TimeoutException() => l10n.errorTimeout,
    RateLimitException() => l10n.errorRateLimited,
    ServerException(:final statusCode) => l10n.errorServer(statusCode),
    NotFoundException() => l10n.errorNotFound,
    ParseException() => l10n.errorParse,
    CacheMissException() => l10n.errorCacheMiss,
    UnknownException() => l10n.errorUnknown,
  };

  IconData get errorIcon => ErrorMapper.map(this).icon;
}
