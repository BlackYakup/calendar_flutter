import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const KalenderApp());
}

class KalenderApp extends StatelessWidget {
  const KalenderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Kalender',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}

// =====================================================================
// STATE MANAGEMENT & NAVIGATION 
// =====================================================================
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      const CalendarTab(),
      const InfoTab(),
      const HistoryTab(),
      const HolidaysTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Projekt'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month), 
            label: 'Kalender'
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info), 
            label: 'Info'
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history), 
            label: 'Historie'
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag), 
            label: 'Feiertage'
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// WIDGET 1: KALENDERBLATT 
// =====================================================================
class CalendarTab extends StatefulWidget {
  const CalendarTab({super.key});

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  
  // Simulierter Speicher für Termine
  final Map<DateTime, List<String>> _events = {};
  final TextEditingController _eventController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  List<String> _getEventsForDay(DateTime day) {
    // Zeitstempel abschneiden, damit nur das Datum verglichen wird (Logik-Prämisse)
    final normalized = DateTime(day.year, day.month, day.day);
    return _events[normalized] ?? [];
  }

  void _addEvent() {
    if (_eventController.text.isEmpty) return;
    final normalized = DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day);
    setState(() {
      if (_events[normalized] != null) {
        _events[normalized]!.add(_eventController.text);
      } else {
        _events[normalized] = [_eventController.text];
      }
    });
    _eventController.clear();
    Navigator.pop(context);
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Neuen Termin erstellen'),
        content: TextField(
          controller: _eventController,
          decoration: const InputDecoration(hintText: 'Titel des Termins'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen'),
          ),
          ElevatedButton(
            onPressed: _addEvent,
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2000, 1, 1),
            lastDay: DateTime.utc(2100, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            startingDayOfWeek: StartingDayOfWeek.monday,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            eventLoader: _getEventsForDay,
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Colors.green.shade300,
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
              markerDecoration: const BoxDecoration(
                color: Colors.deepOrange,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(height: 8.0),
          Expanded(
            child: ListView(
              children: _getEventsForDay(_selectedDay ?? _focusedDay)
                  .map((event) => Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: const Icon(Icons.event, color: Colors.green),
                          title: Text(event),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        tooltip: 'Termin hinzufügen',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// =====================================================================
// WIDGET 2: INFO TEXT BOX 
// =====================================================================
class InfoTab extends StatelessWidget {
  const InfoTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Text(
          'Tagesinformationen',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 16),
        ExpansionTile(
          title: Text('Wettervorhersage'),
          leading: Icon(Icons.wb_sunny),
          children: [
            Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('Heute wird es sonnig bei 24 Grad. Perfektes Wetter zum Programmieren!'),
            ),
          ],
        ),
      ],
    );
  }
}

// =====================================================================
// WIDGET 3: HISTORISCHE EREIGNISSE 
// =====================================================================
class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  List<dynamic> _historyEvents = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    
    // Wikipedia API 'On this day' 
    final url = Uri.parse('https://de.wikipedia.org/api/rest_v1/feed/onthisday/events/$month/$day');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _historyEvents = data['events'] ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Fehler beim Laden (${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Verbindungsfehler zur Wikipedia-API';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage.isNotEmpty) {
      return Center(child: Text(_errorMessage));
    }
    if (_historyEvents.isEmpty) {
      return const Center(child: Text('Keine Ereignisse für heute gefunden.'));
    }

    return ListView.builder(
      itemCount: _historyEvents.length, 
      itemBuilder: (context, index) {
        final event = _historyEvents[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: const Icon(Icons.history_edu, color: Colors.blueGrey),
            title: Text('Im Jahr ${event['year']}'),
            subtitle: Text(event['text'] ?? 'Keine Beschreibung verfügbar.'),
          ),
        );
      },
    );
  }
}

// =====================================================================
// WIDGET 4: FEIERTAGE API (NEU)
// =====================================================================
class HolidaysTab extends StatefulWidget {
  const HolidaysTab({super.key});

  @override
  State<HolidaysTab> createState() => _HolidaysTabState();
}

class _HolidaysTabState extends State<HolidaysTab> {
  List<dynamic> _holidays = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchHolidays();
  }

  Future<void> _fetchHolidays() async {
    final year = DateTime.now().year;
    // Nager.Date Public Holiday API für Deutschland
    final url = Uri.parse('https://date.nager.at/api/v3/PublicHolidays/$year/DE');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _holidays = data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Fehler beim Laden (${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Verbindungsfehler zur Feiertags-API';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage.isNotEmpty) {
      return Center(child: Text(_errorMessage));
    }
    if (_holidays.isEmpty) {
      return const Center(child: Text('Keine Feiertage gefunden.'));
    }

    return ListView.builder(
      itemCount: _holidays.length, 
      itemBuilder: (context, index) {
        final holiday = _holidays[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: const Icon(Icons.flag, color: Colors.red),
            title: Text(holiday['localName'] ?? ''),
            subtitle: Text('Datum: ${holiday['date']}'),
          ),
        );
      },
    );
  }
}
