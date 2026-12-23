/// The SDK feature whose waiting time you change with `ZohoSalesIQ.setTimeout`.
enum SalesIQTimeoutType {
  /// How long the SDK waits for your provider to return the secret fields. If
  /// the provider has not answered in that time, the SDK sends the request
  /// without secret fields. The default is 5000 ms on Android and 2 seconds on
  /// iOS.
  secretFields,

  /// How long the SDK waits for your provider to return the display fields. If
  /// the provider has not answered in that time, the SDK sends only the visitor
  /// information that it already has. The default is 5000 ms on Android and 2
  /// seconds on iOS.
  displayFields
}
