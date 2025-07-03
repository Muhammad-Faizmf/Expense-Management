import 'package:expense_management/models/category_model.dart';
import 'package:expense_management/provider/expense_provider.dart';
import 'package:expense_management/services/hive_services.dart';
import 'package:expense_management/views/login.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:provider/provider.dart';

class DesktopDashboard extends StatelessWidget {
  DesktopDashboard({super.key});

  final List<CategoryModel> allCategories = [
    CategoryModel(id: 1, name: "Food", type: "expense"),
    CategoryModel(id: 2, name: "Travel", type: "expense"),
    CategoryModel(id: 3, name: "Rent", type: "expense"),
    CategoryModel(id: 4, name: "Utilities", type: "expense"),
    CategoryModel(id: 5, name: "Entertainment", type: "expense"),
    CategoryModel(id: 6, name: "Shopping", type: "expense"),
    CategoryModel(id: 7, name: "Medical", type: "expense"),
    CategoryModel(id: 8, name: "Salary", type: "income"),
    CategoryModel(id: 9, name: "Freelance", type: "income"),
    CategoryModel(id: 10, name: "Investment", type: "income"),
    CategoryModel(id: 11, name: "Gift", type: "income"),
    CategoryModel(id: 12, name: "Refund", type: "income"),
  ];

