import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const MyApp());
}


class AppColors {
  static const Color deepBlue = Color(0xFF0259DD);
  static const Color lightBlue = Color(0xFF84AFFB);
  static const Color orange = Color(0xFFFF6648);
  static const Color peach = Color(0xFFFFE1D7);
}


class Account {
  final String id;
  final String name;
  Account({required this.id, required this.name});
}


class Transaction {
  final String id;
  final String title;
  final int amount;
  final DateTime date;
  final String accountId;

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.accountId,
  });
}


class UserProfile {
  String name;
  String bio;
  int avatarColorIndex;

  UserProfile({
    this.name = 'Victoria',
    this.bio = '努力存錢買快樂！',
    this.avatarColorIndex = 0,
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _languageCode = 'zh';

  void _changeLanguage(String code) {
    setState(() {
      _languageCode = code;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: _languageCode == 'zh' ? '我的記帳本' : 'My Expense Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.deepBlue,
          primary: AppColors.deepBlue,
          secondary: AppColors.orange,
          surface: Colors.white,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.deepBlue,
          foregroundColor: Colors.white,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          selectedItemColor: AppColors.deepBlue,
          unselectedItemColor: Colors.grey,
        ),
      ),
      home: MainScaffold(languageCode: _languageCode, onLanguageChanged: _changeLanguage),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScaffold extends StatefulWidget {
  final String languageCode;
  final Function(String) onLanguageChanged;

  const MainScaffold({
    super.key,
    required this.languageCode,
    required this.onLanguageChanged
  });

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;
  int _monthlyLimit = 3000;

  // ★ 使用者資料狀態
  UserProfile _userProfile = UserProfile();

  List<Account> _accounts = [
    Account(id: '1', name: '現金'),
    Account(id: '2', name: '銀行卡'),
  ];

  String _currentAccountId = '1';

  final List<Transaction> _transactions = [
    Transaction(id: 't1', title: '午餐', amount: 120, date: DateTime.now(), accountId: '1'),
    Transaction(id: 't2', title: '遊戲課金', amount: 290, date: DateTime.now(), accountId: '2'),
    Transaction(id: 't3', title: '運動飲料', amount: 35, date: DateTime.now(), accountId: '1'),
  ];

  void _addNewTransaction(String title, int amount, String accountId) {
    setState(() {
      _transactions.insert(
        0,
        Transaction(
          id: DateTime.now().toString(),
          title: title,
          amount: amount,
          date: DateTime.now(),
          accountId: accountId,
        ),
      );
    });
  }

  void _deleteTransaction(String id) {
    setState(() {
      _transactions.removeWhere((tx) => tx.id == id);
    });
  }

  void _addAccount(String name) {
    setState(() {
      _accounts.add(Account(id: DateTime.now().toString(), name: name));
    });
  }

  void _deleteAccount(String id) {
    if (_accounts.length <= 1) return;
    setState(() {
      _accounts.removeWhere((acc) => acc.id == id);
      if (_currentAccountId == id) {
        _currentAccountId = _accounts.first.id;
      }
    });
  }

  void _updateBudgetLimit(int newLimit) {
    setState(() {
      _monthlyLimit = newLimit;
    });
  }


  void _updateUserProfile(String name, String bio, int colorIndex) {
    setState(() {
      _userProfile.name = name;
      _userProfile.bio = bio;
      _userProfile.avatarColorIndex = colorIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isZh = widget.languageCode == 'zh';

    final currentAccountTransactions = _transactions
        .where((tx) => tx.accountId == _currentAccountId)
        .toList();

    final List<Widget> pages = [
      HomePage(
        records: currentAccountTransactions,
        allAccounts: _accounts,
        currentAccountId: _currentAccountId,
        onAccountChanged: (id) => setState(() => _currentAccountId = id!),
        onDelete: _deleteTransaction,
        monthlyLimit: _monthlyLimit,
        onUpdateLimit: _updateBudgetLimit,
        isZh: isZh,
      ),
      AddPage(
        onSubmit: _addNewTransaction,
        accounts: _accounts,
        currentAccountId: _currentAccountId,
        isZh: isZh,
      ),
      ProfilePage(
        isZh: isZh,
        currentLanguage: widget.languageCode,
        onLanguageChanged: widget.onLanguageChanged,
        accounts: _accounts,
        onAddAccount: _addAccount,
        onDeleteAccount: _deleteAccount,

        userProfile: _userProfile,
        onUpdateProfile: _updateUserProfile,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentIndex == 0 ? (isZh ? '收支儀表板' : 'Dashboard') :
          _currentIndex == 1 ? (isZh ? '新增記帳' : 'Add Record') :
          (isZh ? '個人設定' : 'Settings'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: AppColors.orange,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.speed), label: isZh ? '總覽' : 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle), label: isZh ? '記帳' : 'Add'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: isZh ? '我的' : 'Me'),
        ],
      ),
    );
  }
}



class HomePage extends StatelessWidget {
  final List<Transaction> records;
  final List<Account> allAccounts;
  final String currentAccountId;
  final ValueChanged<String?> onAccountChanged;
  final Function(String) onDelete;
  final int monthlyLimit;
  final Function(int) onUpdateLimit;
  final bool isZh;

  const HomePage({super.key, required this.records, required this.allAccounts, required this.currentAccountId, required this.onAccountChanged, required this.onDelete, required this.monthlyLimit, required this.onUpdateLimit, required this.isZh});

  void _showLimitDialog(BuildContext context) {
    final controller = TextEditingController(text: monthlyLimit.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isZh ? '設定本月預算上限' : 'Set Monthly Budget'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: isZh ? '金額' : 'Amount', border: OutlineInputBorder(), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.orange))),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(isZh ? '取消' : 'Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(onPressed: () { final newLimit = int.tryParse(controller.text); if (newLimit != null && newLimit > 0) onUpdateLimit(newLimit); Navigator.pop(ctx); }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.deepBlue, foregroundColor: Colors.white), child: Text(isZh ? '確定' : 'OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalAmount = records.fold(0, (sum, item) => sum + item.amount);
    double progress = monthlyLimit > 0 ? (totalAmount / monthlyLimit) : 0.0;
    Color gaugeColor = progress > 1.0 ? Colors.red : AppColors.orange;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: AppColors.lightBlue.withOpacity(0.2),
          child: Row(
            children: [
              Icon(Icons.wallet, color: AppColors.deepBlue),
              const SizedBox(width: 10),
              Text(isZh ? "目前檢視：" : "Viewing: ", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.deepBlue)),
              Expanded(
                child: DropdownButton<String>(
                  value: currentAccountId,
                  isExpanded: true,
                  underline: Container(),
                  iconEnabledColor: AppColors.deepBlue,
                  onChanged: onAccountChanged,
                  items: allAccounts.map((account) => DropdownMenuItem(value: account.id, child: Text(account.name, style: TextStyle(color: AppColors.deepBlue, fontWeight: FontWeight.bold)))).toList(),
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: AppColors.deepBlue, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: AppColors.deepBlue.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 8))]),
          child: Column(
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(isZh ? '本月支出狀況' : 'Monthly Expenses', style: TextStyle(color: Colors.white70, fontSize: 14)), const Icon(Icons.touch_app, color: Colors.white70, size: 16)]),
              const SizedBox(height: 10),
              GestureDetector(onTap: () => _showLimitDialog(context), child: GaugeIndicator(progress: progress, value: totalAmount, max: monthlyLimit, label: progress > 1.0 ? (isZh ? '⚠ 已超支' : '⚠ Over Budget') : (isZh ? '點擊設定預算' : 'Tap to set budget'), activeColor: gaugeColor)),
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.only(left: 24, bottom: 10), child: Align(alignment: Alignment.centerLeft, child: Text(isZh ? '近期紀錄' : 'Recent Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.deepBlue)))),
        Expanded(
          child: records.isEmpty ? Center(child: Text(isZh ? "這個帳戶沒有交易紀錄" : "No records", style: TextStyle(color: Colors.grey))) : ListView.builder(itemCount: records.length, itemBuilder: (context, index) { final tx = records[index]; return Card(margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6), elevation: 0, color: AppColors.peach, child: ListTile(leading: CircleAvatar(backgroundColor: Colors.white, child: Text(tx.title.isNotEmpty ? tx.title[0] : '?', style: TextStyle(color: AppColors.deepBlue, fontWeight: FontWeight.bold))), title: Text(tx.title, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.deepBlue)), subtitle: Text("${tx.date.year}/${tx.date.month}/${tx.date.day}", style: TextStyle(color: AppColors.deepBlue.withOpacity(0.6))), trailing: Row(mainAxisSize: MainAxisSize.min, children: [Text('\$${tx.amount}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.deepBlue)), IconButton(icon: const Icon(Icons.delete_outline, color: Colors.grey), onPressed: () => onDelete(tx.id))]))); }),
        ),
      ],
    );
  }
}

class AddPage extends StatefulWidget {
  final Function(String, int, String) onSubmit;
  final List<Account> accounts;
  final String currentAccountId;
  final bool isZh;
  const AddPage({super.key, required this.onSubmit, required this.accounts, required this.currentAccountId, required this.isZh});
  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final titleController = TextEditingController();
  final amountController = TextEditingController();
  late String selectedAccountId;
  @override
  void initState() { super.initState(); selectedAccountId = widget.currentAccountId; if (!widget.accounts.any((a) => a.id == selectedAccountId) && widget.accounts.isNotEmpty) { selectedAccountId = widget.accounts.first.id; } }
  void _submitData() { final enteredTitle = titleController.text; final enteredAmount = int.tryParse(amountController.text); if (enteredTitle.isEmpty || enteredAmount == null || enteredAmount <= 0) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.isZh ? '請輸入正確資料！' : 'Invalid input!'))); return; } widget.onSubmit(enteredTitle, enteredAmount, selectedAccountId); titleController.clear(); amountController.clear(); FocusScope.of(context).unfocus(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.isZh ? '記帳成功！' : 'Saved!'))); }
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        Icon(Icons.edit_note, size: 80, color: AppColors.orange),
        Text(widget.isZh ? '新增支出' : 'New Expense', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.deepBlue)),
        const SizedBox(height: 20),
        DropdownButtonFormField<String>(value: selectedAccountId, decoration: InputDecoration(labelText: widget.isZh ? '選擇帳戶' : 'Select Account', border: OutlineInputBorder(), prefixIcon: Icon(Icons.account_balance_wallet, color: AppColors.deepBlue), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.deepBlue, width: 2))), items: widget.accounts.map((acc) => DropdownMenuItem(value: acc.id, child: Text(acc.name))).toList(), onChanged: (val) => setState(() => selectedAccountId = val!)),
        const SizedBox(height: 16),
        TextField(controller: titleController, decoration: InputDecoration(labelText: widget.isZh ? '項目' : 'Item', border: OutlineInputBorder(), prefixIcon: Icon(Icons.fastfood, color: AppColors.deepBlue), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.deepBlue, width: 2)))),
        const SizedBox(height: 16),
        TextField(controller: amountController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: widget.isZh ? '金額' : 'Amount', border: OutlineInputBorder(), prefixIcon: Icon(Icons.attach_money, color: AppColors.deepBlue), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.deepBlue, width: 2)))),
        const SizedBox(height: 30),
        ElevatedButton.icon(onPressed: _submitData, icon: const Icon(Icons.save), label: Text(widget.isZh ? '儲存' : 'Save'), style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32), backgroundColor: AppColors.orange, foregroundColor: Colors.white)),
      ]),
    );
  }
}



