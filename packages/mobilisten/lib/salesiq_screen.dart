// ignore_for_file: public_member_api_docs

/// Defines the screen types that you pass to `ZohoSalesIQ.present` to open a
/// specific module of the SDK's UI: a [SIQConversationScreen] or a
/// [SIQKnowledgeBaseScreen]. They match the native `PresentOptions.Screen`
/// sealed class on Android and the `ZSIQScreen` type on iOS.
sealed class SIQScreen {
  /// Creates a screen. Only the subclasses in this library extend it.
  const SIQScreen();

  /// Converts this screen configuration to a map that the native SDKs can read.
  Map<String, dynamic> toMap();
}

/// Defines the type of real-time session to create or resume.
enum SIQSessionType { chat, call }

/// Defines the filter for a conversation list.
enum SIQConversationListFilter { ongoing, ended, all }

/// The type of conversation list that appears when the visitor navigates back
/// from a detail view, or opens the list screen directly. It is one of
/// [SIQConversationListChat], [SIQConversationListCall],
/// [SIQConversationListAll], and [SIQConversationListNone].
sealed class SIQConversationList {
  /// Creates a conversation list. Only the subclasses in this library extend it.
  const SIQConversationList();

  /// Shows a filtered chat list. The default [filter] is
  /// [SIQConversationListFilter.ongoing].
  const factory SIQConversationList.chat([SIQConversationListFilter filter]) =
      SIQConversationListChat;

  /// Shows a filtered call list. The default [filter] is
  /// [SIQConversationListFilter.ongoing].
  const factory SIQConversationList.call([SIQConversationListFilter filter]) =
      SIQConversationListCall;

  /// Shows a filtered list of all conversations, both chats and calls. The
  /// default [filter] is [SIQConversationListFilter.all].
  const factory SIQConversationList.all([SIQConversationListFilter filter]) =
      SIQConversationListAll;

  /// Shows no list screen. Back navigation closes the SDK.
  const factory SIQConversationList.none() = SIQConversationListNone;

  /// Converts this conversation list configuration to a map that the native
  /// SDKs can read.
  Map<String, dynamic> toMap();
}

/// A list of chats.
final class SIQConversationListChat extends SIQConversationList {
  /// The filter for the list.
  final SIQConversationListFilter filter;

  /// Creates a list of chats, filtered by [filter].
  const SIQConversationListChat(
      [this.filter = SIQConversationListFilter.ongoing]);

  @override
  Map<String, dynamic> toMap() => {'type': 'chat', 'filter': filter.name};
}

/// A list of calls.
final class SIQConversationListCall extends SIQConversationList {
  /// The filter for the list.
  final SIQConversationListFilter filter;

  /// Creates a list of calls, filtered by [filter].
  const SIQConversationListCall(
      [this.filter = SIQConversationListFilter.ongoing]);

  @override
  Map<String, dynamic> toMap() => {'type': 'call', 'filter': filter.name};
}

/// A list of all conversations, both chats and calls.
final class SIQConversationListAll extends SIQConversationList {
  /// The filter for the list.
  final SIQConversationListFilter filter;

  /// Creates a list of all conversations, filtered by [filter].
  const SIQConversationListAll([this.filter = SIQConversationListFilter.all]);

  @override
  Map<String, dynamic> toMap() => {'type': 'all', 'filter': filter.name};
}

/// No list screen. It has no filter.
final class SIQConversationListNone extends SIQConversationList {
  /// Creates the value for no list screen.
  const SIQConversationListNone();

  @override
  Map<String, dynamic> toMap() => {'type': 'none'};
}

/// Controls how a session opens when no specific conversation ID is given. It
/// is one of [SIQSessionBehaviorNone], [SIQSessionBehaviorAlwaysNew], and
/// [SIQSessionBehaviorContinueOrNew].
sealed class SIQSessionBehavior {
  /// Creates a session behavior. Only the subclasses in this library extend it.
  const SIQSessionBehavior();

  /// No session is created or resumed.
  const factory SIQSessionBehavior.none() = SIQSessionBehaviorNone;

  /// Always creates a new session of the given [type].
  ///
  /// - [type]: The type of session to create, chat or call.
  const factory SIQSessionBehavior.alwaysNew(SIQSessionType type) =
      SIQSessionBehaviorAlwaysNew;

  /// Resumes an ongoing session of the given [type] if one exists. Otherwise,
  /// it creates a new one.
  ///
  /// - [type]: The type of session to resume or create, chat or call.
  const factory SIQSessionBehavior.continueOrNew(SIQSessionType type) =
      SIQSessionBehaviorContinueOrNew;

