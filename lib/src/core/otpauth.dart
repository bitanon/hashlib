// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

/// Represents an abstract class for implementing [ One-Time Password (OTP)
/// authentication ][rfc2289] methods in Dart.
///
/// This class provides a foundation for creating variable length OTP generation
/// algorithms. Subclasses must implement the [value] method to generate OTP
/// values based on a specific algorithm.
///
/// [rfc2289]: https://www.ietf.org/rfc/rfc2289.html
///
/// {@category One-time passwords}
abstract class OTPAuth {
  /// The number of digits in the generated OTP
  final int digits;

  /// An optional label identifying the account this OTP is for.
  final String? label;

  /// An optional name of the provider or service that issued this OTP.
  final String? issuer;

  /// Creates an [OTPAuth] with the given number of [digits].
  ///
  /// Parameters:
  /// - [digits] is the number of digits in the generated OTP, from 4 to 10.
  /// - [label] optionally identifies the account.
  /// - [issuer] optionally names the issuing provider or service.
  const OTPAuth(
    this.digits, {
    this.label,
    this.issuer,
  }) : assert(digits >= 4 && digits <= 10);

  /// Generates the next OTP value
  int value();

  /// Returns the next OTP value as string
  @pragma('vm:prefer-inline')
  String valueString() => value().toString().padLeft(digits, '0');
}
