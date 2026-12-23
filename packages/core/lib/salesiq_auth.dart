// ignore_for_file: public_member_api_docs

/// The base class for the data that identifies the visitor. You use it when
/// you respond to a visitor registration failure event.
class SalesIQAuth {
  /// Converts this authentication data to a map that the native SDKs can read.
  Map<String, dynamic> toMap() => {};
}

/// A registered visitor, who has logged in and is identified by [userId].
class SalesIQUser extends SalesIQAuth {
  /// The unique ID of the registered visitor.
  final String userId;

  /// Creates the authentication data of a registered visitor with the given
  /// [userId].
  SalesIQUser({required this.userId});

  /// Converts this authentication data to a map that the native SDKs can read.
  @override
  Map<String, dynamic> toMap() =>
      {'type': 'registered_visitor', 'user_id': userId};
}

/// An anonymous guest visitor.
class SalesIQGuestUser extends SalesIQAuth {
  /// Converts this authentication data to a map that the native SDKs can read.
  @override
  Map<String, dynamic> toMap() => {'type': 'guest'};
}
