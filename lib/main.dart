import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const LoginPage(),
    );
  }
}

/*登入頁 */
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final userController = TextEditingController();
  final passController = TextEditingController();

  @override
  void initState() {
    super.initState();
    initDefaultAccount();
  }

  Future<void> initDefaultAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final users = prefs.getString('users');
    if (users == null) {
      final map = {
        "test": "test1234",
      };
      await prefs.setString('users', jsonEncode(map));
    }
  }

  void login() async {
    final user = userController.text.trim();
    final pass = passController.text.trim();
    if (user.isEmpty || pass.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final usersData = prefs.getString('users');
    if (usersData == null) return;

    final Map<String, dynamic> users = jsonDecode(usersData);

    if (!users.containsKey(user) || users[user] != pass) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('錯誤'),
          content: const Text('帳號或密碼錯誤'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('好'),
            ),
          ],
        ),
      );
      return;
    }

    await prefs.setString('user', user);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AccountPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6F78D8),
      body: Center(
        child: Container(
          width: 380,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '登入',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: userController,
                decoration: const InputDecoration(
                  labelText: '帳號 (預設 test)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: passController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: '密碼 (預設 test1234)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: login,
                  child: const Text('登入'),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterPage()),
                    );
                  },
                  child: const Text(
                    '建立帳號',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/*註冊頁 */
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final userController = TextEditingController();
  final passController = TextEditingController();
  final confirmController = TextEditingController();

  bool isValidPassword(String p) {
    if (p.length < 4 || p.length > 8) return false;
    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(p);
    final hasNumber = RegExp(r'[0-9]').hasMatch(p);
    return hasLetter && hasNumber;
  }

  void register() async {
    final user = userController.text.trim();
    final pass = passController.text.trim();
    final confirm = confirmController.text.trim();

    if (user.isEmpty || pass.isEmpty || confirm.isEmpty) return;

    if (!isValidPassword(pass)) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('錯誤'),
          content: const Text('密碼需為 4~8 碼英數混合'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('好'),
            ),
          ],
        ),
      );
      return;
    }

    if (pass != confirm) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('錯誤'),
          content: const Text('兩次密碼不一致'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('好'),
            ),
          ],
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final usersData = prefs.getString('users');
    final Map<String, dynamic> users =
    usersData == null ? {} : jsonDecode(usersData);

    if (users.containsKey(user)) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('錯誤'),
          content: const Text('帳號已存在'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('好'),
            ),
          ],
        ),
      );
      return;
    }

    users[user] = pass;
    await prefs.setString('users', jsonEncode(users));

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('成功'),
        content: const Text('註冊成功'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('好'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6F78D8),
      body: Center(
        child: Container(
          width: 380,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '註冊帳號',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: userController,
                decoration: const InputDecoration(
                  labelText: '帳號',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: passController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: '密碼 (4~8碼英數混合)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: '確認密碼',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: register,
                  child: const Text('註冊'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
/* 記帳頁*/
class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final itemController = TextEditingController();
  final amountController = TextEditingController();
  bool isExpense = true;
  String category = '食';
  String user = '';
  List<Map<String, dynamic>> records = [];
  final categories = ['食', '衣', '住', '行', '育', '樂', '其他'];
  bool showExpenseRecords = true;

  List<Map<String, dynamic>> get filteredRecords {
    return records
        .where((r) => (r['isExpense'] as bool) == showExpenseRecords)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    user = prefs.getString('user') ?? '';
    final data = prefs.getString('records_$user');
    if (data != null) {
      records = List<Map<String, dynamic>>.from(jsonDecode(data));
    }
    setState(() {});
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('records_$user', jsonEncode(records));
  }

  int get totalAmount {
    int sum = 0;
    for (var r in records) {
      sum += r['isExpense']
          ? -(r['amount'] as int)
          : (r['amount'] as int);
    }
    return sum;
  }

  void addRecord() {
    final amount = int.tryParse(amountController.text);
    if (itemController.text.isEmpty || amount == null) return;
    setState(() {
      records.add({
        'item': itemController.text,
        'amount': amount,
        'isExpense': isExpense,
        'category': isExpense ? category : '收入',
        'time': DateTime.now().toString().substring(0, 16),
      });
    });
    saveData();
    itemController.clear();
    amountController.clear();
  }

  void deleteRecord(int index) {
    setState(() => records.removeAt(index));
    saveData();
  }

  void editRecord(int index) {
    final r = records[index];
    itemController.text = r['item'];
    amountController.text = r['amount'].toString();
    isExpense = r['isExpense'];
    category = (r['category'] == '收入') ? '食' : r['category'];
    setState(() => records.removeAt(index));
  }

  void logout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        content: const Text('請問您真的要退出了嗎?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('否'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
              );
            },
            child: const Text('是'),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xFF6F78D8),
        body: Center(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.85,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: SingleChildScrollView(
              child: Column(
                children: [
              Row(
              children: [
              Expanded(
              child: Text(
                '記帳系統 ($user)',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            GestureDetector(
              onTap: logout,
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey,
                ),
                child: const Center(
                  child: Text(
                    'X',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            ],
          ),
          const SizedBox(height: 20),
                  buildSection(
                    title: '新增記帳',
                    child: Column(
                      children: [
                        buildInput(itemController, '項目'),
                        const SizedBox(height: 8),
                        buildInput(amountController, '金額'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: RadioListTile<bool>(
                                title: const Text('支出'),
                                value: true,
                                groupValue: isExpense,
                                onChanged: (v) =>
                                    setState(() => isExpense = v!),
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<bool>(
                                title: const Text('收入'),
                                value: false,
                                groupValue: isExpense,
                                onChanged: (v) =>
                                    setState(() => isExpense = v!),
                              ),
                            ),
                          ],
                        ),
                        if (isExpense) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: categories.map((c) {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Radio<String>(
                                    value: c,
                                    groupValue: category,
                                    onChanged: (v) =>
                                        setState(() => category = v!),
                                  ),
                                  Text(c),
                                ],
                              );
                            }).toList(),
                          ),
                        ],
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: addRecord,
                            child: const Text('新增 / 儲存'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  buildSection(
                    title: '分類統計',
                    child: SizedBox(
                      height: 220,
                      child: PieChart(
                        PieChartData(sections: pieData),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  buildSection(
                    title: '本月總覽 ($currentMonthLabel)',
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _miniStatCard(
                                title: '收入',
                                value: '+$monthIncome',
                                icon: Icons.arrow_upward,
                                iconColor: Colors.green,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _miniStatCard(
                                title: '支出',
                                value: '-$monthExpense',
                                icon: Icons.arrow_downward,
                                iconColor: Colors.red,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _miniStatCard(
                                title: '結餘',
                                value: monthNet >= 0
                                    ? '+$monthNet'
                                    : '$monthNet',
                                icon: Icons.account_balance_wallet,
                                iconColor: monthNet >= 0
                                    ? Colors.blue
                                    : Colors.red,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Text(
                              '儲蓄率',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: LinearProgressIndicator(
                                  value: monthSavingsRate),
                            ),
                            const SizedBox(width: 10),
                            Text(
                                '${(monthSavingsRate * 100).toStringAsFixed(0)}%'),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.star, size: 18),
                            const SizedBox(width: 8),
                            const Text(
                              '本月最大支出分類：',
                              style:
                              TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                topExpenseCategoryThisMonth,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  buildSection(
                    title: '記帳紀錄',
                    child: Column(
                      children: [
                        Center(
                          child: ToggleButtons(
                            borderRadius: BorderRadius.circular(10),
                            constraints: const BoxConstraints(
                              minHeight: 32,
                              minWidth: 64,
                            ),
                            isSelected: [
                              showExpenseRecords,
                              !showExpenseRecords
                            ],
                            onPressed: (i) {
                              setState(() {
                                showExpenseRecords = (i == 0);
                              });
                            },
                            children: const [
                              Padding(
                                padding:
                                EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  '支出',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                              Padding(
                                padding:
                                EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  '收入',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Column(
                          children: List.generate(filteredRecords.length,
                                  (index) {
                                final r = filteredRecords[index];
                                final originalIndex = records.indexOf(r);
                                return ListTile(
                                  dense: true,
                                  visualDensity: const VisualDensity(
                                    horizontal: -2,
                                    vertical: -2,
                                  ),
                                  contentPadding:
                                  const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  title: Text(
                                    '${r['item']} (${r['category']})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    r['time'],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  leading: Icon(
                                    r['isExpense']
                                        ? Icons.remove
                                        : Icons.add,
                                    color: r['isExpense']
                                        ? Colors.red
                                        : Colors.green,
                                    size: 18,
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${r['isExpense'] ? '-' : '+'}${r['amount']}',
                                        style:
                                        const TextStyle(fontSize: 12),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit,
                                            size: 18),
                                        onPressed: () =>
                                            editRecord(originalIndex),
                                        padding: EdgeInsets.zero,
                                        constraints:
                                        const BoxConstraints(),
                                      ),
                                      const SizedBox(width: 6),
                                      IconButton(
                                        icon: const Icon(Icons.delete,
                                            size: 18),
                                        onPressed: () =>
                                            deleteRecord(originalIndex),
                                        padding: EdgeInsets.zero,
                                        constraints:
                                        const BoxConstraints(),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    );
  }
  /*分類統計*/
  final Map<String, Color> categoryColors = const {
    '食': Colors.orange,
    '衣': Colors.teal,
    '住': Colors.brown,
    '行': Colors.blue,
    '育': Colors.indigo,
    '樂': Colors.pink,
    '其他': Colors.purple,
  };

  Map<String, double> get categorySummary {
    final map = <String, double>{};
    for (var r in records) {
      if (!r['isExpense']) continue;
      final cat = r['category'] as String;
      final amt = (r['amount'] as num).toDouble();
      map[cat] = (map[cat] ?? 0) + amt;
    }
    return map;
  }

  List<PieChartSectionData> get pieData {
    final summary = categorySummary;
    final total = summary.values.fold<double>(0, (a, b) => a + b);
    if (total == 0) return [];
    return summary.entries.map((e) {
      final percent = (e.value / total) * 100;
      final color = categoryColors[e.key] ?? Colors.grey;
      return PieChartSectionData(
        value: e.value,
        title: '${e.key}(${percent.toStringAsFixed(0)}%)',
        radius: 60,
        color: color,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  /* 本月收入/支出/結餘區塊 */
  DateTime? _parseRecordTime(String s) {
    if (s.length == 16) {
      return DateTime.tryParse('$s:00');
    }
    return DateTime.tryParse(s);
  }

  List<Map<String, dynamic>> get monthRecords {
    final now = DateTime.now();
    return records.where((r) {
      final t = _parseRecordTime(r['time'] as String);
      return t != null && t.year == now.year && t.month == now.month;
    }).toList();
  }

  int get monthIncome {
    int sum = 0;
    for (var r in monthRecords) {
      if (r['isExpense'] == false) sum += (r['amount'] as int);
    }
    return sum;
  }

  int get monthExpense {
    int sum = 0;
    for (var r in monthRecords) {
      if (r['isExpense'] == true) sum += (r['amount'] as int);
    }
    return sum;
  }

  int get monthNet => monthIncome - monthExpense;

  String get topExpenseCategoryThisMonth {
    final map = <String, int>{};
    for (var r in monthRecords) {
      if (r['isExpense'] != true) continue;
      final cat = r['category'] as String;
      final amt = r['amount'] as int;
      map[cat] = (map[cat] ?? 0) + amt;
    }
    if (map.isEmpty) return '—';
    final top = map.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return '${top.key} (${top.value})';
  }

  double get monthSavingsRate {
    if (monthIncome <= 0) return 0;
    final rate = monthNet / monthIncome;
    if (rate.isNaN || rate.isInfinite) return 0;
    return rate.clamp(0, 1);
  }

  String get currentMonthLabel {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  Widget _miniStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
          ),
        ],
      ),
    );
  }

  Widget buildSection({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget buildInput(TextEditingController c, String label) {
    return TextField(
      controller: c,
      keyboardType:
      label == '金額' ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
