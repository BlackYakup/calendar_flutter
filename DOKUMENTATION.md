# Kalender App - Architektur & Änderungen

Dieses Dokument liefert eine Übersicht über die getätigten Änderungen, um die App moderner, responsiver und API-gestützt zu machen.

## 1. Auflösung der "Magic Numbers" und Responsivität
Die vorherige, manuelle Implementation des Kalenders beruhte auf statischen Grids und festen Werten (wie `itemCount: 42`). Dies führte oft zu Problemen auf stark unterschiedlichen Bildschirmformaten und war schwer wartbar. 
**Lösung:** Wir haben die Abhängigkeit `table_calendar` genutzt (die bereits im Projekt definiert war). Sie berechnet das Monatsblatt, den Offsets und die Schaltjahre dynamisch nach der Flutter-Logik und reagiert von selbst flexibel auf die Fenstergrößen in Windows und Mobile.

## 2. Termine erstellen (Local State)
Der Kalender ist jetzt interaktiv:
- Über den **FloatingActionButton** können Termine für den aktuell ausgewählten Tag erstellt werden.
- Die Termine werden logikbasiert in einer `Map<DateTime, List<String>>` gespeichert.
- Die Liste der anstehenden Events wird direkt unterhalb des interaktiven Kalenders angezeigt.
- Ein farblicher Marker im Kalender verdeutlicht Tage, für die es Einträge gibt.

## 3. Historische Ereignisse (Wikipedia REST API)
Der "Historie"-Tab verwendet keine fest formatierten Dummy-Daten mehr. Stattdessen ruft er asynchron die Wikipedia-API auf.
* **Endpoint**: `https://de.wikipedia.org/api/rest_v1/feed/onthisday/events/{month}/{day}`
* **Logik**: Das Script berechnet automatisch den heutigen Tag und den Monat im `MM`/`DD` Format und holt sich die exakten Ereignisse von "Heute vor X Jahren".

## 4. Feiertage (Nager.Date API)
Als neuer, vierter Tab in der NavigationBar wurden "Feiertage" hinzugefügt.
* **Endpoint**: `https://date.nager.at/api/v3/PublicHolidays/{year}/DE`
* **Logik**: Zieht live alle Feiertage des aktuell berechneten Jahres für Deutschland und stellt sie in einer übersichtlichen `ListView` bereit.

## Zusammenfassung State & Module
- **`MainNavigationScreen`**: Kontrolliert den Wechsel zwischen den 4 Modulen über die `NavigationBar`.
- **`CalendarTab`**: Managed den fokussierten Tag und die Event-Map.
- **`InfoTab`**: Statische Tagesinfos.
- **`HistoryTab`**: Fetcht JSON-Daten onInit, zeigt Ladekreis (`CircularProgressIndicator`) während des HTTP-Calls.
- **`HolidaysTab`**: Fetcht JSON-Daten onInit, fängt ebenfalls Fehler ab und stellt diese responsiv dar.