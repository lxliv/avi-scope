// One flight, i.e. one row of the CSV
class Flight {
  String date;        // "01/01/2022"
  String airline, origin, originCity, dest, destCity;
  int miles;
  boolean cancelled, diverted;
  int delay;          // minutes late on arrival (negative = early)
  boolean hasDelay;   // false if it never landed

  Flight(TableRow row) {
    date = split(row.getString("FL_DATE"), ' ')[0];
    airline = row.getString("MKT_CARRIER");
    origin = row.getString("ORIGIN");
    originCity = row.getString("ORIGIN_CITY_NAME");
    dest = row.getString("DEST");
    destCity = row.getString("DEST_CITY_NAME");
    miles = int(row.getFloat("DISTANCE"));
    cancelled = row.getFloat("CANCELLED") > 0;
    diverted = row.getFloat("DIVERTED") > 0;

    String scheduled = row.getString("CRS_ARR_TIME");
    String actual = row.getString("ARR_TIME");
    hasDelay = !cancelled && !diverted && actual != null && actual.length() > 0;
    if (hasDelay) delay = minutesBetween(int(scheduled), int(actual));
  }

  // Times are written as hhmm (e.g. 1430). Also handles flights that cross midnight.
  int minutesBetween(int scheduled, int actual) {
    int diff = (actual / 100 * 60 + actual % 100) - (scheduled / 100 * 60 + scheduled % 100);
    if (diff < -720) diff += 1440;
    if (diff > 720) diff -= 1440;
    return diff;
  }
}

// Loads the CSV once and remembers each airport's city
class FlightData {
  ArrayList<Flight> flights = new ArrayList<Flight>();
  HashMap<String, String> cities = new HashMap<String, String>();
  String[] dates;

  FlightData(String file) {
    // loadTable understands quoted values such as "New York, NY"
    for (TableRow row : loadTable(file, "header").rows()) {
      Flight f = new Flight(row);
      flights.add(f);
      cities.put(f.origin, f.originCity);
      cities.put(f.dest, f.destCity);
    }
    // A TreeSet removes duplicates and keeps the dates in order
    java.util.TreeSet<String> unique = new java.util.TreeSet<String>();
    for (Flight f : flights) unique.add(f.date);
    dates = unique.toArray(new String[0]);
  }
}
