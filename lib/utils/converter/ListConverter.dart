import 'dart:convert';
import 'package:drift/drift.dart';

class ListConverter<T> extends TypeConverter<List<T>, String> {
  final T Function(dynamic json) fromJson;
  final dynamic Function(T value) toJson;

  const ListConverter({
    required this.fromJson,
    required this.toJson,
  });

  @override
  List<T> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb) as List<dynamic>;
    return decoded.map<T>(fromJson).toList();
  }

  @override
  String toSql(List<T> value) {
    return jsonEncode(value.map(toJson).toList());
  }
}
