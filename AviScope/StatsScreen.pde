// Four filters across the top, a chart type switcher, and the chart itself
class StatsScreen extends Screen {
  final String[] CHARTS = {"Bar Chart", "Line Chart", "Pie Chart", "Scatter Plot", "Histogram"};
  int chart = 0;
  Filters filters = new Filters();
  Dropdown[] menus;

  // Worked out only when a filter changes, not on every frame
  ArrayList<Summary> byDistance, byTraffic;
  ArrayList<Flight> matching;

  StatsScreen() {
    String[] dateOptions = concat(new String[] {"All dates"}, data.dates);
    menus = new Dropdown[] {
      new Dropdown("Status", STATUS_OPTIONS, 40, 95, 340),
      new Dropdown("Date", dateOptions, 400, 95, 340),
      new Dropdown("Distance", DISTANCE_OPTIONS, 760, 95, 340),
      new Dropdown("Airports counted at", VIEW_OPTIONS, 1120, 95, 340)
    };
    refresh();
  }

  void refresh() {
    filters.status = menus[0].selected;
    filters.date = menus[1].selected;
    filters.distance = menus[2].selected;
    filters.view = menus[3].selected;

    byDistance = summariseAirports(filters);
    sortByMiles(byDistance);
    byTraffic = summariseAirports(filters);
    sortByFlights(byTraffic);
    matching = new ArrayList<Flight>();
    for (Flight f : data.flights) {
      if (filters.matches(f)) matching.add(f);
    }
  }

  void draw() {
    panel(20, 70, 1460, 80);
    for (Dropdown menu : menus) menu.drawBox();

    panel(20, 165, 1460, 625);
    for (int i = 0; i < CHARTS.length; i++) {
      float x = 40 + i * 135;
      boolean hover = mouseIn(x, 182, 125, 34);
      if (hover) cursor(HAND);
      noStroke();
      fill(i == chart ? GOLD : (hover ? LINE : PANEL_2));
      rect(x, 182, 125, 34, 17);
      label(CHARTS[i], x + 62, 198, 14, i == chart ? BG : TEXT, CENTER);
    }
    label(nfc(matching.size()) + " matching flights", 1455, 198, 14, MUTED, RIGHT);

    drawChart(chart, byDistance, byTraffic, matching);

    for (Dropdown menu : menus) menu.drawList();
  }

  void click() {
    // An open list gets the click first
    for (Dropdown menu : menus) {
      if (menu.open) {
        if (menu.choose()) {
          refresh();
          playClick();
        }
        menu.open = false;
        return;
      }
    }
    for (Dropdown menu : menus) {
      if (mouseIn(menu.x, menu.y, menu.w, menu.h)) {
        menu.open = true;
        playClick();
      }
    }
    for (int i = 0; i < CHARTS.length; i++) {
      if (mouseIn(40 + i * 135, 182, 125, 34)) {
        chart = i;
        playClick();
      }
    }
  }
}
