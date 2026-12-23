import 'package:flutter/services.dart';

import 'mobilisten_date_time.dart';

/// Provides the APIs for the Knowledge Base. With it, you can control the
/// visibility of resources, get Articles, FAQs, and their categories, open
/// resources, and listen to resource events. To use it, call
/// [ZohoSalesIQ.knowledgeBase].
class KnowledgeBase {
  final MethodChannel _channel = const MethodChannel("salesiq_knowledge_base");

  /// The broadcast stream of Knowledge Base [KnowledgeBaseEvent]s. It sends an
  /// event when a visitor opens, closes, likes, or dislikes a resource.
  final eventChannel = EventChannel("mobilisten_knowledge_base_events")
      .receiveBroadcastStream()
      .map((event) {
        final int? typeIndex = event["type"] as int?;
        final ResourceType? type =
            typeIndex != null ? _getResourceType(typeIndex) : null;
        final Object? error = event["error"];
        return KnowledgeBaseEvent(
            ResourceAction.from(event["eventName"] as String),
            type,
            _getResource(event["resource"] as Map?, type),
            error is Map ? KnowledgeBaseErrorInfo.fromMap(error) : null);
      });

  /// Shows or hides one type of resource in the Knowledge Base.
  ///
  /// - [type]: The type of resource, Articles or FAQs.
  /// - [shouldShow]: Whether resources of this type are visible.
  void setVisibility(ResourceType type, bool shouldShow) {
    Map<String, dynamic> args = <String, dynamic>{};
    args.putIfAbsent("type", () => type.index);
    args.putIfAbsent("should_show", () => shouldShow);
    _channel.invokeMethod('setVisibility', args);
  }

  /// Combines the resources of all departments into one list, or keeps them
  /// grouped by department.
  ///
  /// - [type]: The type of resource, Articles or FAQs.
  /// - [merge]: Whether to combine the departments. Pass `false` to keep the
  ///   resources grouped by department.
  void combineDepartments(ResourceType type, bool merge) {
    Map<String, dynamic> args = <String, dynamic>{};
    args.putIfAbsent("type", () => type.index);
    args.putIfAbsent("merge", () => merge);
    _channel.invokeMethod('combineDepartments', args);
  }

  /// Turns the grouping of resources into categories on or off.
  ///
  /// - [type]: The type of resource, Articles or FAQs.
  /// - [shouldCategorize]: Whether the resources are grouped into categories.
  void categorize(ResourceType type, bool shouldCategorize) {
    Map<String, dynamic> args = <String, dynamic>{};
    args.putIfAbsent("type", () => type.index);
    args.putIfAbsent("should_categorize", () => shouldCategorize);
    _channel.invokeMethod('categorize', args);
  }

  /// Returns whether one type of resource is turned on.
  ///
  /// - [type]: The type of resource, Articles or FAQs.
  Future<bool> isEnabled(ResourceType type) async {
    Map<String, dynamic> arguments = <String, dynamic>{};
    arguments.putIfAbsent("type", () => type.index);
    return await _channel
        .invokeMethod<bool>('isEnabled', arguments)
        .then((value) => value ?? false);
  }

  /// Returns one resource, with its full content.
  ///
  /// - [type]: The type of the resource, Articles or FAQs.
  /// - [id]: The ID of the resource.
  //
  // [pending iOS support] `shouldFallbackToDefaultLanguage` (falls back to the
  // resource in the default language when it is unavailable in the current
  // language) is handled on Android but has no iOS native support. The
  // parameter and its forwarding are commented out until iOS adds support.
  Future<Resource?> getSingleResource(ResourceType type, String id) async {
    // bool shouldFallbackToDefaultLanguage
    Map<String, dynamic> args = <String, dynamic>{};
    args.putIfAbsent("type", () => type.index);
    args.putIfAbsent("id", () => id);
    // args.putIfAbsent("should_fallback_to_default_language",
    //     () => shouldFallbackToDefaultLanguage);
    return _getResource(
        await _channel.invokeMethod('getSingleResource', args), type);
  }