class ProfilePage extends StatelessWidget {
  final bool isZh;
  final String currentLanguage;
  final Function(String) onLanguageChanged;
  final List<Account> accounts;
  final Function(String) onAddAccount;
  final Function(String) onDeleteAccount;
  final UserProfile userProfile;
  final Function(String, String, int) onUpdateProfile;

  const ProfilePage({
    super.key,
    required this.isZh,
    required this.currentLanguage,
    required this.onLanguageChanged,
    required this.accounts,
    required this.onAddAccount,
    required this.onDeleteAccount,
    required this.userProfile,
    required this.onUpdateProfile,
  });

  final List<Color> avatarColors = const [
    AppColors.deepBlue,
    AppColors.orange,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.black,
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [

        Card(
          color: AppColors.peach,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProfilePage(
                    isZh: isZh,
                    userProfile: userProfile,
                    onSave: onUpdateProfile,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: avatarColors[userProfile.avatarColorIndex % avatarColors.length],
                    child: const Icon(Icons.person, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userProfile.name,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.deepBlue),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          userProfile.bio,
                          style: TextStyle(color: AppColors.deepBlue.withOpacity(0.7)),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.edit, color: AppColors.deepBlue.withOpacity(0.5)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        ListTile(
          leading: const Icon(Icons.settings, color: AppColors.deepBlue),
          title: Text(isZh ? '一般設定 (語言)' : 'General Settings (Language)'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => GeneralSettingsPage(isZh: isZh, currentCode: currentLanguage, onChanged: onLanguageChanged)));
          },
        ),

        ListTile(
          leading: const Icon(Icons.account_balance_wallet, color: AppColors.deepBlue),
          title: Text(isZh ? '帳戶管理 (分帳)' : 'Account Management'),
          subtitle: Text(isZh ? '管理現金、銀行卡等' : 'Manage Cash, Bank, etc.'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => AccountManagementPage(isZh: isZh, accounts: accounts, onAdd: onAddAccount, onDelete: onDeleteAccount)));
          },
        ),

