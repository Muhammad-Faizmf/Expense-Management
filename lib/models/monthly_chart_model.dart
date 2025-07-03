// To parse this JSON data, do
//
//     final monthlyChartModel = monthlyChartModelFromJson(jsonString);

import 'dart:convert';

MonthlyChartModel monthlyChartModelFromJson(String str) =>
    MonthlyChartModel.fromJson(json.decode(str));

String monthlyChartModelToJson(MonthlyChartModel data) =>
    json.encode(data.toJson());

class MonthlyChartModel {
  bool? status;
  List<MonthlyChart>? monthlyChart;

  MonthlyChartModel({this.status, this.monthlyChart});

  factory MonthlyChartModel.fromJson(Map<String, dynamic> json) =>
      MonthlyChartModel(
        status: json["status"],
        monthlyChart: json["monthlyChart"] == null
            ? []
            : List<MonthlyChart>.from(
                json["monthlyChart"]!.map((x) => MonthlyChart.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "monthlyChart": monthlyChart == null
        ? []
        : List<dynamic>.from(monthlyChart!.map((x) => x.toJson())),
  };
}

class MonthlyChart {
  String? month;
  int? income;
  int? expense;

  MonthlyChart({this.month, this.income, this.expense});

  factory MonthlyChart.fromJson(Map<String, dynamic> json) => MonthlyChart(
    month: json["month"],
    income: json["income"],
    expense: json["expense"],
  );

  Map<String, dynamic> toJson() => {
    "month": month,
    "income": income,
    "expense": expense,
  };
}
