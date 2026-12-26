import java.util.Collections;
import java.util.Comparator;

// Running totals for a group of flights (an airport, a route, or everything)
class Summary {
  String name;
  int flights, cancelled, diverted, landed;
  long totalMiles, totalLateMinutes;
  HashMap<String, Integer> airlines = new HashMap<String, Integer>();

  Summary(String name) {
    this.name = name;
  }

  void add(Flight f) {
    flights++;
    totalMiles += f.miles;
    if (f.cancelled) cancelled++;
    if (f.diverted) diverted++;
    if (f.hasDelay) {
      landed++;
      totalLateMinutes += max(0, f.delay);  // early arrivals count as 0 minutes late
    }
    airlines.put(f.airline, airlines.getOrDefault(f.airline, 0) + 1);
  }

  float averageMiles() {
    return flights == 0 ? 0 : totalMiles / float(flights);
  }

  float averageDelay() {
    return landed == 0 ? 0 : totalLateMinutes / float(landed);
  }

  String topAirline() {
    String best = "-";
    int most = 0;
    for (String code : airlines.keySet()) {
      if (airlines.get(code) > most) {
        most = airlines.get(code);
        best = code;
      }
    }
    return best;
  }
}

// The choices made in the four dropdowns. Index 0 always means "no filter".
final String[] STATUS_OPTIONS = {"All flights", "Cancelled", "Diverted"};
final String[] DISTANCE_OPTIONS = {"Any distance", "0 - 499 mi", "500 - 999 mi", "1000 - 1999 mi", "2000+ mi"};
final int[] DISTANCE_LIMITS = {0, 500, 1000, 2000, 100000};
final String[] VIEW_OPTIONS = {"Both ends", "Departures", "Arrivals"};

class Filters {
  int status, date, distance, view;

  boolean matches(Flight f) {
    if (status == 1 && !f.cancelled) return false;
    if (status == 2 && !f.diverted) return false;
    if (date > 0 && !f.date.equals(data.dates[date - 1])) return false;
    if (distance > 0 && (f.miles < DISTANCE_LIMITS[distance - 1] || f.miles >= DISTANCE_LIMITS[distance])) return false;
    return true;
  }
}

// Groups the matching flights by airport
ArrayList<Summary> summariseAirports(Filters filters) {
  HashMap<String, Summary> byCode = new HashMap<String, Summary>();
  for (Flight f : data.flights) {
    if (!filters.matches(f)) continue;
    if (filters.view != 2) addTo(byCode, f.origin, f);  // departures
    if (filters.view != 1) addTo(byCode, f.dest, f);    // arrivals
  }
  return new ArrayList<Summary>(byCode.values());
}

void addTo(HashMap<String, Summary> groups, String key, Flight f) {
  if (!groups.containsKey(key)) groups.put(key, new Summary(key));
  groups.get(key).add(f);
}

// Biggest first; ties go alphabetically so the order never jumps about
void sortByFlights(ArrayList<Summary> list) {
  Collections.sort(list, new Comparator<Summary>() {
    public int compare(Summary a, Summary b) {
      return a.flights != b.flights ? b.flights - a.flights : a.name.compareTo(b.name);
    }
  });
}

void sortByMiles(ArrayList<Summary> list) {
  Collections.sort(list, new Comparator<Summary>() {
    public int compare(Summary a, Summary b) {
      int result = Float.compare(b.averageMiles(), a.averageMiles());
      return result != 0 ? result : a.name.compareTo(b.name);
    }
  });
}