  Result _getResourceResult(Map? map, ResourceType type) {
    if (map == null) {
      return Result([], false);
    }

    List<Resource> resources = [];

    List<Object?>? resourcesMapList = map["resources"] as List<Object?>?;
    bool moreDataAvailable = map["more_data_available"] as bool;

    if (resourcesMapList != null) {
      for (final resourceMap in resourcesMapList) {
        final Resource? resource = _getResource(resourceMap as Map?, type);
        if (resource != null) {
          resources.add(resource);
        }
      }
    }
    return Result(resources, moreDataAvailable);
  }

  // Builds a ResourceArticle or a ResourceFAQ, based on the resource [type] of the request or the
  // event. Android sends an FAQ's defaultQuestion, questions, and answer. iOS sends an FAQ's question
  // as title and its answer as content. A resource without an ID is left out, as on Android.
  static Resource? _getResource(Map? map, ResourceType? type) {
    if (map == null || map.isEmpty) {
      return null;
    }

    final String? id = map["id"]?.toString();
    if (id == null) {
      return null;
    }

    final categoryRaw = map["category"];
    final SIQResourceCategory? category = categoryRaw is Map
        ? SIQResourceCategory(
            id: categoryRaw["id"]?.toString(),
            name: categoryRaw["name"]?.toString())
        : null;

    final languageRaw = map["language"];
    final Language? language = languageRaw is Map
        ? Language(
            code: languageRaw["code"]?.toString(),
            id: languageRaw["id"]?.toString())
        : null;

    final User? creator =
        map["creator"] is Map ? (map["creator"] as Map)._toUser() : null;
    final User? modifier =
        map["modifier"] is Map ? (map["modifier"] as Map)._toUser() : null;

    // Times arrive in milliseconds since the epoch, as an int or a double.
    final DateTime? createdTime = DateTimeUtils.convertDoubleToDateTime(
        (map["createdTime"] as num?)?.toDouble());
    final DateTime? modifiedTime = DateTimeUtils.convertDoubleToDateTime(
        (map["modifiedTime"] as num?)?.toDouble());

    final statsRaw = map["stats"];
    final Stats? stats = statsRaw is Map
        ? Stats(
            disliked: (statsRaw["disliked"] as num?)?.toInt() ?? -1,
            liked: (statsRaw["liked"] as num?)?.toInt() ?? -1,
            used: (statsRaw["used"] as num?)?.toInt() ?? -1,
            viewed: (statsRaw["viewed"] as num?)?.toInt() ?? -1)
        : null;

    final RatedType ratedType =
        RatedTypeString.toRateType(map["ratedType"]?.toString());

    if (type == ResourceType.faqs) {
      final questionsRaw = map["questions"];
      return ResourceFAQ(
          id: id,
          category: category,
          departmentId: map["departmentId"]?.toString(),
          language: language,
          creator: creator,
          modifier: modifier,
          createdTime: createdTime,
          modifiedTime: modifiedTime,
          publicUrl: map["publicUrl"]?.toString(),
          stats: stats,
          ratedType: ratedType,
          defaultQuestion: (map["defaultQuestion"] ?? map["title"])?.toString(),
          questions: questionsRaw is List
              ? questionsRaw.map((question) => question.toString()).toList()
              : null,
          answer: (map["answer"] ?? map["content"])?.toString());
    }
    return ResourceArticle(
        id: id,
        category: category,
        departmentId: map["departmentId"]?.toString(),
        language: language,
        creator: creator,
        modifier: modifier,
        createdTime: createdTime,
        modifiedTime: modifiedTime,
        publicUrl: map["publicUrl"]?.toString(),
        stats: stats,
        ratedType: ratedType,
        title: map["title"]?.toString(),
        content: map["content"]?.toString());
  }

  /// Sets the maximum number of recently viewed resources that the SDK keeps
  /// and shows.
  ///
  /// - [limit]: The maximum number of recently viewed resources.
  void setRecentlyViewedCount(int limit) {
    _channel.invokeMethod('setRecentlyViewedCount', limit);
  }