        const Divider(),
        const ListTile(
          leading: Icon(Icons.info, color: Colors.grey),
          title: Text('App Version 1.3.0 (Profile Edit)'),
        ),
      ],
    );
  }
}


class EditProfilePage extends StatefulWidget {
  final bool isZh;
  final UserProfile userProfile;
  final Function(String, String, int) onSave;

  const EditProfilePage({
    super.key,
    required this.isZh,
    required this.userProfile,
    required this.onSave,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController nameController;
  late TextEditingController bioController;
  late int selectedColorIndex;


  final List<Color> colors = const [
    AppColors.deepBlue,
    AppColors.orange,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.black,
    Colors.green,
    Colors.redAccent,
  ];

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.userProfile.name);
    bioController = TextEditingController(text: widget.userProfile.bio);
    selectedColorIndex = widget.userProfile.avatarColorIndex;
  }

  void _save() {
    if (nameController.text.isNotEmpty) {
      widget.onSave(nameController.text, bioController.text, selectedColorIndex);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isZh ? '編輯個人資料' : 'Edit Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 頭像預覽與選擇
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: colors[selectedColorIndex % colors.length],
                    child: const Icon(Icons.person, size: 50, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Text(widget.isZh ? '選擇代表色' : 'Choose Avatar Color', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.deepBlue)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: List.generate(colors.length, (index) {
                      return GestureDetector(
                        onTap: () => setState(() => selectedColorIndex = index),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colors[index],
                            shape: BoxShape.circle,
                            border: selectedColorIndex == index
                                ? Border.all(color: AppColors.deepBlue, width: 3)
                                : null,
                          ),
                          child: selectedColorIndex == index
                              ? const Icon(Icons.check, color: Colors.white, size: 20)
                              : null,
                        ),
                      );
                    }),
                  )
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 名字輸入框
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: widget.isZh ? '暱稱' : 'Name',
                border: const OutlineInputBorder(),
                focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: AppColors.orange, width: 2)),
                prefixIcon: const Icon(Icons.badge, color: AppColors.deepBlue),
              ),
            ),
            const SizedBox(height: 16),


            TextField(
              controller: bioController,
              decoration: InputDecoration(
                labelText: widget.isZh ? '個性簽名 / 自我介紹' : 'Bio',
                border: const OutlineInputBorder(),
                focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: AppColors.orange, width: 2)),
                prefixIcon: const Icon(Icons.edit, color: AppColors.deepBlue),
              ),
            ),
            const SizedBox(height: 40),


            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: Text(widget.isZh ? '儲存修改' : 'Save Changes'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class GeneralSettingsPage extends StatelessWidget {
  final bool isZh;
  final String currentCode;
  final Function(String) onChanged;
  const GeneralSettingsPage({super.key, required this.isZh, required this.currentCode, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isZh ? '一般設定' : 'General Settings')),
      body: ListView(children: [
        ListTile(title: const Text('繁體中文'), trailing: currentCode == 'zh' ? const Icon(Icons.check, color: AppColors.orange) : null, onTap: () => onChanged('zh')),
        ListTile(title: const Text('English'), trailing: currentCode == 'en' ? const Icon(Icons.check, color: AppColors.orange) : null, onTap: () => onChanged('en')),
      ]),
    );
  }
}

