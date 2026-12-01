import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/core/network/result.dart';

/// Returns the data of a successful [Result] or fails the test.
T dataOf<T>(Result<T> result) => switch (result) {
  Success<T>(:final data) => data,
  Error<T>(:final failure) => fail(
    'Expected Success, got Error: ${failure.runtimeType} (${failure.message})',
  ),
};

/// Fails the test unless [result] is a `Success` (for `Result<void>`).
void expectSuccess(Result<Object?> result) {
  if (result is Error<Object?>) {
    fail(
      'Expected Success, got Error: '
      '${result.failure.runtimeType} (${result.failure.message})',
    );
  }
}

/// Returns the failure of an unsuccessful [Result] or fails the test.
Failure failureOf(Result<Object?> result) => switch (result) {
  Success<Object?>() => fail('Expected Error, got Success'),
  Error<Object?>(:final failure) => failure,
};