  /// Opens a resource in the SDK's UI.
  ///
  /// - [type]: The type of the resource, Articles or FAQs.
  /// - [id]: The ID of the resource to open.
  Future<bool> open(ResourceType type, String id) async {
    int rawValue = type.index;
    Map<String, dynamic> args = <String, dynamic>{};
    args.putIfAbsent("type", () => rawValue);
    args.putIfAbsent("id", () => id);
    return await _channel
        .invokeMethod<bool>('openResource', args)
        .then((value) => value ?? false);
  }

  /// Returns the resources of the given [type].
  ///
  /// To return only the resources of a department, pass [departmentId]. To
  /// return only the resources under a parent category, pass
  /// [parentCategoryId]. To filter the results with a full-text search, pass
  /// [searchKey].
  ///
  /// The results come in pages. [page] selects the page, starting at 1, and
  /// [limit] sets the page size. The default page size is 99. The returned
  /// [Result] holds the fetched page in its `resources` list. Its
  /// `moreDataAvailable` flag tells you whether more pages remain.
  ///
  /// The resources in the list do not include their body content, which is
  /// `null` here. To get one resource with its full content, call
  /// [getSingleResource].
  ///
  /// - [type]: The type of resource, Articles or FAQs.
  /// - [departmentId]: The ID of a department. Pass it to return only the
  ///   resources of that department.
  /// - [parentCategoryId]: The ID of a category. Pass it to return only the
  ///   resources under that category.
  /// - [searchKey]: The text to search for in the resources.
  /// - [page]: The page to return, starting at 1.
  /// - [limit]: The number of resources on each page. The default is 99.
  //
  // [pending iOS support] `includeChildCategoryResources` (includes resources
  // belonging to child categories of [parentCategoryId]) is handled on Android
  // but has no iOS native support. The parameter and its forwarding are
  // commented out until iOS adds support.
  Future<Result> getResources(ResourceType type,
      {String? departmentId,
      String? parentCategoryId,
      String? searchKey,
      int page = 1,
      int limit = 99}) async {
    int rawValue = type.index;
    Map<String, dynamic> args = <String, dynamic>{};
    args.putIfAbsent("type", () => rawValue);
    // args.putIfAbsent("include_child_category_resources",
    //     () => includeChildCategoryResources);

    if (departmentId != null) {
      args.putIfAbsent("departmentId", () => departmentId);
    }

    if (parentCategoryId != null) {
      args.putIfAbsent("parentCategoryId", () => parentCategoryId);
    }

    if (searchKey != null) {
      args.putIfAbsent("searchKey", () => searchKey);
    }

    args.putIfAbsent("page", () => page);
    args.putIfAbsent("limit", () => limit);

    return _getResourceResult(
        await _channel.invokeMethod('getResources', args), type);
  }

  /// Returns the resource categories of the given [type].
  ///
  /// To return only the categories of a department, pass [departmentId]. To
  /// return only the child categories of a category, pass [parentCategoryId].
  ///
  /// - [type]: The type of resource, Articles or FAQs.
  /// - [departmentId]: The ID of a department. Pass it to return only the
  ///   categories of that department.
  /// - [parentCategoryId]: The ID of a category. Pass it to return only its
  ///   child categories.
  Future<List<ResourceCategory>> getCategories(ResourceType type,
      {String? departmentId, String? parentCategoryId}) async {
    int rawValue = type.index;
    Map<String, dynamic> args = <String, dynamic>{};
    args.putIfAbsent("type", () => rawValue);

    if (departmentId != null) {
      args.putIfAbsent("departmentId", () => departmentId);
    }

    if (parentCategoryId != null) {
      args.putIfAbsent("parentCategoryId", () => parentCategoryId);
    }

    return _getCategoryList(
        await _channel.invokeMethod<List<dynamic>>('getCategories', args));
  }

  /// Returns the resource departments of the brand, as they are set in the flow
  /// control settings of the brand.
  Future<List<ResourceDepartment>> getResourceDepartments() async {
    final List<dynamic>? departmentList =
        await _channel.invokeMethod<List<dynamic>>('getResourceDepartments');
    return _getResourceDepartmentList(departmentList);
  }

