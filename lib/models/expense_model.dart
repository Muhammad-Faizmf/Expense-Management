// To parse this JSON data, do
//
//     final expenseModel = expenseModelFromJson(jsonString);

import 'dart:convert';

ExpenseModel expenseModelFromJson(String str) =>
    ExpenseModel.fromJson(json.decode(str));

String expenseModelToJson(ExpenseModel data) => json.encode(data.toJson());

class ExpenseModel {
  bool? status;
  String? message;
  int? expense;
  int? income;
  List<ExpenseAndIncome>? expenseAndIncome;

  ExpenseModel({
    this.status,
    this.message,
    this.expense,
    this.income,
    this.expenseAndIncome,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => ExpenseModel(
    status: json["status"],
    message: json["message"],
    expense: json["expense"] ?? 0,
    income: json["income"] ?? 0,
    expenseAndIncome: json["expenseAndIncome"] == null
        ? []
        : List<ExpenseAndIncome>.from(
            json["expenseAndIncome"]!.map((x) => ExpenseAndIncome.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "expenseAndIncome": expenseAndIncome == null
        ? []
        : List<dynamic>.from(expenseAndIncome!.map((x) => x.toJson())),
  };
}

class ExpenseAndIncome {
  String? id;
  int? userId;
  String? title;
  int? amount;
  String? type;
  DateTime? date;
  String? category;
  int? v;

  ExpenseAndIncome({
    this.id,
    this.userId,
    this.title,
    this.amount,
    this.type,
    this.date,
    this.category,
    this.v,
  });

  factory ExpenseAndIncome.fromJson(Map<String, dynamic> json) =>
      ExpenseAndIncome(
        id: json["_id"],
        userId: json["userId"],
        title: json["title"],
        amount: json["amount"],
        type: json["type"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        category: json["category"],
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "userId": userId,
    "title": title,
    "amount": amount,
    "type": type,
    "date": date?.toIso8601String(),
    "category": category,
    "__v": v,
  };
}
