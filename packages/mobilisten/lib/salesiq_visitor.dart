// ignore_for_file: public_member_api_docs

import 'package:flutter/services.dart';

import 'salesiq_mobilisten.dart';

/// Provides the APIs to manage the visitor's information. To use it, call
/// [ZohoSalesIQ.visitor].
class Visitor {
  final MethodChannel _channel = const MethodChannel('salesiq_visitor_module');

  /// Updates the visitor's profile.
  ///
  /// It replaces the separate `setVisitorName`, `setVisitorEmail`,
  /// `setVisitorContactNumber`, `setVisitorAddInfo`, and `setVisitorLocation`
  /// APIs. Set the details before a chat starts. Operators then know who they
  /// are talking to, and the visitor can skip the pre-chat form.
  ///
  /// - [profile]: The [SalesIQVisitorProfile] with the details to set.
  Future<void> updateProfile(SalesIQVisitorProfile profile) {
    return _channel.invokeMethod('updateVisitorProfile', profile.toMap());
  }

  /// Performs a custom action.
  ///
  /// - [actionName]: The name of the custom action, as it is set in your
  ///   triggers.
  Future<void> performCustomAction(String actionName) {
    return _channel.invokeMethod('performCustomAction', <String, dynamic>{
      'action_name': actionName,
    });
  }
}

/// Defines the salutation of the visitor.
enum Salutation { none, mr, ms, mrs, dr, prof }

/// The visitor's phone number with its country [code].
class SIQVisitorPhoneNumber {
  /// The country dialing code.
  final String code;

  /// The phone number, without the country code.
  final String number;

  /// Creates a phone number from the country [code] and the [number].
  const SIQVisitorPhoneNumber({this.code = "", required this.number});

  /// Converts this phone number to a map that the native SDKs can read.
  Map<String, dynamic> toMap() => {'code': code, 'number': number};
}

/// The visitor's profile, which you apply with [Visitor.updateProfile].
class SalesIQVisitorProfile {
  /// The visitor's salutation.
  final Salutation? salutation;

  /// The visitor's first name.
  final String? firstName;

  /// The visitor's last name.
  final String? lastName;

  /// The visitor's email address.
  final String? email;

  /// The visitor's phone number.
  final SIQVisitorPhoneNumber? phone;

  /// The visitor's unique user ID. This works only on iOS.
  final String? userId;

  /// The custom information about the visitor.
  final Map<String, String>? customInfo;

  /// The visitor's secondary location.
  final SIQVisitorLocation? location;

  /// Creates a visitor profile. Pass only the details that you want to set.
  const SalesIQVisitorProfile({
    this.salutation,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.userId,
    this.customInfo,
    this.location,
  });

  /// Converts this visitor profile to a map that the native SDKs can read.
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = <String, dynamic>{};
    if (salutation != null) map['salutation'] = salutation!.name;
    if (firstName != null) map['firstName'] = firstName;
    if (lastName != null) map['lastName'] = lastName;
    if (email != null) map['email'] = email;
    if (phone != null) map['phone'] = phone!.toMap();
    if (userId != null) map['userID'] = userId;
    if (customInfo != null) map['customInfo'] = customInfo;
    if (location != null) {
      map['location'] = <String, dynamic>{
        'latitude': location!.latitude,
        'longitude': location!.longitude,
        'city': location!.city,
        'state': location!.state,
        'country': location!.country,
        'countryCode': location!.countryCode,
        'zipCode': location!.zipCode,
      };
    }
    return map;
  }
}
