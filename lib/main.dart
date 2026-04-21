import 'package:flutter/material.dart';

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
      // SONDERAUFGABE (Desktop-Ansicht): 
      // Zentriert die App und gibt ihr eine maximale Breite, 
      // damit sie auf großen Bildschirmen nicht endlos in die Breite gezogen wird.
      builder: (context, child) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: child,
          ),
        );
      },
      home: const MainNavigationScreen(),
    );
  }
}

// =====================================================================
// STATE MANAGEMENT & NAVIGATION (Anforderung: BottomNavigationBar)
// =====================================================================
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  
  // State: Auf dargestelltes Datum beschränken (Anforderung Screenshot 1)
  final DateTime _currentDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    // Die drei verschiedenen Ansichten
    final List<Widget> screens = [
      CalendarTab(currentDate: _currentDate),
      const InfoTab(),
      const HistoryTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Projekt'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: screens[_currentIndex], // Zeigt das aktuell gewählte Widget an
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'Kalender'),
          BottomNavigationBarItem(icon: Icon(Icons.info), label: 'Info'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Historie'),
        ],
      ),
    );
  }
}

// =====================================================================
// WIDGET 1: KALENDERBLATT (Mit korrekter Tages-Logik und Offset)
// =====================================================================
class CalendarTab extends StatelessWidget {
  final DateTime currentDate;

  const CalendarTab({super.key, required this.currentDate});

  // Logik-Anforderung: "den wievielten Montag/Dienstag etc. wir haben"
  String _getNthWeekdayString(DateTime date) {
    int occurrence = ((date.day - 1) / 7).floor() + 1;
    List<String> weekdays = ['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag'];
    return '$occurrence. ${weekdays[date.weekday - 1]} im Monat';
  }

  @override
  Widget build(BuildContext context) {
    // === KALENDER LOGIK BERECHNUNGEN ===
    
    // 1. Finde heraus, wie viele Tage der aktuelle Monat hat (Tag 0 des nächsten Monats = letzter Tag dieses Monats)
    int daysInMonth = DateTime(currentDate.year, currentDate.month + 1, 0).day;
    
    // 2. Finde heraus, auf welchen Wochentag der 1. des Monats fällt
    DateTime firstDayOfMonth = DateTime(currentDate.year, currentDate.month, 1);
    
    // Wochentage in Dart: 1 = Montag, ..., 7 = Sonntag. 
    // Wir brauchen einen Offset (Versatz) von 0 für Montag, 1 für Dienstag, etc.
    int offset = firstDayOfMonth.weekday - 1;

    // Kopfzeile der Wochentage
    final List<String> weekdayHeaders = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

    return Column(
      children: [
        // Info-Header für die mathematische Berechnung
        Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          color: Colors.green.shade50,
          child: Column(
            children: [
              Text(
                'Heute ist der ${currentDate.day}.${currentDate.month}.${currentDate.year}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Das ist der ${_getNthWeekdayString(currentDate)}',
                style: TextStyle(color: Colors.green.shade800),
              ),
            ],
          ),
        ),
        
        // NEU: Wochentags-Kopfzeile
        Padding(
          padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekdayHeaders.map((day) => 
              Expanded(
                child: Center(
                  child: Text(day, style: const TextStyle(fontWeight: FontWeight.bold))
                )
              )
            ).toList(),
          ),
        ),

        // Das eigentliche Raster mit Logik
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7, // 7 Tage die Woche
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
              childAspectRatio: 1.0, // Quadratische Kästchen
            ),
            // 42 Felder (6 Reihen * 7 Tage) reicht aus, um jeden Monat abzudecken
            itemCount: 42, 
            itemBuilder: (context, index) {
              
              // === DIE ALGORITHMUS LÖSUNG ===
              // Ziehe den Versatz ab, um den echten Kalendertag zu bekommen
              int dayNumber = index - offset + 1;
              
              // Prüfe, ob das Kästchen VOR dem 1. oder NACH dem Monatsende liegt
              bool isEmptyBox = dayNumber < 1 || dayNumber > daysInMonth;
              bool isToday = dayNumber == currentDate.day;

              // Wenn es ein leeres Kästchen ist (also Vormonat oder Folgemonat)
              if (isEmptyBox) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100, // Sehr helles Grau, um es auszublenden
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }

              // Normales Kästchen mit Datum zeichnen
              return Container(
                decoration: BoxDecoration(
                  color: isToday ? Colors.green : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: Center(
                  child: Text(
                    '$dayNumber',
                    style: TextStyle(
                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                      color: isToday ? Colors.white : Colors.black,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// =====================================================================
// WIDGET 2: INFO TEXT BOX (Anforderung: Expandables verwenden)
// =====================================================================
class InfoTab extends StatelessWidget {
  const InfoTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Scrollbares Layout für viel Text
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Text(
          'Tagesinformationen',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 16),
        // Hier ist das geforderte "Expandable"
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
        ExpansionTile(
          title: Text('Notizen für heute'),
          leading: Icon(Icons.note),
          children: [
            Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('1. Flutter Projekt abgeben\n2. Kaffee trinken\n3. Durchatmen'),
            ),
          ],
        ),
      ],
    );
  }
}

// =====================================================================
// WIDGET 3: HISTORISCHE EREIGNISSE (Anforderung: Scrollbares Layout)
// =====================================================================
class HistoryTab extends StatelessWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 10, // Dummy-Anzahl für Ereignisse
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: const Icon(Icons.history_edu),
            title: Text('Historisches Ereignis ${index + 1}'),
            subtitle: Text('An diesem Tag im Jahr ${1900 + (index * 10)} passierte etwas Wichtiges.'),
          ),
        );
      },
    );
  }
}