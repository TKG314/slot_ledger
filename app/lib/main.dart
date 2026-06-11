import 'package:flutter/material.dart';

import 'repo.dart';
import 'screens/calendar_screen.dart';
import 'screens/data_screen.dart';
import 'screens/year_screen.dart';
import 'theme.dart';

void main() {
  runApp(const SlotLedgerApp());
}

class SlotLedgerApp extends StatelessWidget {
  const SlotLedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'スロット収支帳',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: C.bg,
        colorScheme: const ColorScheme.dark(
          primary: C.amb,
          secondary: C.pos,
          surface: C.panel,
          onSurface: C.txt,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF10131A),
          indicatorColor: C.panel2,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color:
                  states.contains(WidgetState.selected) ? C.amb : C.mut,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color:
                  states.contains(WidgetState.selected) ? C.amb : C.mut,
            ),
          ),
        ),
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final repo = Repo();
  bool loaded = false;
  int tab = 0;
  DateTime calMonth =
      DateTime(DateTime.now().year, DateTime.now().month, 1);
  int yearView = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    repo.load().then((_) {
      if (mounted) setState(() => loaded = true);
    });
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: C.bg,
        elevation: 0,
        toolbarHeight: 48,
        title: const Text.rich(
          TextSpan(children: [
            TextSpan(text: 'SLOT '),
            TextSpan(text: '収支帳', style: TextStyle(color: C.amb)),
          ]),
          style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.2),
        ),
      ),
      body: !loaded
          ? const Center(child: CircularProgressIndicator(color: C.amb))
          : IndexedStack(
              index: tab,
              children: [
                CalendarScreen(
                  repo: repo,
                  month: calMonth,
                  onMonthChanged: (m) => setState(() => calMonth = m),
                  onDataChanged: _refresh,
                ),
                YearScreen(
                  repo: repo,
                  year: yearView,
                  onYearChanged: (y) => setState(() => yearView = y),
                  onOpenMonth: (y, m) => setState(() {
                    calMonth = DateTime(y, m, 1);
                    tab = 0;
                  }),
                ),
                DataScreen(repo: repo, onDataChanged: _refresh),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() {
          tab = i;
          if (i == 1) yearView = calMonth.year;
        }),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.calendar_month), label: 'カレンダー'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart), label: '年間'),
          NavigationDestination(
              icon: Icon(Icons.storage), label: 'データ'),
        ],
      ),
    );
  }
}