  @override
  Widget build(BuildContext context) {
    var provider = Provider.of<ExpenseProvider>(context);
    return Column(
      children: [
        // Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(color: Colors.blue[300]),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Expense Management",
                style: TextStyle(
                  fontSize: 20.0,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                spacing: 10.0,
                children: [
                  CircleAvatar(backgroundColor: Colors.white),
                  Text(
                    HiveService.getUserId().toString(),
                    style: TextStyle(
                      fontSize: 18.0,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      HiveService.deleteHiveData();
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                      );
                    },
                    icon: Icon(Icons.logout, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Main Content
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // Expense and Income Summary
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Colors.red[200],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Expenses',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Total: ${provider.userData?.expense == 0 ? "No Expense yet" : "Rs. ${provider.userData?.expense}"}',
                                style: TextStyle(
                                  fontSize: 16.0,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Colors.green[200],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Income',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Total: ${provider.userData?.income == 0 ? "No Income yet" : "Rs. ${provider.userData?.income}"}',
                                style: TextStyle(
                                  fontSize: 16.0,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Bar chart
                  provider.months.isEmpty
                      ? SizedBox.shrink()
                      : Container(
                          height: 300,
                          padding: EdgeInsets.all(16),
                          child: BarChart(
                            BarChartData(
                              barTouchData: BarTouchData(
                                enabled: true,
                                touchTooltipData: BarTouchTooltipData(
                                  getTooltipItem:
                                      (group, groupIndex, rod, rodIndex) {
                                        final isIncome =
                                            rod.color == Colors.green;
                                        final value = rod.toY.toStringAsFixed(
                                          0,
                                        );
                                        return BarTooltipItem(
                                          '${isIncome ? 'Income' : 'Expense'}\nRs. $value',
                                          const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        );
                                      },
                                ),
                              ),
                              alignment: BarChartAlignment.spaceAround,
                              maxY: provider.maxY,
                              barGroups: List.generate(provider.months.length, (
                                i,
                              ) {
                                return BarChartGroupData(
                                  x: i,
                                  barRods: [
                                    BarChartRodData(
                                      toY: provider.incomeData[i],
                                      color: Colors.green,
                                      width: 10,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    BarChartRodData(
                                      toY: provider.expenseData[i],
                                      color: Colors.red,
                                      width: 10,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ],
                                  barsSpace: 4,
                                );
                              }),
                              titlesData: FlTitlesData(
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) =>
                                        Text(provider.months[value.toInt()]),
                                  ),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 50.0,
                                  ),
                                ),
                              ),
                              gridData: FlGridData(show: true),
                              borderData: FlBorderData(
                                show: true,
                                border: Border.all(
                                  color: Colors.grey,
                                  width: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                  const SizedBox(height: 10),
                  Row(
                    spacing: 8.0,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        onTap: () {
                          final List<CategoryModel> incomeCategories =
                              allCategories
                                  .where((cat) => cat.type == "expense")
                                  .toList();
                          final TextEditingController titleController =
                              TextEditingController();
                          final TextEditingController amountController =
                              TextEditingController();

                          CategoryModel? selectedCategory;

                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return Dialog(
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(10),
                                  ),
                                ),
                                child: Container(
                                  width: MediaQuery.sizeOf(context).width * 0.4,
                                  // Hug height
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    30,
                                    20,
                                    30,
                                  ), // Padding
                                  color: Colors.white, // Background color
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Column(
                                        children: [
                                          // Title Input
                                          TextField(
                                            controller: titleController,
                                            decoration: InputDecoration(
                                              labelText: "Title",
                                            ),
                                          ),
                                          SizedBox(height: 5.0),
                                          // Amount Input
                                          TextField(
                                            controller: amountController,
                                            maxLength: 7,
                                            decoration: InputDecoration(
                                              labelText: "Amount",
                                            ),
                                            keyboardType: TextInputType.number,
                                            inputFormatters: [
                                              FilteringTextInputFormatter
                                                  .digitsOnly,
                                            ],
                                          ),
                                          SizedBox(height: 10.0),
                                          // Dropdown for Category
                                          StatefulBuilder(
                                            builder:
                                                (
                                                  BuildContext context,
                                                  void Function(void Function())
                                                  setState,
                                                ) {
                                                  return Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      border: Border.all(
                                                        color: Colors.grey,
                                                        width: 1.0,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            5,
                                                          ),
                                                    ),
                                                    child: DropdownButton<CategoryModel>(
                                                      isExpanded: true,
                                                      underline: SizedBox(),
                                                      hint: Text(
                                                        "Select Category",
                                                      ),
                                                      value: selectedCategory,
                                                      onChanged:
                                                          (
                                                            CategoryModel?
                                                            newValue,
                                                          ) {
                                                            setState(() {
                                                              selectedCategory =
                                                                  newValue;
                                                            });
                                                          },
                                                      items: incomeCategories.map((
                                                        category,
                                                      ) {
                                                        return DropdownMenuItem<
                                                          CategoryModel
                                                        >(
                                                          value: category,
                                                          child: Text(
                                                            category.name,
                                                          ),
                                                        );
                                                      }).toList(),
                                                    ),
                                                  );
                                                },
                                          ),
                                          SizedBox(height: 20.0),
                                          InkWell(
                                            onTap: () {
                                              if (titleController.text
                                                  .trim()
                                                  .isEmpty) {
                                                EasyLoading.showInfo(
                                                  "Title field is mandatory",
                                                );
                                                return;
                                              }
                                              if (amountController.text
                                                  .trim()
                                                  .isEmpty) {
                                                EasyLoading.showInfo(
                                                  "Amount field is mandatory",
                                                );
                                                return;
                                              }
                                              if (selectedCategory?.name ==
                                                  null) {
                                                EasyLoading.showInfo(
                                                  "Category field is mandatory",
                                                );
                                                return;
                                              }
                                              provider.addExpenseAndIncome(
                                                titleController.text.trim(),
                                                int.parse(
                                                  amountController.text.trim(),
                                                ),
                                                "expense",
                                                selectedCategory!.name
                                                    .toString(),
                                                context,
                                              );
                                            },
                                            child: Container(
                                              padding: EdgeInsets.all(7.0),
                                              decoration: BoxDecoration(
                                                color: Colors.red[400],
                                                borderRadius:
                                                    BorderRadius.circular(5.0),
                                              ),
                                              child: Text(
                                                "Add Expense",
                                                style: TextStyle(
                                                  fontSize: 14.0,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.all(7.0),
                          decoration: BoxDecoration(
                            color: Colors.red[400],
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                          child: Text(
                            "Add Expense",
                            style: TextStyle(
                              fontSize: 14.0,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          final TextEditingController titleController =
                              TextEditingController();
                          final TextEditingController amountController =
                              TextEditingController();

                          final List<CategoryModel> incomeCategories =
                              allCategories
                                  .where((cat) => cat.type == "income")
                                  .toList();

                          CategoryModel? selectedCategory;

                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return Dialog(
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(10),
                                  ),
                                ),
                                child: Container(
                                  width: MediaQuery.sizeOf(context).width * 0.4,
                                  // Hug height
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    30,
                                    20,
                                    30,
                                  ), // Padding
                                  color: Colors.white, // Background color
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Column(
                                        children: [
                                          // Title Input
                                          TextField(
                                            controller: titleController,
                                            decoration: InputDecoration(
                                              labelText: "Title",
                                            ),
                                          ),
                                          SizedBox(height: 5.0),
                                          // Amount Input
                                          TextField(
                                            controller: amountController,
                                            maxLength: 7,
                                            decoration: InputDecoration(
                                              labelText: "Amount",
                                            ),
                                            keyboardType: TextInputType.number,
                                            inputFormatters: [
                                              FilteringTextInputFormatter
                                                  .digitsOnly,
                                            ],
                                          ),
                                          SizedBox(height: 10.0),
                                          // Dropdown for Category
                                          StatefulBuilder(
                                            builder:
                                                (
                                                  BuildContext context,
                                                  void Function(void Function())
                                                  setState,
                                                ) {
                                                  return Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      border: Border.all(
                                                        color: Colors.grey,
                                                        width: 1.0,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            5,
                                                          ),
                                                    ),
                                                    child: DropdownButton<CategoryModel>(
                                                      isExpanded: true,

                                                      underline: SizedBox(),
                                                      hint: Text(
                                                        "Select Category",
                                                      ),
                                                      value: selectedCategory,
                                                      onChanged:
                                                          (
                                                            CategoryModel?
                                                            newValue,
                                                          ) {
                                                            setState(() {
                                                              selectedCategory =
                                                                  newValue;
                                                            });
                                                          },
                                                      items: incomeCategories.map((
                                                        category,
                                                      ) {
                                                        return DropdownMenuItem<
                                                          CategoryModel
                                                        >(
                                                          value: category,
                                                          child: Text(
                                                            category.name,
                                                          ),
                                                        );
                                                      }).toList(),
                                                    ),
                                                  );
                                                },
                                          ),
                                          SizedBox(height: 20.0),
                                          InkWell(
                                            onTap: () {
                                              if (titleController.text
                                                  .trim()
                                                  .isEmpty) {
                                                EasyLoading.showInfo(
                                                  "Title field is mandatory",
                                                );
                                                return;
                                              }
                                              if (amountController.text
                                                  .trim()
                                                  .isEmpty) {
                                                EasyLoading.showInfo(
                                                  "Amount field is mandatory",
                                                );
                                                return;
                                              }
                                              if (selectedCategory?.name ==
                                                  null) {
                                                EasyLoading.showInfo(
                                                  "Category field is mandatory",
                                                );
                                                return;
                                              }
                                              provider.addExpenseAndIncome(
                                                titleController.text.trim(),
                                                int.parse(
                                                  amountController.text.trim(),
                                                ),
                                                "income",
                                                selectedCategory!.name
                                                    .toString(),
                                                context,
                                              );
                                            },
                                            child: Container(
                                              padding: EdgeInsets.all(7.0),
                                              decoration: BoxDecoration(
                                                color: Colors.green[400],
                                                borderRadius:
                                                    BorderRadius.circular(5.0),
                                              ),
                                              child: Text(
                                                "Add Income",
                                                style: TextStyle(
                                                  fontSize: 14.0,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.all(7.0),
                          decoration: BoxDecoration(
                            color: Colors.green[400],
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                          child: Text(
                            "Add Income",
                            style: TextStyle(
                              fontSize: 14.0,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Expenses List
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Expenses',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(
                        height: 40.0,
                        width: MediaQuery.sizeOf(context).width * 0.2,
                        child: TextFormField(
                          cursorHeight: 15.0,
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 5.0,
                              horizontal: 10.0,
                            ),
                            border: OutlineInputBorder(),
                            hint: Text(
                              "Search expenses...",
                              style: TextStyle(fontSize: 12.0),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 8),
                  SizedBox(
                    height: 200.0,
                    child: Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 2,
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child:
                          provider.getExpenseModel == null ||
                              provider.getExpenseModel!.isEmpty
                          ? Center(child: Text("No Expenses yet."))
                          : ListView.builder(
                              itemCount: provider.getExpenseModel?.length ?? 0,
                              itemBuilder: (context, index) {
                                final reversedIndex =
                                    (provider.getExpenseModel!.length - 1) -
                                    index;
                                final expense =
                                    provider.getExpenseModel![reversedIndex];

                                return ListTile(
                                  title: Text(
                                    'Expense #$reversedIndex - ${expense.title}',
                                  ),
                                  subtitle: Text(
                                    'Category: ${expense.category} | Amount: Rs. ${expense.amount}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.edit_note),
                                        onPressed: () {
                                          TextEditingController
                                          titleController =
                                              TextEditingController(
                                                text: expense.title,
                                              );
                                          TextEditingController
                                          amountController =
                                              TextEditingController(
                                                text: expense.amount.toString(),
                                              );
                                          final List<CategoryModel>
                                          incomeCategories = allCategories
                                              .where(
                                                (cat) => cat.type == "expense",
                                              )
                                              .toList();

                                          CategoryModel selectedCategory =
                                              incomeCategories.firstWhere(
                                                (cat) =>
                                                    cat.name
                                                        .toLowerCase()
                                                        .trim() ==
                                                    expense.category!
                                                        .toLowerCase()
                                                        .trim(),
                                              );

                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return Dialog(
                                                shape:
                                                    const RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.only(
                                                            topLeft:
                                                                Radius.circular(
                                                                  10,
                                                                ),
                                                          ),
                                                    ),
                                                child: Container(
                                                  width:
                                                      MediaQuery.sizeOf(
                                                        context,
                                                      ).width *
                                                      0.4,
                                                  // Hug height
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                        20,
                                                        30,
                                                        20,
                                                        30,
                                                      ), // Padding
                                                  color: Colors
                                                      .white, // Background color
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Column(
                                                        children: [
                                                          // Title Input
                                                          TextField(
                                                            controller:
                                                                titleController,
                                                            decoration:
                                                                InputDecoration(
                                                                  labelText:
                                                                      "Title",
                                                                ),
                                                          ),
                                                          SizedBox(height: 5.0),
                                                          // Amount Input
                                                          TextField(
                                                            controller:
                                                                amountController,
                                                            maxLength: 7,
                                                            decoration:
                                                                InputDecoration(
                                                                  labelText:
                                                                      "Amount",
                                                                ),
                                                            keyboardType:
                                                                TextInputType
                                                                    .number,
                                                            inputFormatters: [
                                                              FilteringTextInputFormatter
                                                                  .digitsOnly,
                                                            ],
                                                          ),
                                                          SizedBox(
                                                            height: 10.0,
                                                          ),
                                                          // Dropdown for Category
                                                          StatefulBuilder(
                                                            builder:
                                                                (
                                                                  BuildContext
                                                                  context,
                                                                  void Function(
                                                                    void
                                                                    Function(),
                                                                  )
                                                                  setState,
                                                                ) {
                                                                  return Container(
                                                                    padding: EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          12,
                                                                    ),
                                                                    decoration: BoxDecoration(
                                                                      border: Border.all(
                                                                        color: Colors
                                                                            .grey,
                                                                        width:
                                                                            1.0,
                                                                      ),
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                            5,
                                                                          ),
                                                                    ),
                                                                    child:
                                                                        DropdownButton<
                                                                          CategoryModel
                                                                        >(
                                                                          isExpanded:
                                                                              true,
                                                                          underline:
                                                                              SizedBox(),
                                                                          hint: Text(
                                                                            "Select Category",
                                                                          ),
                                                                          value:
                                                                              selectedCategory,
                                                                          onChanged:
                                                                              (
                                                                                CategoryModel?
                                                                                newValue,
                                                                              ) {
                                                                                setState(
                                                                                  () {
                                                                                    selectedCategory = newValue!;
                                                                                  },
                                                                                );
                                                                              },
                                                                          items: incomeCategories.map((
                                                                            category,
                                                                          ) {
                                                                            return DropdownMenuItem<
                                                                              CategoryModel
                                                                            >(
                                                                              value: category,
                                                                              child: Text(
                                                                                category.name,
                                                                              ),
                                                                            );
                                                                          }).toList(),
                                                                        ),
                                                                  );
                                                                },
                                                          ),
                                                          SizedBox(
                                                            height: 20.0,
                                                          ),
                                                          InkWell(
                                                            onTap: () {
                                                              if (titleController
                                                                  .text
                                                                  .trim()
                                                                  .isEmpty) {
                                                                EasyLoading.showInfo(
                                                                  "Title field is mandatory",
                                                                );
                                                                return;
                                                              }
                                                              if (amountController
                                                                  .text
                                                                  .trim()
                                                                  .isEmpty) {
                                                                EasyLoading.showInfo(
                                                                  "Amount field is mandatory",
                                                                );
                                                                return;
                                                              }
                                                              provider.updateExpenseAndIncome(
                                                                expense.id
                                                                    .toString(),
                                                                titleController
                                                                    .text
                                                                    .trim(),
                                                                int.parse(
                                                                  amountController
                                                                      .text
                                                                      .trim(),
                                                                ),
                                                                "expense",
                                                                selectedCategory
                                                                    .name
                                                                    .toString(),
                                                                reversedIndex,
                                                                context,
                                                              );
                                                            },
                                                            child: Container(
                                                              padding:
                                                                  EdgeInsets.all(
                                                                    7.0,
                                                                  ),
                                                              decoration: BoxDecoration(
                                                                color: Colors
                                                                    .red[400],
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      5.0,
                                                                    ),
                                                              ),
                                                              child: Text(
                                                                "Update Expense",
                                                                style: TextStyle(
                                                                  fontSize:
                                                                      14.0,
                                                                  color: Colors
                                                                      .white,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed: () {
                                          provider.deleteExpenseAndIncome(
                                            expense.id!,
                                            "expense",
                                            reversedIndex,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Income List
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Income',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(
                        height: 40.0,
                        width: MediaQuery.sizeOf(context).width * 0.2,
                        child: TextFormField(
                          cursorHeight: 15.0,
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 5.0,
                              horizontal: 10.0,
                            ),
                            border: OutlineInputBorder(),
                            hint: Text(
                              "Search income...",
                              style: TextStyle(fontSize: 12.0),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),
                  SizedBox(
                    height: 200.0,
                    child: Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 2,
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child:
                          provider.getIncomeModel == null ||
                              provider.getIncomeModel!.isEmpty
                          ? Center(child: Text("No Income yet."))
                          : ListView.builder(
                              itemCount: provider.getIncomeModel?.length ?? 0,
                              itemBuilder: (context, index) {
                                final reversedIndex =
                                    (provider.getIncomeModel!.length - 1) -
                                    index;
                                final income =
                                    provider.getIncomeModel![reversedIndex];

                                return ListTile(
                                  title: Text(
                                    'Income #$reversedIndex - ${income.title}',
                                  ),
                                  subtitle: Text(
                                    'Category: ${income.category} | Amount: Rs. ${income.amount}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.edit_note),
                                        onPressed: () {
                                          TextEditingController
                                          titleController =
                                              TextEditingController(
                                                text: income.title,
                                              );
                                          TextEditingController
                                          amountController =
                                              TextEditingController(
                                                text: income.amount.toString(),
                                              );
                                          final List<CategoryModel>
                                          incomeCategories = allCategories
                                              .where(
                                                (cat) => cat.type == "income",
                                              )
                                              .toList();

                                          CategoryModel selectedCategory =
                                              incomeCategories.firstWhere(
                                                (cat) =>
                                                    cat.name
                                                        .toLowerCase()
                                                        .trim() ==
                                                    income.category!
                                                        .toLowerCase()
                                                        .trim(),
                                              );

                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return Dialog(
                                                shape:
                                                    const RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.only(
                                                            topLeft:
                                                                Radius.circular(
                                                                  10,
                                                                ),
                                                          ),
                                                    ),
                                                child: Container(
                                                  width:
                                                      MediaQuery.sizeOf(
                                                        context,
                                                      ).width *
                                                      0.4,
                                                  // Hug height
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                        20,
                                                        30,
                                                        20,
                                                        30,
                                                      ), // Padding
                                                  color: Colors
                                                      .white, // Background color
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Column(
                                                        children: [
                                                          // Title Input
                                                          TextField(
                                                            controller:
                                                                titleController,
                                                            decoration:
                                                                InputDecoration(
                                                                  labelText:
                                                                      "Title",
                                                                ),
                                                          ),
                                                          SizedBox(height: 5.0),
                                                          // Amount Input
                                                          TextField(
                                                            controller:
                                                                amountController,
                                                            maxLength: 7,
                                                            decoration:
                                                                InputDecoration(
                                                                  labelText:
                                                                      "Amount",
                                                                ),
                                                            keyboardType:
                                                                TextInputType
                                                                    .number,
                                                            inputFormatters: [
                                                              FilteringTextInputFormatter
                                                                  .digitsOnly,
                                                            ],
                                                          ),
                                                          SizedBox(
                                                            height: 10.0,
                                                          ),
                                                          // Dropdown for Category
                                                          StatefulBuilder(
                                                            builder:
                                                                (
                                                                  BuildContext
                                                                  context,
                                                                  void Function(
                                                                    void
                                                                    Function(),
                                                                  )
                                                                  setState,
                                                                ) {
                                                                  return Container(
                                                                    padding: EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          12,
                                                                    ),
                                                                    decoration: BoxDecoration(
                                                                      border: Border.all(
                                                                        color: Colors
                                                                            .grey,
                                                                        width:
                                                                            1.0,
                                                                      ),
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                            5,
                                                                          ),
                                                                    ),
                                                                    child:
                                                                        DropdownButton<
                                                                          CategoryModel
                                                                        >(
                                                                          isExpanded:
                                                                              true,
                                                                          underline:
                                                                              SizedBox(),
                                                                          hint: Text(
                                                                            "Select Category",
                                                                          ),
                                                                          value:
                                                                              selectedCategory,
                                                                          onChanged:
                                                                              (
                                                                                CategoryModel?
                                                                                newValue,
                                                                              ) {
                                                                                setState(
                                                                                  () {
                                                                                    selectedCategory = newValue!;
                                                                                  },
                                                                                );
                                                                              },
                                                                          items: incomeCategories.map((
                                                                            category,
                                                                          ) {
                                                                            return DropdownMenuItem<
                                                                              CategoryModel
                                                                            >(
                                                                              value: category,
                                                                              child: Text(
                                                                                category.name,
                                                                              ),
                                                                            );
                                                                          }).toList(),
                                                                        ),
                                                                  );
                                                                },
                                                          ),
                                                          SizedBox(
                                                            height: 20.0,
                                                          ),
                                                          InkWell(
                                                            onTap: () {
                                                              if (titleController
                                                                  .text
                                                                  .trim()
                                                                  .isEmpty) {
                                                                EasyLoading.showInfo(
                                                                  "Title field is mandatory",
                                                                );
                                                                return;
                                                              }
                                                              if (amountController
                                                                  .text
                                                                  .trim()
                                                                  .isEmpty) {
                                                                EasyLoading.showInfo(
                                                                  "Amount field is mandatory",
                                                                );
                                                                return;
                                                              }
                                                              provider.updateExpenseAndIncome(
                                                                income.id
                                                                    .toString(),
                                                                titleController
                                                                    .text
                                                                    .trim(),
                                                                int.parse(
                                                                  amountController
                                                                      .text
                                                                      .trim(),
                                                                ),
                                                                "income",
                                                                selectedCategory
                                                                    .name
                                                                    .toString(),
                                                                reversedIndex,
                                                                context,
                                                              );
                                                            },
                                                            child: Container(
                                                              padding:
                                                                  EdgeInsets.all(
                                                                    7.0,
                                                                  ),
                                                              decoration: BoxDecoration(
                                                                color: Colors
                                                                    .green[400],
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      5.0,
                                                                    ),
                                                              ),
                                                              child: Text(
                                                                "Update Income",
                                                                style: TextStyle(
                                                                  fontSize:
                                                                      14.0,
                                                                  color: Colors
                                                                      .white,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed: () {
                                          provider.deleteExpenseAndIncome(
                                            income.id!,
                                            "income",
                                            reversedIndex,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