  // A category or department without an ID is left out, as on Android.
  static List<ResourceCategory> _getCategoryList(List? mapList) {
    if (mapList == null) {
      return [];
    }
    final List<ResourceCategory> categoryList = [];
    for (final item in mapList) {
      if (item is! Map) {
        continue;
      }
      final String? id = item["id"]?.toString();
      if (id == null) {
        continue;
      }
      categoryList.add(ResourceCategory(
        id: id,
        count: (item["count"] as num?)?.toInt() ?? -1,
        resourceModifiedTime: DateTimeUtils.convertDoubleToDateTime(
            (item["resourceModifiedTime"] as num?)?.toDouble()),
        childrenCount: (item["childrenCount"] as num?)?.toInt() ?? -1,
        departmentId: item["departmentId"]?.toString(),
        order: (item["order"] as num?)?.toInt() ?? -1,
        parentCategoryId: item["parentCategoryId"]?.toString(),
        name: item["name"]?.toString(),
      ));
    }
    return categoryList;
  }

  static List<ResourceDepartment> _getResourceDepartmentList(List? mapList) {
    if (mapList == null) {
      return [];
    }
    final List<ResourceDepartment> departmentList = [];
    for (final item in mapList) {
      if (item is! Map) {
        continue;
      }
      final String? id = item["id"]?.toString();
      if (id == null) {
        continue;
      }
      departmentList
          .add(ResourceDepartment(id: id, name: item["name"]?.toString() ?? ''));
    }
    return departmentList;
  }

  static ResourceType? _getResourceType(int index) {
    if (index == 0) {
      return ResourceType.articles;
    } else if (index == 1) {
      return ResourceType.faqs;
    } else {
      return null;
    }
  }
}

/// Defines the type of Knowledge Base resource that a [KnowledgeBase] API works
/// on.
enum ResourceType {
  /// Knowledge Base articles. The SDK returns each one as a [ResourceArticle].
  articles,

  /// Frequently asked questions. The SDK returns each one as a [ResourceFAQ].
  faqs,
}

/// The result of a resource fetch. It holds the fetched page, and whether more
/// data is available beyond the requested page limit.
class Result {
  /// Whether more resources exist beyond the requested page.
  bool moreDataAvailable;

  /// The fetched page of resources.
  List<Resource> resources;

  /// Creates a [Result] from the fetched [resources] and the
  /// [moreDataAvailable] flag.
  Result(this.resources, this.moreDataAvailable);
}

/// A Knowledge Base resource that the SDK returns: a [ResourceArticle] or a
/// [ResourceFAQ].
///
/// ```dart
/// switch (resource) {
///   case ResourceArticle(:final title, :final content):
///     // An article.
///   case ResourceFAQ(:final defaultQuestion, :final answer):
///     // An FAQ.
/// }
/// ```
sealed class Resource {
  /// The unique ID of the resource.
  final String id;

  /// The category that the resource belongs to, if any.
  final SIQResourceCategory? category;

  /// The ID of the department that the resource belongs to.
  final String? departmentId;

  /// The language that the resource is written in.
  final Language? language;

  /// The person who created the resource.
  final User? creator;

  /// The person who last changed the resource.
  final User? modifier;

  /// The time when the resource was created.
  final DateTime? createdTime;

  /// The time when the resource was last changed.
  final DateTime? modifiedTime;

  /// The public web address of the resource, if it is published.
  final String? publicUrl;

  /// The usage statistics of the resource, such as its views and likes.
  final Stats? stats;

  /// The rating that the current visitor gave the resource. It is
  /// [RatedType.none] when the visitor has not rated the resource.
  final RatedType ratedType;

  /// Creates a resource. Only the subclasses in this library extend it.
  const Resource({
    required this.id,
    this.category,
    this.departmentId,
    this.language,
    this.creator,
    this.modifier,
    this.createdTime,
    this.modifiedTime,
    this.publicUrl,
    this.stats,
    this.ratedType = RatedType.none,
  });

  /// The title of the resource.
  String? get title;
}

/// A Knowledge Base article.
final class ResourceArticle extends Resource {
  /// The title of the article.
  @override
  final String? title;

