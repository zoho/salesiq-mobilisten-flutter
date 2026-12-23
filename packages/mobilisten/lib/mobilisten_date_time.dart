/// Provides helper methods that convert native epoch timestamps to [DateTime].
class DateTimeUtils {
  // ignore_for_file: public_member_api_docs

  /// Converts an epoch timestamp to a [DateTime]. Returns `null` when
  /// [epochTime] is `null`.
  ///
  /// - [epochTime]: The time, in milliseconds since the epoch.
  static DateTime? convertDoubleToDateTime(double? epochTime) {
    return epochTime != null
        ? DateTime.fromMillisecondsSinceEpoch(epochTime.toInt())
        : null;
  }
}