class AccountManagementPage extends StatelessWidget {
  final bool isZh;
  final List<Account> accounts;
  final Function(String) onAdd;
  final Function(String) onDelete;
  const AccountManagementPage({super.key, required this.isZh, required this.accounts, required this.onAdd, required this.onDelete});
  void _showAddDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(title: Text(isZh ? '新增帳戶' : 'Add Account'), content: TextField(controller: controller, decoration: InputDecoration(labelText: isZh ? '帳戶名稱' : 'Account Name')), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(isZh ? '取消' : 'Cancel')), ElevatedButton(onPressed: () { if (controller.text.isNotEmpty) onAdd(controller.text); Navigator.pop(ctx); }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.deepBlue, foregroundColor: Colors.white), child: Text(isZh ? '新增' : 'Add'))]));
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isZh ? '帳戶管理' : 'Account Management')),
      floatingActionButton: FloatingActionButton(onPressed: () => _showAddDialog(context), backgroundColor: AppColors.orange, child: const Icon(Icons.add, color: Colors.white)),
      body: ListView.separated(itemCount: accounts.length, separatorBuilder: (ctx, i) => const Divider(), itemBuilder: (ctx, index) { final acc = accounts[index]; return ListTile(leading: CircleAvatar(backgroundColor: AppColors.peach, child: Text(acc.name[0], style: TextStyle(color: AppColors.deepBlue))), title: Text(acc.name), trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: accounts.length > 1 ? () => onDelete(acc.id) : null)); }),
    );
  }
}


