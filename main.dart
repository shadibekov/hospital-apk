import 'package:flutter/material.dart';

void main() {
  runApp(const HMSMobileApp());
}

class HMSMobileApp extends StatelessWidget {
  const HMSMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HMS Mobile',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0284C7)),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        useMaterial3: true,
      ),
      home: const AppRootController(),
    );
  }
}

class AppRootController extends StatefulWidget {
  const AppRootController({super.key});

  @override
  State<AppRootController> createState() => _AppRootControllerState();
}

class _AppRootControllerState extends State<AppRootController> {
  String _screenState = 'home'; // 'home', 'auth', 'app'
  String _userRole = 'patient'; // 'patient' немесе 'doctor'
  String _userName = '';
  int _currentIndex = 0;

  // Дәрігерлер тізімі (жаңа тіркелген докторлар осында автоматты қосылады)
  final List doctors = [
    {'name': 'Dr. Әлішер Қасымов', 'spec': 'Кардиолог', 'isFree': true},
    {'name': 'Dr. Динара Нұрланова', 'spec': 'Педиатр', 'isFree': true},
    {'name': 'Dr. Бауыржан Серіков', 'spec': 'Хирург', 'isFree': false},
    {'name': 'Dr. Айгүл Төлегенова', 'spec': 'Терапевт', 'isFree': true},
  ];

  // Палаталар мен төсек орындары
  final List beds = [
    {'id': 'A1', 'occ': true, 'patient': 'Марат Б.'},
    {'id': 'A2', 'occ': true, 'patient': 'Айдана К.'},
    {'id': 'A3', 'occ': false, 'patient': ''},
    {'id': 'A4', 'occ': false, 'patient': ''},
    {'id': 'A5', 'occ': true, 'patient': 'Ерлан Т.'},
    {'id': 'A6', 'occ': true, 'patient': 'Сәуле М.'},
    {'id': 'A7', 'occ': false, 'patient': ''},
    {'id': 'A8', 'occ': false, 'patient': ''},
    {'id': 'A9', 'occ': false, 'patient': ''},
    {'id': 'B1', 'occ': false, 'patient': ''},
    {'id': 'B2', 'occ': true, 'patient': 'Нұрлан А.'},
    {'id': 'B3', 'occ': false, 'patient': ''},
    {'id': 'B4', 'occ': true, 'patient': 'Дамир С.'},
    {'id': 'B5', 'occ': false, 'patient': ''},
    {'id': 'B6', 'occ': false, 'patient': ''},
    {'id': 'B7', 'occ': false, 'patient': ''},
    {'id': 'B8', 'occ': false, 'patient': ''},
    {'id': 'B9', 'occ': false, 'patient': ''},
    {'id': 'C1', 'occ': false, 'patient': ''},
    {'id': 'C2', 'occ': false, 'patient': ''},
    {'id': 'C3', 'occ': true, 'patient': 'Әсем Ж.'},
    {'id': 'C4', 'occ': false, 'patient': ''},
    {'id': 'C5', 'occ': false, 'patient': ''},
    {'id': 'C6', 'occ': false, 'patient': ''},
    {'id': 'C7', 'occ': false, 'patient': ''},
    {'id': 'C8', 'occ': false, 'patient': ''},
    {'id': 'C9', 'occ': false, 'patient': ''},
  ];

  final List appointments = [];

  void _loginSuccess(String name, String role, String specialty) {
    setState(() {
      _userName = name;
      _userRole = role;

      // Егер Доктор ретінде кірсе — Дәрігерлер тізімінде бар-жоғын тексеріп, жоқ болса қосамыз
      if (role == 'doctor') {
        final formattedDocName = name.startsWith('Dr.') ? name : 'Dr. $name';
        final exists = doctors.any(
          (d) =>
              (d['name'] as String).toLowerCase() ==
              formattedDocName.toLowerCase(),
        );
        if (!exists) {
          doctors.insert(0, {
            'name': formattedDocName,
            'spec': specialty.isNotEmpty ? specialty : 'Терапевт',
            'isFree': true,
          });
        }
      }

      _screenState = 'app';
      _currentIndex = 1;
    });
  }