  /// Converts this session behavior configuration to a map that the native
  /// SDKs can read.
  Map<String, dynamic> toMap();
}

/// No session is created or resumed. It has no session type, and it matches
/// the native `SessionBehavior.None` on Android.
final class SIQSessionBehaviorNone extends SIQSessionBehavior {
  /// Creates the behavior that neither creates nor resumes a session.
  const SIQSessionBehaviorNone();

  @override
  Map<String, dynamic> toMap() => {'type': 'none'};
}

/// Always creates a new session.
final class SIQSessionBehaviorAlwaysNew extends SIQSessionBehavior {
  /// The type of session to create.
  final SIQSessionType type;

  /// Creates the behavior that always creates a new session of the given
  /// [type].
  const SIQSessionBehaviorAlwaysNew(this.type);

  @override
  Map<String, dynamic> toMap() =>
      {'type': 'alwaysNew', 'sessionType': type.name};
}

/// Resumes an ongoing session, or creates a new one.
final class SIQSessionBehaviorContinueOrNew extends SIQSessionBehavior {
  /// The type of session to resume or create.
  final SIQSessionType type;

  /// Creates the behavior that resumes an ongoing session of the given
  /// [type], or creates a new one.
  const SIQSessionBehaviorContinueOrNew(this.type);

  @override
  Map<String, dynamic> toMap() =>
      {'type': 'continueOrNew', 'sessionType': type.name};
}

/// A screen in the Conversation module, which holds chats and calls. It matches
/// the native `PresentOptions.Screen.Conversation` on Android.
final class SIQConversationScreen extends SIQScreen {
  /// The ID of the specific conversation to open, if any.
  final String? id;

  /// The type of the conversation identified by [id], or the session type of
  /// [sessionBehavior] for a screen opened with [SIQConversationScreen.withList].
  final SIQSessionType? sessionType;

  /// The conversation list that appears on back navigation.
  final SIQConversationList list;

  /// The behavior that decides how a session opens when no specific
  /// conversation [id] is given.
  final SIQSessionBehavior sessionBehavior;

  /// Opens the specific conversation with the given [id].
  ///
  /// [sessionType] must match the actual type of the conversation, which is
  /// chat or call. The given [list] appears on back navigation. The default is
  /// no list, as on Android.
  SIQConversationScreen.withId(String this.id,
      {required SIQSessionType this.sessionType,
      this.list = const SIQConversationList.none()})
      : sessionBehavior = const SIQSessionBehavior.none();

  /// Opens the given conversation [list]. It can also start or resume a
  /// session, based on [sessionBehavior].
  SIQConversationScreen.withList(
      {required this.list,
      this.sessionBehavior = const SIQSessionBehavior.none()})
      : id = null,
        sessionType = switch (sessionBehavior) {
          SIQSessionBehaviorAlwaysNew(:final type) => type,
          SIQSessionBehaviorContinueOrNew(:final type) => type,
          SIQSessionBehaviorNone() => null,
        };

  /// Converts this conversation screen to a map that the native SDKs can read.
  @override
  Map<String, dynamic> toMap() => {
        'screenType': 'conversation',
        if (id != null) 'id': id,
        if (sessionType != null) 'sessionType': sessionType!.name,
        'list': list.toMap(),
        'sessionBehavior': sessionBehavior.toMap(),
      };
}

/// A screen in the Knowledge Base module.
final class SIQKnowledgeBaseScreen extends SIQScreen {
  /// The optional ID of the article or FAQ to open directly.
  final String? id;

  final String _resourceType;

  /// Opens the Articles screen, or a specific article when [id] is given.
  SIQKnowledgeBaseScreen.articles([this.id]) : _resourceType = 'articles';

  /// Opens the FAQs screen, or a specific FAQ when [id] is given.
  SIQKnowledgeBaseScreen.faqs([this.id]) : _resourceType = 'faqs';

  /// Opens the Knowledge Base with both Articles and FAQs. This works only on
  /// Android. On iOS, `ZohoSalesIQ.present` fails with the error code
  /// `-1006`, because the iOS SDK opens one resource type at a time.
  SIQKnowledgeBaseScreen.both([this.id]) : _resourceType = 'both';

  /// Converts this Knowledge Base screen to a map that the native SDKs can
  /// read.
  @override
  Map<String, dynamic> toMap() => {
        'screenType': 'knowledgeBase',
        'resourceType': _resourceType,
        if (id != null) 'id': id,
      };
}
