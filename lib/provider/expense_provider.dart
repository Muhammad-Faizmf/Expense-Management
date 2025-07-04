import 'dart:convert';
import 'dart:math';

import 'package:expense_management/models/expense_model.dart';
import 'package:expense_management/services/hive_services.dart';
import 'package:expense_management/main.dart';
import 'package:expense_management/models/monthly_chart_model.dart';
import 'package:expense_management/models/user_data_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:http/http.dart' as http;

class ExpenseProvider extends ChangeNotifier {
  LoginDetails? userData;
  List<ExpenseAndIncome>? getIncomeModel;
  List<ExpenseAndIncome>? getExpenseModel;
  List<MonthlyChart>? monthlyChartModel;

  final List<String> months = [];
  final List<double> incomeData = [];
  final List<double> expenseData = [];

  double maxIncome = 0;
  double maxExpense = 0;
  double maxY = 0;

  getMonthlyExpenseAndIncome() async {
    months.clear();
    incomeData.clear();
    expenseData.clear();
    EasyLoading.show(status: "Getting monthly expense and income...");
    Map<String, String> requestHeaders = {
      'Accept': 'application/json',
      "authorization": "bearer ${HiveService.getToken()}",
    };

    var uri = Uri.parse(
      "http://172.17.1.78:4000/transaction/getMonthlySummary?userId=${HiveService.getUserId()}",
    );

    try {
      var response = await http
          .get(uri, headers: requestHeaders)
          .timeout(const Duration(seconds: 5));

      final decode = jsonDecode(response.body);
      if (response.statusCode == 200) {
        for (var item in decode['monthlyChart']) {
          months.add(item['month']);
          incomeData.add((item['income'] as num).toDouble());
          expenseData.add((item['expense'] as num).toDouble());
        }
        maxIncome = incomeData.reduce(max);
        maxExpense = expenseData.reduce(max);
        maxY = (max(maxIncome, maxExpense) * 1.1).ceilToDouble();
        EasyLoading.showInfo(decode['message']);
      } else if (response.statusCode == 409) {
        EasyLoading.showInfo(decode['error']);
      } else {
        EasyLoading.showInfo(decode["message"] ?? "Server error occurred.");
      }
    } catch (e) {
      EasyLoading.showInfo("Error: ${e.toString()}");
    } finally {
      EasyLoading.dismiss();
    }

    notifyListeners();
  }

  registerUser(String userId, String password) async {
    EasyLoading.show(status: "registering user...");
    Map<String, String> requestHeaders = {'Accept': 'application/json'};

    var uri = Uri.parse("http://172.17.1.78:4000/register");

    try {
      var response = await http
          .post(
            uri,
            headers: requestHeaders,
            body: {"userId": userId, "password": password},
          )
          .timeout(const Duration(seconds: 5));

      final decode = jsonDecode(response.body);
      if (response.statusCode == 201) {
        EasyLoading.showInfo(decode['message']);
      } else if (response.statusCode == 409) {
        EasyLoading.showInfo(decode['error']);
      } else {
        EasyLoading.showInfo(decode["message"] ?? "Server error occurred.");
      }
    } catch (e) {
      EasyLoading.showInfo("Error: ${e.toString()}");
    } finally {
      EasyLoading.dismiss();
    }
  }

