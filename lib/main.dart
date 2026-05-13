// pubspec.yaml içerisine eklenmesi gerekenler:
// provider: ^6.1.1
// http: ^1.1.0

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Kullanıcı kayıtlarını tutan yapı
Map<String, String> registeredUsers = {
  'alperen': '1234',
};

// Harcama verisi için oluşturulan model
class Expense {
  final String id;
  final String title;
  final double amount;
  final DateTime date;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
  });
}

// Uygulamanın veri yönetim merkezi
class ExpenseProvider with ChangeNotifier {
  List<Expense> _expenses = [];
  double _budgetLimit = 2000.0;

  List<Expense> get expenses {
    _expenses.sort((a, b) => b.date.compareTo(a.date));
    return _expenses;
  }

  double get budgetLimit => _budgetLimit;

  void updateBudgetLimit(double newLimit) {
    _budgetLimit = newLimit;
    notifyListeners();
  }

  double get monthlyTotal {
    double total = 0;
    DateTime now = DateTime.now();
    for (var item in _expenses) {
      if (item.date.month == now.month && item.date.year == now.year) {
        total += item.amount;
      }
    }
    return total;
  }

  void addExpense(String title, double amount) {
    final newExpense = Expense(
      id: DateTime.now().toString(),
      title: title,
      amount: amount,
      date: DateTime.now(),
    );
    _expenses.add(newExpense);
    notifyListeners();
  }

  // Mevcut harcamayı güncelleme fonksiyonu
  void editExpense(String id, String newTitle, double newAmount) {
    final index = _expenses.indexWhere((e) => e.id == id);
    if (index != -1) {
      _expenses[index] = Expense(
        id: id,
        title: newTitle,
        amount: newAmount,
        date: _expenses[index].date,
      );
      notifyListeners();
    }
  }

  void deleteExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }
}

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ExpenseProvider()),
      ],
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cepte',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: const SplashScreen(),
    );
  }
}

// Başlangıç ekranı
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.wallet, size: 80, color: Colors.white),
            SizedBox(height: 20),
            Text(
              'CEPTE',
              style: TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            SizedBox(height: 10),
            Text('Bütçe Yönetim Uygulaması', style: TextStyle(color: Colors.white70)),
            SizedBox(height: 30),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}

// Giriş Paneli
class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  void _login() {
    String user = _usernameController.text;
    String pass = _passwordController.text;

    if (registeredUsers.containsKey(user) && registeredUsers[user] == pass) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hatalı bilgiler! Lütfen tekrar deneyin.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Giriş Yap')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: 'Kullanıcı Adı', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Şifre', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _login,
              child: const Text('Giriş Yap'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 45)),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen()));
              },
              child: const Text('Yeni bir hesap oluştur'),
            )
          ],
        ),
      ),
    );
  }
}

// Kayıt Paneli
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _uController = TextEditingController();
  final _pController = TextEditingController();

  void _register() {
    if (_uController.text.isNotEmpty && _pController.text.isNotEmpty) {
      registeredUsers[_uController.text] = _pController.text;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kayıt tamamlandı!')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kayıt Ol')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(controller: _uController, decoration: const InputDecoration(labelText: 'Kullanıcı Adı')),
            TextField(controller: _pController, decoration: const InputDecoration(labelText: 'Şifre'), obscureText: true),
            const SizedBox(height: 30),
            ElevatedButton(onPressed: _register, child: const Text('Kaydı Tamamla')),
          ],
        ),
      ),
    );
  }
}