  /// The body of the article. The resources that [KnowledgeBase.getResources]
  /// returns leave it out. To get it, call [KnowledgeBase.getSingleResource].
  final String? content;

  /// Creates an article with the given details.
  const ResourceArticle({
    required super.id,
    super.category,
    super.departmentId,
    super.language,
    super.creator,
    super.modifier,
    super.createdTime,
    super.modifiedTime,
    super.publicUrl,
    super.stats,
    super.ratedType,
    this.title,
    this.content,
  });
}

/// A Knowledge Base FAQ. Its [title] is the [defaultQuestion].
final class ResourceFAQ extends Resource {
  /// The main wording of the question.
  final String? defaultQuestion;

  /// The other ways of asking the same question. This is available only on
  /// Android, and it is `null` on iOS.
  final List<String>? questions;

  /// The answer to the question.
  final String? answer;

  /// Creates an FAQ with the given details.
  const ResourceFAQ({
    required super.id,
    super.category,
    super.departmentId,
    super.language,
    super.creator,
    super.modifier,
    super.createdTime,
    super.modifiedTime,
    super.publicUrl,
    super.stats,
    super.ratedType,
    this.defaultQuestion,
    this.questions,
    this.answer,
  });

  /// The title of the FAQ, which is its [defaultQuestion].
  @override
  String? get title => defaultQuestion;
}

/// The category that a [Resource] belongs to.
class SIQResourceCategory {
  /// The unique ID of the category.
  final String? id;

  /// The name of the category.
  final String? name;

  /// Creates a [SIQResourceCategory] with the given [id] and [name].
  const SIQResourceCategory({this.id, this.name});
}

/// The language that a [Resource] is written in.
class Language {
  /// The language code, such as `en`.
  final String? code;

  /// The unique ID of the language.
  final String? id;

  /// Creates a [Language] with the given [code] and [id].
  const Language({this.code, this.id});
}

/// A person linked to a [Resource], such as the one who created it or last
/// changed it.
class User {
  /// The person's display name.
  final String? displayName;

  /// The person's email address.
  final String? email;

  /// The person's unique ID.
  final String id;

  /// The web address of the person's profile picture.
  final String? imageUrl;

  /// The person's name.
  final String? name;

  /// Creates a [User] with the given details.
  const User(
      {this.displayName,
      this.email,
      required this.id,
      this.imageUrl,
      this.name});
}

/// How visitors have used a [Resource]. Each count is `-1` when it is not
/// available.
class Stats {
  /// The number of dislikes.
  final int disliked;

  /// The number of likes.
  final int liked;

  /// The number of times the resource was used.
  final int used;

  /// The number of views.
  final int viewed;

  /// Creates a [Stats] with the given counts.
  const Stats(
      {this.disliked = -1, this.liked = -1, this.used = -1, this.viewed = -1});
}

/// A category of Knowledge Base resources.
class ResourceCategory {
  /// The unique ID of the category.
  final String id;

  /// The number of resources in the category, or `-1` when it is not
  /// available.
  final int count;

  /// The time when a resource in the category was last changed.
  final DateTime? resourceModifiedTime;

  /// The number of child categories, or `-1` when it is not available.
  final int childrenCount;

  /// The ID of the department that the category belongs to.
  final String? departmentId;

  /// The display order of the category, or `-1` when it is not available.
  final int order;

  /// The ID of the parent category, if this is a child category.
  final String? parentCategoryId;

  /// The name of the category.
  final String? name;

  /// Creates a [ResourceCategory] with the given details.
  const ResourceCategory({
    required this.id,
    this.count = -1,
    this.resourceModifiedTime,
    this.childrenCount = -1,
    this.departmentId,
    this.order = -1,
    this.parentCategoryId,
    this.name,
  });
}

/// A department that groups Knowledge Base resources.
class ResourceDepartment {
  /// The unique ID of the department.
  final String id;

  /// The name of the department.
  final String name;

  /// Creates a [ResourceDepartment] with the given [id] and [name].
  const ResourceDepartment({required this.id, required this.name});
}

/// The rating that a visitor gave a [Resource]. A resource that the visitor
/// has not rated has the rating [none].
enum RatedType {
  /// The visitor liked the resource.
  liked,

