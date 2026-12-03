/// Result of a repository call. Repositories never throw to the UI.
sealed class Result<T> {
  const Result();

  R when<R>({required R Function(T value) ok, required R Function(Failure failure) err}) => switch (this) {
    Ok<T>(:final value) => ok(value),
    Err<T>(:final failure) => err(failure),
  };

  T? get valueOrNull => switch (this) {
    Ok<T>(:final value) => value,
    Err<T>() => null,
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

/// Stable failure codes, mapped to localized messages in the apps
/// (architecture §2: callable `details.code`).
sealed class Failure {
  const Failure(this.code, [this.detail]);
  final String code;
  final String? detail;

  @override
  String toString() => '$runtimeType($code${detail == null ? '' : ': $detail'})';
}

final class NetworkFailure extends Failure {
  const NetworkFailure([String? detail]) : super('NETWORK', detail);
}

final class PermissionFailure extends Failure {
  const PermissionFailure([String? detail]) : super('PERMISSION_DENIED', detail);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([String? detail]) : super('NOT_FOUND', detail);
}

/// Business-rule rejections: STORE_CLOSED, OUT_OF_RADIUS, BELOW_MINIMUM,
/// ITEM_UNAVAILABLE, VOUCHER_INVALID, INVALID_TRANSITION, OFFER_GONE, PIN_WRONG...
final class ValidationFailure extends Failure {
  const ValidationFailure(super.code, [super.detail]);
}

final class PaymentFailure extends Failure {
  const PaymentFailure(super.code, [super.detail]);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([String? detail]) : super('UNKNOWN', detail);
}

abstract final class FailureCodes {
  static const storeClosed = 'STORE_CLOSED';
  static const outOfRadius = 'OUT_OF_RADIUS';
  static const belowMinimum = 'BELOW_MINIMUM';
  static const itemUnavailable = 'ITEM_UNAVAILABLE';
  static const voucherInvalid = 'VOUCHER_INVALID';
  static const invalidTransition = 'INVALID_TRANSITION';
  static const offerGone = 'OFFER_GONE';
  static const pinWrong = 'PIN_WRONG';
  static const cancelNotAllowed = 'CANCEL_NOT_ALLOWED';
  static const crossZone = 'CROSS_ZONE';
}