// Ana Sayfa ve Harcama Listesi
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String quote = "Yükleniyor...";

  @override
  void initState() {
    super.initState();
    getQuote();
  }

  Future<void> getQuote() async {
    try {
      final res = await http.get(Uri.parse('https://api.adviceslip.com/advice'));
      if (res.statusCode == 200) {
        setState(() {
          quote = json.decode(res.body)['slip']['advice'];
        });
      }
    } catch (e) {
      setState(() { quote = "Söz alınamadı."; });
    }
  }

  Map<String, dynamic> getStatus(double total, double limit) {
    double percent = total / limit;
    if (percent >= 1.0) {
      return {'msg': 'Limit aşıldı! ❌', 'color': Colors.redAccent};
    } else if (percent >= 0.8) {
      return {'msg': 'Limites yaklaşıldı! ⚠️', 'color': Colors.orangeAccent};
    } else {
      return {'msg': 'Her şey yolunda! ✅', 'color': Colors.greenAccent};
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = Provider.of<ExpenseProvider>(context);
    final status = getStatus(data.monthlyTotal, data.budgetLimit);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cepte'),
        actions: [
          IconButton(icon: const Icon(Icons.person), onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
          })
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.indigo,
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
            ),
            child: Column(
              children: [
                const Text('Aylık Harcama Özeti', style: TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 5),
                Text(
                  '₺${data.monthlyTotal.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (data.monthlyTotal / data.budgetLimit).clamp(0.0, 1.0),
                    backgroundColor: Colors.indigo[300],
                    valueColor: AlwaysStoppedAnimation<Color>(status['color']),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Bütçe: ₺${data.budgetLimit.toInt()} - ${status['msg']}',
                  style: TextStyle(color: status['color'], fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddExpenseScreen())),
              icon: const Icon(Icons.add),
              label: const Text('Yeni Harcama'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 45)),
            ),
          ),
          const Divider(height: 25),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(alignment: Alignment.centerLeft, child: Text('Harcama Geçmişi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          ),
          Expanded(
            child: data.expenses.isEmpty
                ? const Center(child: Text('İşlem bulunamadı.'))
                : ListView.builder(
              itemCount: data.expenses.length,
              itemBuilder: (ctx, i) {
                final item = data.expenses[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                  child: ListTile(
                    leading: const Icon(Icons.payment, color: Colors.indigo),
                    title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${item.date.day}/${item.date.month}/${item.date.year}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '- ₺${item.amount.toStringAsFixed(2)}',
                          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 5),
                        // Düzenleme Butonu
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => EditExpenseScreen(expense: item)));
                          },
                        ),
                        // Silme Butonu
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                          onPressed: () {
                            data.deleteExpense(item.id);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Harcama Ekleme Ekranı
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({Key? key}) : super(key: key);

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _tCont = TextEditingController();
  final _aCont = TextEditingController();

  void _save() {
    final amt = double.tryParse(_aCont.text);
    if (_tCont.text.isNotEmpty && amt != null) {
      Provider.of<ExpenseProvider>(context, listen: false).addExpense(_tCont.text, amt);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Harcama Ekle')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _tCont, decoration: const InputDecoration(labelText: 'Açıklama')),
            TextField(controller: _aCont, decoration: const InputDecoration(labelText: 'Tutar'), keyboardType: TextInputType.number),
            const SizedBox(height: 30),
            ElevatedButton(onPressed: _save, child: const Text('Kaydet')),
          ],
        ),
      ),
    );
  }
}

// Harcama Düzenleme Ekranı
class EditExpenseScreen extends StatefulWidget {
  final Expense expense;
  const EditExpenseScreen({Key? key, required this.expense}) : super(key: key);

  @override
  State<EditExpenseScreen> createState() => _EditExpenseScreenState();
}

class _EditExpenseScreenState extends State<EditExpenseScreen> {
  late TextEditingController _tCont;
  late TextEditingController _aCont;

  @override
  void initState() {
    super.initState();
    _tCont = TextEditingController(text: widget.expense.title);
    _aCont = TextEditingController(text: widget.expense.amount.toString());
  }

  void _update() {
    final amt = double.tryParse(_aCont.text);
    if (_tCont.text.isNotEmpty && amt != null) {
      Provider.of<ExpenseProvider>(context, listen: false).editExpense(widget.expense.id, _tCont.text, amt);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Harcamayı Düzenle')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _tCont, decoration: const InputDecoration(labelText: 'Açıklama')),
            TextField(controller: _aCont, decoration: const InputDecoration(labelText: 'Tutar'), keyboardType: TextInputType.number),
            const SizedBox(height: 30),
            ElevatedButton(onPressed: _update, child: const Text('Güncelle')),
          ],
        ),
      ),
    );
  }
}

// Profil Ekranı (Öğrenci Bilgisi Burada)
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profilim')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
            const SizedBox(height: 20),
            // Öğrenci ismi güncellendi
            const Text('Alperen Özen', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Text('Final Projesi / Mobil Programlama'),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
              },
              icon: const Icon(Icons.settings),
              label: const Text('Bütçeyi Düzenle'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (c) => const LoginScreen()), (r) => false),
              child: const Text('Oturumu Kapat', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// Ayarlar Ekranı
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _limitController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final currentLimit = Provider.of<ExpenseProvider>(context, listen: false).budgetLimit;
    _limitController.text = currentLimit.toInt().toString();
  }

  void _update() {
    final newLimit = double.tryParse(_limitController.text);
    if (newLimit != null && newLimit > 0) {
      Provider.of<ExpenseProvider>(context, listen: false).updateBudgetLimit(newLimit);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Limit güncellendi!')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Aylık Harcama Limiti', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('Bütçeniz bu limit üzerinden takip edilecektir.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            TextField(
              controller: _limitController,
              decoration: const InputDecoration(
                labelText: 'Yeni Limit (TL)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.money),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _update,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text('Değişiklikleri Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}