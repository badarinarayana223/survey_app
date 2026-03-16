import 'dart:convert';

class PickListValidation {
  final String? tableName;
  final String? fieldName;
  final String? vid;
  final String? value;

  PickListValidation({
    required this.tableName,
    required this.fieldName,
    required this.vid,
    required this.value,
  });

  factory PickListValidation.fromJson(Map<String, dynamic> json) {
    return PickListValidation(
      tableName: json['tableName'] ?? json['TABLENAME'] ?? '',
      fieldName: json['fieldName'] ?? json['FIELDNAME'] ?? '',
      vid: json['vid'] ?? json['VID'] ?? '',
      value: json['value'] ?? json['VALUE'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tableName': tableName,
      'fieldName': fieldName,
      'vid': vid,
      'value': value,
    };
  }

  factory PickListValidation.fromMap(Map<String, dynamic> map) {
    return PickListValidation(
      tableName: map['tableName'] ?? '',
      fieldName: map['fieldName'] ?? '',
      vid: map['vid'] ?? '',
      value: map['value'] ?? '',
    );
  }

  @override
  String toString() {
    return 'PickListValidation(table: $tableName, field: $fieldName, vid: $vid, value: $value)';
  }
}

class PickListResponse {
  final bool success;
  final String message;
  final dynamic data;
  final int statusCode;

  PickListResponse({
    required this.success,
    required this.message,
    this.data,
    required this.statusCode,
  });

  factory PickListResponse.fromJson(Map<String, dynamic> json) {
    return PickListResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'],
      statusCode: json['statusCode'] ?? 0,
    );
  }
}