  void _logout() {
    setState(() {
      _screenState = 'home';
      _userName = '';
      _currentIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_screenState == 'home') {
      return Scaffold(
        body: HomeWelcomePage(
          isLoggedIn: false,
          onGoAuth: () => setState(() => _screenState = 'auth'),
          onGoDashboard: () {},
        ),
      );
    }

    if (_screenState == 'auth') {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0072FF),
          foregroundColor: Colors.white,
          title: const Text('Жүйеге кіру / Тіркелу'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => setState(() => _screenState = 'home'),
          ),
        ),
        body: AuthPage(onAuthenticated: _loginSuccess),
      );
    }

    final pages = [
      HomeWelcomePage(
        isLoggedIn: true,
        onGoAuth: () {},
        onGoDashboard: () => setState(() => _currentIndex = 1),
      ),
      DashboardPage(
        userRole: _userRole,
        beds: beds,
        appointments: appointments,
        onToggleBed: (int idx) {
          if (_userRole != 'doctor') return;
          setState(() {
            beds[idx]['occ'] = !(beds[idx]['occ'] as bool);
            beds[idx]['patient'] = (beds[idx]['occ'] as bool)
                ? 'Доктор белгіледі'
                : '';
          });
        },
      ),
      DoctorsListPage(
        userRole: _userRole,
        patientName: _userName,
        doctors: doctors,
        appointments: appointments,
        onToggleDoctorStatus: (int idx) {
          setState(() {
            doctors[idx]['isFree'] = !(doctors[idx]['isFree'] as bool);
          });
        },
        onBookAppointment: (String docName, String spec, String time) {
          final alreadyBooked = appointments.any(
            (a) => a['doctor'] == docName && a['time'] == time,
          );
          if (alreadyBooked) return false;

          setState(() {
            appointments.add({
              'patient': _userName,
              'doctor': docName,
              'spec': spec,
              'time': time,
            });
          });
          return true;
        },
      ),
      WardAssignPage(
        userRole: _userRole,
        beds: beds,
        onAssignWard: (String bedId, String patientFullName) {
          setState(() {
            final idx = beds.indexWhere((b) => b['id'] == bedId);
            if (idx != -1) {
              beds[idx]['occ'] = true;
              beds[idx]['patient'] = patientFullName;
            }
          });
        },
      ),
      AppointmentsListPage(userRole: _userRole, appointments: appointments),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0284C7),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.monitor_heart,
                color: Color(0xFF0284C7),
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HMS • $_userName',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    _userRole == 'doctor' ? 'Рөлі: ДОКТОР' : 'Рөлі: ПАЦИЕНТ',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.amberAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Шығу',
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
          ),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0072FF),
        unselectedItemColor: Colors.grey,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Басты'),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medical_services),
            label: 'Дәрігерлер',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.bed), label: 'Палаталар'),
          BottomNavigationBarItem(
            icon: Icon(Icons.event_note),
            label: 'Записьтер',
          ),
        ],
      ),
    );
  }
}

// ================= 1-БЕТ: БАСТЫ БЕТ =================
class HomeWelcomePage extends StatelessWidget {
  final bool isLoggedIn;
  final VoidCallback onGoAuth;
  final VoidCallback onGoDashboard;

