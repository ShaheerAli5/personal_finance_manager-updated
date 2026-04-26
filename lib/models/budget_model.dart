import 'package:hive/hive.dart';

class BudgetModel extends HiveObject {
  BudgetModel({
    required this.id,
    required this.category,
    required this.limit,
    required this.month,
  });

  String id;
  String category;
  double limit;
  DateTime month;
}

class BudgetModelAdapter extends TypeAdapter<BudgetModel> {
  @override
  final int typeId = 1;

  @override
  BudgetModel read(BinaryReader reader) {
    final fieldCount = reader.readByte();
    final fields = <int, dynamic>{
      for (var index = 0; index < fieldCount; index++) reader.readByte(): reader.read(),
    };

    return BudgetModel(
      id: fields[0] as String,
      category: fields[1] as String,
      limit: fields[2] as double,
      month: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, BudgetModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.category)
      ..writeByte(2)
      ..write(obj.limit)
      ..writeByte(3)
      ..write(obj.month);
  }
}