class GaugeIndicator extends StatelessWidget {
  final double progress; final int value; final int max; final String label; final Color activeColor;
  const GaugeIndicator({super.key, required this.progress, required this.value, required this.max, this.label = '', this.activeColor = AppColors.orange});
  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 260, height: 260, child: CustomPaint(painter: _GaugePainter(progress: progress, color: activeColor), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const SizedBox(height: 20), Text('\$$value', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'Roboto')), Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(20)), child: Text('/ \$$max', style: TextStyle(fontSize: 16, color: AppColors.peach))), const SizedBox(height: 8), Text(label, style: TextStyle(fontSize: 14, color: activeColor == Colors.red ? Colors.red : AppColors.lightBlue, fontWeight: FontWeight.bold))])));
  }
}
class _GaugePainter extends CustomPainter {
  final double progress; final Color color;
  _GaugePainter({required this.progress, required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2); final radius = size.width / 2;
    final tickPaint = Paint()..color = AppColors.lightBlue.withOpacity(0.5)..strokeWidth = 2..strokeCap = StrokeCap.round;
    final arcPaint = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 20..strokeCap = StrokeCap.butt;
    const startAngle = 135 * math.pi / 180; const sweepAngle = 270 * math.pi / 180; const totalTicks = 40;
    canvas.save(); canvas.translate(center.dx, center.dy); canvas.rotate(startAngle);
    for (int i = 0; i <= totalTicks; i++) { if (i > progress * totalTicks) { canvas.drawLine(Offset(radius - 15, 0), Offset(radius, 0), tickPaint); } canvas.rotate(sweepAngle / totalTicks); } canvas.restore();
    double drawProgress = progress > 1.0 ? 1.0 : progress;
    final glowPaint = Paint()..color = color.withOpacity(0.3)..style = PaintingStyle.stroke..strokeWidth = 28..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    if (drawProgress > 0) { canvas.drawArc(Rect.fromCircle(center: center, radius: radius - 8), startAngle, sweepAngle * drawProgress, false, glowPaint); canvas.drawArc(Rect.fromCircle(center: center, radius: radius - 8), startAngle, sweepAngle * drawProgress, false, arcPaint); }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}