  const HomeWelcomePage({
    super.key,
    required this.isLoggedIn,
    required this.onGoAuth,
    required this.onGoDashboard,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0088FF), Color(0xFF0055CC)],
        ),
      ),
      padding: const EdgeInsets.all(22),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.local_hospital, color: Colors.white, size: 26),
                    SizedBox(width: 8),
                    Text(
                      'HMS Mobile',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (isLoggedIn)
                  GestureDetector(
                    onTap: onGoDashboard,
                    child: const Text(
                      'Return to dashboard',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            const Center(
              child: Column(
                children: [
                  Text(
                    'Stay Home.\nStay Safe.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.masks, color: Colors.white, size: 28),
                      ),
                      SizedBox(width: 12),
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white24,
                        child: Icon(
                          Icons.health_and_safety,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      SizedBox(width: 12),
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white24,
                        child: Icon(
                          Icons.medical_services,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    isLoggedIn
                        ? 'Сіз жүйеге кірдіңіз. Төменгі мәзір арқылы бөлімдерге өтіңіз.'
                        : 'Жүйені пайдалану үшін алдымен тіркеліңіз немесе жүйеге кіріңіз.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0088FF),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: isLoggedIn ? onGoDashboard : onGoAuth,
                      child: Text(
                        isLoggedIn
                            ? 'Dashboard-қа өту'
                            : 'Кіру / Регистрация жасау',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= 2-БЕТ: КІРУ ЖӘНЕ РЕГИСТРАЦИЯ =================
class AuthPage extends StatefulWidget {
  final Function(String name, String role, String specialty) onAuthenticated;
  const AuthPage({super.key, required this.onAuthenticated});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _doctorIdController = TextEditingController();

  bool _isRegisterMode = true;
  bool _obscurePassword = true;
  String _selectedRole = 'patient';
  String _selectedSpecialty = 'Терапевт';

  final List validDoctorIds = ['DOC-101', 'DOC-102', 'DOC-103', 'DOC-2026'];
  final List specialties = [
    'Терапевт',
    'Кардиолог',
    'Педиатр',
    'Хирург',
    'Невропатолог',
  ];

  void _submitForm() {
    final loginText = _loginController.text.trim();
    final passText = _passController.text.trim();
    final nameText = _nameController.text.trim();
    final docIdText = _doctorIdController.text.trim().toUpperCase();

    if (loginText.isEmpty ||
        passText.isEmpty ||
        (_isRegisterMode && nameText.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Барлық өрістерді толтырыңыз!')),
      );
      return;
    }

    if (_selectedRole == 'doctor') {
      if (docIdText.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Доктордың арнайы ID нөмірін енгізіңіз!'),
          ),
        );
        return;
      }
      if (!validDoctorIds.contains(docIdText)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              'Қате Доктор ID! Рұқсат етілген ID: DOC-101, DOC-102, DOC-103, DOC-2026',
            ),
          ),
        );
        return;
      }
    }

    final displayName = nameText.isNotEmpty ? nameText : loginText;
    widget.onAuthenticated(displayName, _selectedRole, _selectedSpecialty);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF00C6FF), Color(0xFF0072FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Center(
        child: SingleChildScrollView(
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isRegisterMode
                        ? 'Регистрация (Тіркелу)'
                        : 'Login (Жүйеге кіру)',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Рөл таңдау: Пациент / Доктор
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedRole = 'patient'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _selectedRole == 'patient'
                                    ? const Color(0xFF0072FF)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Пациент',
                                style: TextStyle(
                                  color: _selectedRole == 'patient'
                                      ? Colors.white
                                      : Colors.black87,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedRole = 'doctor'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _selectedRole == 'doctor'
                                    ? const Color(0xFF0072FF)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Доктор',
                                style: TextStyle(
                                  color: _selectedRole == 'doctor'
                                      ? Colors.white
                                      : Colors.black87,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_selectedRole == 'doctor') ...[
                    TextField(
                      controller: _doctorIdController,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.verified_user,
                          color: Color(0xFF0072FF),
                        ),
                        labelText: 'Доктор ID нөмірі',
                        hintText: 'Мысалы: DOC-101',
                        helperText: 'Тест үшін ID: DOC-101, DOC-102, DOC-103',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: _selectedSpecialty,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.medical_information,
                          color: Color(0xFF0072FF),
                        ),
                        labelText: 'Дәрігер мамандығы',
                        border: OutlineInputBorder(),
                      ),
                      items: specialties.map<DropdownMenuItem<String>>((sp) {
                        return DropdownMenuItem<String>(
                          value: sp as String,
                          child: Text(sp),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null)
                          setState(() => _selectedSpecialty = val);
                      },
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_isRegisterMode) ...[
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.badge),
                        labelText: 'Аты-жөніңіз',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  TextField(
                    controller: _loginController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.person),
                      labelText: 'Логин (Username)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextField(
                    controller: _passController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock),
                      labelText: 'Құпиясөз (Password)',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.grey[700],
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2196F3),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      onPressed: _submitForm,
                      child: Text(
                        _isRegisterMode ? 'Тіркелу және кіру' : 'Кіру (Submit)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () =>
                        setState(() => _isRegisterMode = !_isRegisterMode),
                    child: Text(
                      _isRegisterMode
                          ? 'Аккаунтыңыз бар ма? Жүйеге кіру'
                          : 'Аккаунт жоқ па? Регистрация жасау',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ================= 3-БЕТ: DASHBOARD =================
class DashboardPage extends StatelessWidget {
  final String userRole;
  final List beds;
  final List appointments;
  final Function(int) onToggleBed;

  const DashboardPage({
    super.key,
    required this.userRole,
    required this.beds,
    required this.appointments,
    required this.onToggleBed,
  });

  @override
  Widget build(BuildContext context) {
    final int freeBeds = beds.where((b) => b['occ'] == false).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dashboard',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.1,
            children: [
              _statCard('RECOVERED', '3', Colors.green, Icons.favorite),
              _statCard(
                'ADMITTED',
                '7',
                Colors.blue,
                Icons.medical_information,
              ),
              _statCard(
                'APPOINTMENTS',
                '${appointments.length}',
                Colors.purple,
                Icons.event_available,
              ),
              _statCard('RECOVERING', '3', Colors.amber, Icons.chat),
              _statCard(
                'BED AVAILABILITY',
                '$freeBeds',
                Colors.blue,
                Icons.bed,
              ),
              _statCard(
                'VENTILATORS',
                '170',
                Colors.blue,
                Icons.local_shipping,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Beds availability',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
              Text(
                userRole == 'doctor'
                    ? '(Доктор: басып өзгертуге болады)'
                    : '(Тек көру режимі)',
                style: TextStyle(
                  fontSize: 12,
                  color: userRole == 'doctor'
                      ? Colors.green[700]
                      : Colors.red[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(beds.length, (index) {
              final bed = beds[index];
              final bool isOccupied = bed['occ'] as bool;
              return GestureDetector(
                onTap: () {
                  if (userRole == 'doctor') {
                    onToggleBed(index);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Тек доктор ғана палата орындарын өзгерте алады!',
                        ),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                },
                child: Container(
                  width: 44,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isOccupied
                        ? const Color(0xFFDC3545)
                        : const Color(0xFF28A745),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    bed['id'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String count, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border(left: BorderSide(color: color, width: 4)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 3)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Icon(icon, color: Colors.black54, size: 22),
        ],
      ),
    );
  }
}

// ================= 4-БЕТ: ДӘРІГЕРЛЕР ЖӘНЕ ЗАПИСЬ =================
class DoctorsListPage extends StatelessWidget {
  final String userRole;
  final String patientName;
  final List doctors;
  final List appointments;
  final Function(int) onToggleDoctorStatus;
  final bool Function(String docName, String spec, String time)
  onBookAppointment;

  const DoctorsListPage({
    super.key,
    required this.userRole,
    required this.patientName,
    required this.doctors,
    required this.appointments,
    required this.onToggleDoctorStatus,
    required this.onBookAppointment,
  });

  void _showBookingDialog(BuildContext context, Map doc) {
    final String docName = doc['name'] as String;
    final List allTimes = ['09:30', '10:00', '11:30', '14:00', '16:00'];

    final List bookedTimesForDoc = appointments
        .where((a) => a['doctor'] == docName)
        .map((a) => a['time'] as String)
        .toList();

    String? selectedTime;
    for (final t in allTimes) {
      if (!bookedTimesForDoc.contains(t)) {
        selectedTime = t;
        break;
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('$docName — Запись'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Мамандығы: ${doc['spec']}'),
              const SizedBox(height: 12),
              const Text(
                'Қабылдау уақытын таңдаңыз (бос емес уақыттар өшірілген):',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 10),
              if (selectedTime == null)
                const Text(
                  'Бұл дәрігердің барлық уақыты толып қалған!',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: allTimes.map((t) {
                    final bool isTaken = bookedTimesForDoc.contains(t);
                    return ChoiceChip(
                      label: Text(
                        isTaken ? '$t (Бос емес)' : t,
                        style: TextStyle(
                          color: isTaken ? Colors.grey[600] : null,
                          decoration: isTaken
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      selected: !isTaken && selectedTime == t,
                      selectedColor: const Color(0xFFBAE6FD),
                      onSelected: isTaken
                          ? null
                          : (_) => setDialogState(() => selectedTime = t),
                    );
                  }).toList(),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Бас тарту'),
            ),
            ElevatedButton(
              onPressed: selectedTime == null
                  ? null
                  : () {
                      final bool ok = onBookAppointment(
                        docName,
                        doc['spec'] as String,
                        selectedTime!,
                      );
                      Navigator.pop(ctx);
                      if (ok) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.green,
                            content: Text(
                              '$docName дәрігеріне $selectedTime-ге сәтті жазылдыңыз!',
                            ),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Colors.red,
                            content: Text(
                              'Бұл уақытқа басқа адам жазылып қойған!',
                            ),
                          ),
                        );
                      }
                    },
              child: const Text('Жазылу'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Doctors & Appointments',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        Text(
          userRole == 'patient'
              ? 'Бос тұрған дәрігердің тек бос уақытына жазыла аласыз:'
              : 'Доктор ретінде статусты (Бос / Бос емес) ауыстыра аласыз:',
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
        const SizedBox(height: 14),
        ...List.generate(doctors.length, (index) {
          final doc = doctors[index];
          final bool isFree = doc['isFree'] as bool;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: Color(0xFFE0F2FE),
                    child: Icon(
                      Icons.person,
                      color: Color(0xFF0284C7),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doc['name'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          doc['spec'] as String,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isFree ? Colors.green[100] : Colors.red[100],
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isFree ? '● Бос (Available)' : '● Бос емес (Busy)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isFree
                                  ? Colors.green[800]
                                  : Colors.red[800],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (userRole == 'patient')
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isFree
                            ? const Color(0xFF0284C7)
                            : Colors.grey[400],
                      ),
                      onPressed: isFree
                          ? () => _showBookingDialog(context, doc)
                          : null,
                      child: Text(
                        isFree ? 'Запиське жазылу' : 'Бос емес',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    )
                  else
                    OutlinedButton(
                      onPressed: () => onToggleDoctorStatus(index),
                      child: const Text(
                        'Статус ауыстыру',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ================= 5-БЕТ: ПАЛАТАЛАРДЫ БАСҚАРУ =================
class WardAssignPage extends StatefulWidget {
  final String userRole;
  final List beds;
  final Function(String bedId, String patientName) onAssignWard;

  const WardAssignPage({
    super.key,
    required this.userRole,
    required this.beds,
    required this.onAssignWard,
  });

  @override
  State<WardAssignPage> createState() => _WardAssignPageState();
}

class _WardAssignPageState extends State<WardAssignPage> {
  final TextEditingController _patientNameCtrl = TextEditingController();
  String? _selectedBedId;

  @override
  Widget build(BuildContext context) {
    final freeBedsList = widget.beds.where((b) => b['occ'] == false).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Палаталарды басқару',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),

          if (widget.userRole != 'doctor')
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red[50],
                border: Border.all(color: Colors.red.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lock, color: Colors.red, size: 32),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Рұқсат жоқ! Пациент ретінде палаталарды тіркеуге немесе тағайындауға болмайды. Палатаны тек Доктор ғана назначать ете алады.',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Пациентке палата тағайындау (Назначить)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0284C7),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _patientNameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Пациенттің аты-жөні',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedBedId,
                      decoration: const InputDecoration(
                        labelText: 'Бос палатаны таңдаңыз',
                        border: OutlineInputBorder(),
                      ),
                      items: freeBedsList.map<DropdownMenuItem<String>>((b) {
                        return DropdownMenuItem<String>(
                          value: b['id'] as String,
                          child: Text('Палата орны: ${b['id']}'),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedBedId = val),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0284C7),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Палатаны назначать ету',
                          style: TextStyle(color: Colors.white),
                        ),
                        onPressed: () {
                          if (_patientNameCtrl.text.trim().isEmpty ||
                              _selectedBedId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Пациент атын жазып, бос палатаны таңдаңыз!',
                                ),
                              ),
                            );
                            return;
                          }
                          widget.onAssignWard(
                            _selectedBedId!,
                            _patientNameCtrl.text.trim(),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '$_selectedBedId палатасы ${_patientNameCtrl.text.trim()} пациентіне тағайындалды!',
                              ),
                            ),
                          );
                          setState(() {
                            _patientNameCtrl.clear();
                            _selectedBedId = null;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 18),
          const Text(
            'Қазіргі палаталар тізімі:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...widget.beds
              .where((b) => b['occ'] == true)
              .map(
                (b) => Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.red[100],
                      child: Text(
                        b['id'] as String,
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    title: Text('Пациент: ${b['patient']}'),
                    subtitle: const Text('Күйі: Бос емес (Тағайындалған)'),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

// ================= 6-БЕТ: ЖАЗЫЛҒАН ЗАПИСЬТЕР ТІЗІМІ =================
class AppointmentsListPage extends StatelessWidget {
  final String userRole;
  final List appointments;

  const AppointmentsListPage({
    super.key,
    required this.userRole,
    required this.appointments,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Қабылдауға жазылғандар (Запись)',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 12),
        if (appointments.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Әзірге ешқандай запись жоқ. "Дәрігерлер" бөлімінен бос дәрігерге жазылуға болады.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            ),
          )
        else
          ...appointments.map(
            (item) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFDCFCE7),
                  child: Icon(Icons.event_available, color: Colors.green),
                ),
                title: Text(
                  '${item['doctor']} (${item['spec']})',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Пациент: ${item['patient']} • Уақыты: ${item['time']}',
                ),
              ),
            ),
          ),
      ],
    );
  }
}
