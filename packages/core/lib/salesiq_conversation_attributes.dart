import 'package:salesiq_mobilisten_core/salesiq_department.dart';
import 'package:salesiq_mobilisten_core/utils/image/utility.dart';

/// The details that you apply to conversations, such as the name, display
/// picture, additional information, and linked departments. The [name] is the
/// name shown for the conversation. It is not the visitor's name.
class SalesIQConversationAttributes {
  /// The name shown for the conversation. It is not the visitor's name. You can
  /// use it for the name of the operator, the department, or anything else
  /// that represents your support team.
  final String? name;

  /// The additional information that appears with the conversation.
  final String? additionalInfo;

  /// The display picture of the conversation. It can be an image URL, a
  /// Flutter asset path, a `file://` URI, a `File`, a `Uint8List`, or a base64
  /// string.
  final Object? displayPicture;

  /// The departments that are linked to the conversation.
  final List<SalesIQDepartment>? departments;

  /// Creates a set of conversation attributes.
  const SalesIQConversationAttributes({
    this.name,
    this.additionalInfo,
    this.displayPicture,
    this.departments,
  });

  /// Returns a copy of these attributes with the values that you pass. Each
  /// value that you leave out keeps its current value.
  ///
  /// - [name]: The new name shown for the conversation.
  /// - [additionalInfo]: The new additional information.
  /// - [displayPicture]: The new display picture.
  /// - [departments]: The new list of linked departments.
  SalesIQConversationAttributes copyWith({
    String? name,
    String? additionalInfo,
    Object? displayPicture,
    List<SalesIQDepartment>? departments,
  }) {
    return SalesIQConversationAttributes(
      name: name ?? this.name,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      displayPicture: displayPicture ?? this.displayPicture,
      departments: departments ?? this.departments,
    );
  }

  /// Converts these attributes to a map that the native SDKs can read. If there
  /// is a display picture, it is encoded as a base64 string.
  Future<Map<String, Object?>> toMap() async {
    Map<String, Object?> map = {
      "name": name,
      "additionalInfo": additionalInfo,
      "departments": departments?.map((e) => e.toMap()).toList(),
    };
    if (displayPicture != null) {
      String? base64Image = await getBase64EncodedImage(displayPicture);
      if (base64Image != null) {
        map["displayPicture"] = base64Image;
      }
    }
    return map;
  }
}
