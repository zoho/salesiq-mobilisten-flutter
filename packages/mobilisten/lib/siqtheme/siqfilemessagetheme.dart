import 'package:salesiq_mobilisten/siqtheme/colorutils.dart';

class SIQFileMessageTheme {
  // ignore_for_file: public_member_api_docs

  String? incomingTitleColor;
  String? incomingSubTitleColor;
  String? outgoingTitleColor;
  String? outgoingSubTitleColor;

  String? incomingFileViewBackgroundColor;
  String? outgoingFileViewBackgroundColor;

  String? incomingCommentBackgroundColor;
  String? outgoingCommentBackgroundColor;

  SIQFileMessageTheme({
    this.incomingTitleColor,
    this.incomingSubTitleColor,
    this.outgoingTitleColor,
    this.outgoingSubTitleColor,
    this.incomingFileViewBackgroundColor,
    this.outgoingFileViewBackgroundColor,
    this.incomingCommentBackgroundColor,
    this.outgoingCommentBackgroundColor,
  });

  Map<String, dynamic> toMap() {
    return {
      'incomingTitleColor': colorToHex(incomingTitleColor),
      'incomingSubTitleColor': colorToHex(incomingSubTitleColor),
      'outgoingTitleColor': colorToHex(outgoingTitleColor),
      'outgoingSubTitleColor': colorToHex(outgoingSubTitleColor),
      'incomingFileViewBackgroundColor':
          colorToHex(incomingFileViewBackgroundColor),
      'outgoingFileViewBackgroundColor':
          colorToHex(outgoingFileViewBackgroundColor),
      // The keys that the bundled iOS SDK (11.1.0) reads.
      'incomingCommentBackgoundColor':
          colorToHex(incomingCommentBackgroundColor),
      'outgoingCommentBackgoundColor':
          colorToHex(outgoingCommentBackgroundColor),
    };
  }
}