  /// The visitor disliked the resource.
  disliked,

  /// The visitor has not rated the resource.
  none
}

/// Converts between [RatedType] and its native string value.
extension RatedTypeString on RatedType {
  /// Returns the native string value for this rated type.
  String toShortString() => name;

  /// Returns the [RatedType] for [rateString], the rating value that the
  /// native SDK sends. It returns [RatedType.none] when the visitor has not
  /// rated the resource, or when the value is not recognized.
  static RatedType toRateType(String? rateString) {
    switch (rateString?.toLowerCase()) {
      case 'liked':
        return RatedType.liked;
      case 'disliked':
        return RatedType.disliked;
      default:
        return RatedType.none;
    }
  }
}

/// Parses a native map into a [User], or returns `null` when it has no ID.
extension UserParsing on Map {
  User? _toUser() {
    final id = this["id"]?.toString();
    if (id == null) {
      return null;
    }
    return User(
        displayName: this["displayName"]?.toString(),
        email: this["email"]?.toString(),
        id: id,
        imageUrl: this["imageUrl"]?.toString(),
        name: this["name"]?.toString());
  }
}

/// A Knowledge Base resource event that [KnowledgeBase.eventChannel] sends. It
/// describes a visitor action, such as opening, closing, liking, or disliking a
/// resource.
class KnowledgeBaseEvent {
  /// The resource action that occurred.
  ResourceAction? action;

  /// The type of the resource that the action affected.
  ResourceType? type;

  /// The resource that the action affected.
  Resource? resource;

  /// The error details, when the action is [ResourceAction.error].
  KnowledgeBaseErrorInfo? errorInfo;

  /// Creates a [KnowledgeBaseEvent] from the [action], [type], [resource], and
  /// [errorInfo].
  KnowledgeBaseEvent(this.action, this.type, this.resource, this.errorInfo);
}

/// The error details that a [KnowledgeBaseEvent] carries when a resource action
/// fails.
class KnowledgeBaseErrorInfo {
  /// A readable description of the error.
  final String message;

  /// The error code.
  final int code;

  /// The ID of the error type.
  final String type;

  /// Creates a [KnowledgeBaseErrorInfo] with the given [message], [code], and
  /// [type].
  KnowledgeBaseErrorInfo(this.message, this.code, this.type);

  /// Builds a [KnowledgeBaseErrorInfo] from the native error [data] map.
  ///
  /// - [data]: The error data that the native SDK sends.
  static KnowledgeBaseErrorInfo fromMap(Map<dynamic, dynamic> data) {
    String type = data["type"];
    int code = data["code"] ?? -1;
    String message = data["message"] ?? "";

    return KnowledgeBaseErrorInfo(message, code, type);
  }
}

/// The visitor action on a resource that a [KnowledgeBaseEvent] reports.
class ResourceAction {
  const ResourceAction._(this.value);

  /// The raw event name behind this action.
  final String value;

  /// The visitor opened a resource.
  static const ResourceAction opened = ResourceAction._("resourceOpened");

  /// The visitor closed a resource.
  static const ResourceAction closed = ResourceAction._("resourceClosed");

  /// The visitor liked a resource.
  static const ResourceAction liked = ResourceAction._("resourceLiked");

  /// The visitor disliked a resource.
  static const ResourceAction disliked = ResourceAction._("resourceDisliked");

  /// A resource action failed. For details, see [KnowledgeBaseEvent.errorInfo].
  static const ResourceAction error = ResourceAction._("resourceError");

  /// Returns the [ResourceAction] that matches the raw event [value], or `null`
  /// if it is not recognized.
  ///
  /// - [value]: The event name that the native SDK sends, such as
  ///   `resourceOpened`.
  static ResourceAction? from(String value) {
    if (value == opened.value) {
      return opened;
    } else if (value == closed.value) {
      return closed;
    } else if (value == liked.value) {
      return liked;
    } else if (value == disliked.value) {
      return disliked;
    } else if (value == error.value) {
      return error;
    } else {
      return null;
    }
  }
}
