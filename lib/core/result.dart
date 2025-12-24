class Result<T> {
  const Result._({this.data, this.errorMessage, this.exception, this.stackTrace});

  final T? data;
  final String? errorMessage;
  final Object? exception;
  final StackTrace? stackTrace;

  bool get isSuccess => errorMessage == null;
  bool get isFailure => errorMessage != null;

  static Result<T> success<T>(T data) => Result._(data: data);

  static Result<T> failure<T>(String message,
          {Object? exception, StackTrace? stackTrace}) =>
      Result._(
        errorMessage: message,
        exception: exception,
        stackTrace: stackTrace,
      );
}