  loginUser(String userId, String password, context) async {
    EasyLoading.show(status: "logging user...");
    Map<String, String> requestHeaders = {'Accept': 'application/json'};

    var uri = Uri.parse("http://172.17.1.78:4000/login");

    try {
      var response = await http
          .post(
            uri,
            headers: requestHeaders,
            body: {"userId": userId, "password": password},
          )
          .timeout(const Duration(seconds: 5));

      final decode = jsonDecode(response.body);
      if (response.statusCode == 200) {
        userData = userDataFromJson(response.body).loginDetails;
        EasyLoading.showInfo(decode['message']);
        HiveService.setLogin(true);
        HiveService.setUserId(decode["LoginDetails"]['userId']);
        HiveService.setToken(decode['token']);

        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DashboardScreen()),
        );
      } else if (response.statusCode == 401) {
        EasyLoading.showInfo(
          "Exception ${response.statusCode.toString()}: ${decode['error']}",
        );
      } else if (response.statusCode == 500) {
        EasyLoading.showInfo(
          "Exception ${response.statusCode.toString()}: ${decode['error']}",
        );
      } else {
        EasyLoading.showInfo(decode["message"] ?? "Server error occurred.");
      }
    } catch (e) {
      EasyLoading.showInfo("Error: ${e.toString()}");
    } finally {
      EasyLoading.dismiss();
    }
    notifyListeners();
  }

  getIncome() async {
    EasyLoading.show(status: "Getting incomes...");
    Map<String, String> requestHeaders = {
      'Accept': 'application/json',
      "authorization": "bearer ${HiveService.getToken()}",
    };

    var uri = Uri.parse(
      "http://172.17.1.78:4000/transaction/getTransaction?userId=${HiveService.getUserId()}",
    );

    try {
      var response = await http
          .get(uri, headers: requestHeaders)
          .timeout(const Duration(seconds: 5));

      final decode = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final allData = expenseModelFromJson(response.body).expenseAndIncome;

        // for expense and income
        userData = LoginDetails(
          expense: decode['expense'],
          income: decode['income'],
        );

        // Filter only those with type "income"
        getIncomeModel = allData!.where((e) => e.type == "income").toList();
        getExpenseModel = allData.where((e) => e.type == "expense").toList();
      } else if (response.statusCode == 401) {
        EasyLoading.showInfo(
          "Exception ${response.statusCode.toString()}:  ${decode['message']}",
        );
      } else {
        EasyLoading.showInfo(decode["message"] ?? "Server error occurred.");
      }
    } catch (e) {
      EasyLoading.showInfo("Error: ${e.toString()}");
    } finally {
      EasyLoading.dismiss();
    }
    notifyListeners();
  }

  addExpenseAndIncome(
    String title,
    int amount,
    String type,
    String typeName,
    BuildContext context,
  ) async {
    EasyLoading.show(status: "Adding $type...");
    Map<String, String> requestHeaders = {
      'Accept': 'application/json',
      "authorization": "bearer ${HiveService.getToken()}",
    };

    var uri = Uri.parse("http://172.17.1.78:4000/transaction/addTransaction");

    try {
      var response = await http
          .post(
            uri,
            headers: requestHeaders,
            body: {
              "userId": HiveService.getUserId().toString(),
              "title": title,
              "amount": amount.toString(),
              "category": typeName,
              "type": type,
            },
          )
          .timeout(const Duration(seconds: 5));

      final decode = jsonDecode(response.body);
      if (response.statusCode == 201) {
        EasyLoading.showInfo(decode['message']);
        if (type == "expense") {
          getExpenseModel!.add(
            ExpenseAndIncome(
              id: decode['expenseAndIncome']['_id'],
              userId: decode['expenseAndIncome']['userId'],
              title: decode['expenseAndIncome']['title'],
              amount: decode['expenseAndIncome']['amount'],
              type: decode['expenseAndIncome']['type'],
              category: decode['expenseAndIncome']['category'],
              date: DateTime.now(),
              v: decode['expenseAndIncome']['__v'],
            ),
          );

          userData?.expense = userData!.expense! + amount;
        }
        if (type == "income") {
          getIncomeModel!.add(
            ExpenseAndIncome(
              id: decode['expenseAndIncome']['_id'],
              userId: decode['expenseAndIncome']['userId'],
              title: decode['expenseAndIncome']['title'],
              amount: decode['expenseAndIncome']['amount'],
              type: decode['expenseAndIncome']['type'],
              category: decode['expenseAndIncome']['category'],
              date: DateTime.now(),
              v: decode['expenseAndIncome']['__v'],
            ),
          );
          userData!.income = userData!.income! + amount;
        }
        Navigator.pop(context);
        getMonthlyExpenseAndIncome();
      } else if (response.statusCode == 409) {
        EasyLoading.showInfo(decode['message']);
      } else if (response.statusCode == 401) {
        EasyLoading.showInfo(decode['message']);
      } else {
        EasyLoading.showInfo(decode["message"] ?? "Server error occurred.");
      }
    } catch (e) {
      EasyLoading.showInfo("Error: ${e.toString()}");
    } finally {
      EasyLoading.dismiss();
    }
    notifyListeners();
  }

  updateExpenseAndIncome(
    String id,
    String title,
    int amount,
    String type,
    String typeName,
    int index,
    BuildContext context,
  ) async {
    EasyLoading.show(status: "Updating $type...");
    Map<String, String> requestHeaders = {
      'Accept': 'application/json',
      "authorization": "bearer ${HiveService.getToken()}",
    };

    var uri = Uri.parse(
      "http://172.17.1.78:4000/transaction/updateTransaction?id=$id",
    );

    try {
      var response = await http
          .put(
            uri,
            headers: requestHeaders,
            body: {
              "userId": HiveService.getUserId().toString(),
              "title": title,
              "amount": amount.toString(),
              "category": typeName,
              "type": type,
            },
          )
          .timeout(const Duration(seconds: 5));

      final decode = jsonDecode(response.body);
      if (response.statusCode == 200) {
        int newAmount =
            int.tryParse(decode['expenseAndIncome']['amount'].toString()) ?? 0;

        if (type == "expense") {
          int oldAmount = getExpenseModel![index].amount ?? 0;

          // Update title and category
          getExpenseModel![index].title = decode['expenseAndIncome']['title'];
          getExpenseModel![index].category =
              decode['expenseAndIncome']['category'];

          // Update amount in model
          getExpenseModel![index].amount = newAmount;

          // Update userData
          userData!.expense = userData!.expense! - oldAmount + newAmount;
        }
        if (type == "income") {
          int oldAmount = getIncomeModel![index].amount ?? 0;

          // Update title and category
          getIncomeModel![index].title = decode['expenseAndIncome']['title'];
          getIncomeModel![index].category =
              decode['expenseAndIncome']['category'];

          // Update amount in model
          getIncomeModel![index].amount = newAmount;

          // Update userData
          userData!.income = userData!.income! - oldAmount + newAmount;
        }
        getMonthlyExpenseAndIncome();
        Navigator.pop(context);
      } else if (response.statusCode == 409) {
        EasyLoading.showInfo(decode['message']);
      } else if (response.statusCode == 401) {
        EasyLoading.showInfo(decode['message']);
      } else {
        EasyLoading.showInfo(decode["message"] ?? "Server error occurred.");
      }
      EasyLoading.showInfo(decode['message']);
    } catch (e) {
      EasyLoading.showInfo("Error: ${e.toString()}");
    } finally {
      EasyLoading.dismiss();
    }
    notifyListeners();
  }

  deleteExpenseAndIncome(String id, String type, int index) async {
    EasyLoading.show(status: "Deleting $type...");
    Map<String, String> requestHeaders = {
      'Accept': 'application/json',
      "authorization": "bearer ${HiveService.getToken()}",
    };

    var uri = Uri.parse(
      "http://172.17.1.78:4000/transaction/deleteTransaction?id=$id",
    );

    try {
      var response = await http
          .delete(
            uri,
            headers: requestHeaders,
            body: {"userId": HiveService.getUserId().toString(), "type": type},
          )
          .timeout(const Duration(seconds: 5));

      final decode = jsonDecode(response.body);
      if (response.statusCode == 200) {
        int deleteAmount =
            int.tryParse(decode['expenseAndIncome']['amount'].toString()) ?? 0;

        if (type == "expense") {
          // Removing data
          getExpenseModel!.removeAt(index);

          // Delete amount
          userData!.expense = userData!.expense! - deleteAmount;
        }
        if (type == "income") {
          // Removing data
          getIncomeModel!.removeAt(index);

          // Delete amount
          userData!.income = userData!.income! - deleteAmount;
        }
        getMonthlyExpenseAndIncome();
      } else if (response.statusCode == 409) {
        EasyLoading.showInfo(decode['message']);
      } else if (response.statusCode == 401) {
        EasyLoading.showInfo(decode['message']);
      } else {
        EasyLoading.showInfo(decode["message"] ?? "Server error occurred.");
      }
      EasyLoading.showInfo(decode['message']);
    } catch (e) {
      EasyLoading.showInfo("Error: ${e.toString()}");
    } finally {
      EasyLoading.dismiss();
    }
    notifyListeners();
  }
}
