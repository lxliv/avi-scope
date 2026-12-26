// The map. State outlines and airport positions were prepared ahead of time
// (see data/), in a 975 x 610 picture that we scale up to fit the screen.
class Route {
  String a, b;
  Summary summary;
  float ax, ay, bx, by, cx, cy;  // two ends and the curve's control point

  Route(String a, String b) {
    this.a = a;
    this.b = b;
    summary = new Summary(a + " - " + b);
  }

  // Once the airport positions are known, bend the line upwards a little
  void place(PVector from, PVector to) {
    ax = from.x;
    ay = from.y;
    bx = to.x;
    by = to.y;
    float bend = dist(ax, ay, bx, by) * 0.18;
    cx = (ax + bx) / 2;
    cy = max((ay + by) / 2 - bend, 100);  // never arc up past the top of the map
  }

  float pointX(float t) {
    return bezierPoint(ax, cx, cx, bx, t);
  }

  float pointY(float t) {
    return bezierPoint(ay, cy, cy, by, t);
  }

  // How close is the mouse to the curve?
  float distanceToMouse() {
    float best = 100000;
    for (int i = 0; i <= 60; i++) {
      best = min(best, dist(mx, my, pointX(i / 60.0), pointY(i / 60.0)));
    }
    return best;
  }

  void drawCurve() {
    noFill();
    bezier(ax, ay, cx, cy, cx, cy, bx, by);
  }
}

class MapScreen extends Screen {
  final int BUSIEST_SHOWN = 60;
  final float MAP_X = 30, MAP_Y = 80, MAP_SCALE = 1.15;

  HashMap<String, PVector> airports = new HashMap<String, PVector>();
  HashMap<String, Summary> traffic = new HashMap<String, Summary>();
  ArrayList<Route> routes = new ArrayList<Route>();
  PGraphics background;  // the states never change, so they are drawn only once

  String selectedAirport = null;
  Route selectedRoute = null;
  String hoverAirport = null;
  Route hoverRoute = null;

  MapScreen() {
    for (TableRow row : loadTable("airports.csv", "header").rows()) {
      airports.put(row.getString("code"),
        new PVector(MAP_X + row.getFloat("x") * MAP_SCALE, MAP_Y + row.getFloat("y") * MAP_SCALE));
    }

    // A to B and B to A share one line on the map
    HashMap<String, Route> byPair = new HashMap<String, Route>();
    for (Flight f : data.flights) {
      addTo(traffic, f.origin, f);
      addTo(traffic, f.dest, f);
      boolean inOrder = f.origin.compareTo(f.dest) < 0;
      String a = inOrder ? f.origin : f.dest;
      String b = inOrder ? f.dest : f.origin;
      if (!airports.containsKey(a) || !airports.containsKey(b)) continue;
      if (!byPair.containsKey(a + b)) {
        Route r = new Route(a, b);
        r.place(airports.get(a), airports.get(b));
        byPair.put(a + b, r);
        routes.add(r);
      }
      byPair.get(a + b).summary.add(f);
    }
    java.util.Collections.sort(routes, new java.util.Comparator<Route>() {
      public int compare(Route p, Route q) {
        return q.summary.flights != p.summary.flights ? q.summary.flights - p.summary.flights
          : p.summary.name.compareTo(q.summary.name);
      }
    });
    drawBackground();
  }

  void drawBackground() {
    // Drawn at the window's real resolution so the outlines stay sharp
    background = createGraphics(int(1140 * uiScale), int(720 * uiScale));
    background.beginDraw();
    background.scale(uiScale);
    background.translate(-20, -70);
    background.fill(PANEL_2);
    background.stroke(LINE);
    background.strokeWeight(1.2);
    for (String line : loadStrings("us_states.txt")) {
      background.beginShape();
      for (String pair : split(line, ';')) {
        float[] p = float(split(pair, ' '));
        background.vertex(MAP_X + p[0] * MAP_SCALE, MAP_Y + p[1] * MAP_SCALE);
      }
      background.endShape(CLOSE);
    }
    background.endDraw();
  }

  // Which routes should be visible right now?
  boolean isShown(Route r, int rank) {
    String focus = selectedAirport != null ? selectedAirport : hoverAirport;
    if (focus != null) return r.a.equals(focus) || r.b.equals(focus);
    return rank < BUSIEST_SHOWN;
  }

  void findHover() {
    hoverAirport = null;
    hoverRoute = null;
    if (mx > 1160) return;  // the mouse is over the side panel

    float closest = 9;
    for (String code : traffic.keySet()) {
      PVector p = airports.get(code);
      if (p != null && dist(mx, my, p.x, p.y) < closest) {
        closest = dist(mx, my, p.x, p.y);
        hoverAirport = code;
      }
    }
    if (hoverAirport != null) return;

    closest = 7;
    for (int i = 0; i < routes.size(); i++) {
      if (!isShown(routes.get(i), i)) continue;
      float d = routes.get(i).distanceToMouse();
      if (d < closest) {
        closest = d;
        hoverRoute = routes.get(i);
      }
    }
  }

  void draw() {
    panel(20, 70, 1140, 720);
    image(background, 20, 70, 1140, 720);
    findHover();
    if (hoverAirport != null || hoverRoute != null) cursor(HAND);

    boolean focused = selectedAirport != null || hoverAirport != null;
    float time = millis() * 0.00012;

    for (int i = 0; i < routes.size(); i++) {
      Route r = routes.get(i);
      if (!isShown(r, i)) continue;
      boolean strong = r == hoverRoute || r == selectedRoute;
      stroke(strong ? GOLD_SOFT : color(GOLD, focused ? 150 : 90));
      strokeWeight(strong ? 3.5 : 1.3);
      r.drawCurve();

      // A dot travelling along the route (each starts at a different point)
      float t = (time + i * 0.137) % 1;
      noStroke();
      fill(GOLD_SOFT);
      circle(r.pointX(t), r.pointY(t), strong ? 8 : 4);
    }

    for (String code : traffic.keySet()) {
      PVector p = airports.get(code);
      if (p == null) continue;
      boolean strong = code.equals(hoverAirport) || code.equals(selectedAirport);
      float size = 4 + sqrt(traffic.get(code).flights) * 0.7;  // busier = bigger
      stroke(strong ? TEXT : GOLD);
      strokeWeight(strong ? 2.5 : 1);
      fill(strong ? GOLD : BG);
      circle(p.x, p.y, size);
      if (strong || traffic.get(code).flights >= 90) {
        label(code, p.x, p.y - size / 2 - 9, 12, TEXT, CENTER);
      }
    }
    strokeWeight(1);

    PVector sanJuan = airports.get("SJU");
    if (sanJuan != null && traffic.containsKey("SJU")) label("Puerto Rico", sanJuan.x, sanJuan.y + 18, 11, MUTED, CENTER);

    drawSidePanel();

    if (hoverAirport != null) {
      tooltip(data.cities.get(hoverAirport) + " (" + hoverAirport + "): " + traffic.get(hoverAirport).flights + " flights");
    } else if (hoverRoute != null) {
      tooltip(hoverRoute.summary.name + ": " + hoverRoute.summary.flights + " flights, click for details");
    }
  }

  void drawSidePanel() {
    panel(1180, 70, 300, 720);
    if (selectedRoute != null) {
      details("Route", selectedRoute.summary.name,
        data.cities.get(selectedRoute.a) + " and " + data.cities.get(selectedRoute.b), selectedRoute.summary);
    } else if (selectedAirport != null) {
      details("Airport", selectedAirport, data.cities.get(selectedAirport), traffic.get(selectedAirport));
    } else {
      label("Flight route map", 1200, 105, 22, TEXT, LEFT);
      label("Showing the " + BUSIEST_SHOWN + " busiest routes.", 1200, 145, 14, MUTED, LEFT);
      label("Hover an airport to see its routes.", 1200, 170, 14, MUTED, LEFT);
      label("Click an airport or route for details.", 1200, 195, 14, MUTED, LEFT);
      label("BUSIEST ROUTES", 1200, 250, 13, GOLD, LEFT);
      for (int i = 0; i < min(10, routes.size()); i++) {
        label(routes.get(i).summary.name, 1200, 285 + i * 30, 16, TEXT, LEFT);
        label(str(routes.get(i).summary.flights), 1460, 285 + i * 30, 16, MUTED, RIGHT);
      }
    }
  }

  void details(String kind, String title, String subtitle, Summary s) {
    label(kind.toUpperCase(), 1200, 100, 13, GOLD, LEFT);
    label(title, 1200, 135, 30, TEXT, LEFT);
    textSize(13);
    fill(MUTED);
    textAlign(LEFT, TOP);
    text(subtitle, 1200, 160, 265, 50);

    String[] names = {"Flights", "Average distance", "Average arrival delay", "Cancelled", "Diverted", "Top airline"};
    String[] values = {str(s.flights), nfc(round(s.averageMiles())) + " mi", nf(s.averageDelay(), 0, 1) + " min",
      str(s.cancelled), str(s.diverted), s.topAirline()};
    for (int i = 0; i < names.length; i++) {
      label(names[i], 1200, 245 + i * 62, 13, MUTED, LEFT);
      label(values[i], 1200, 270 + i * 62, 22, TEXT, LEFT);
    }

    boolean hover = mouseIn(1200, 725, 260, 40);
    if (hover) cursor(HAND);
    stroke(GOLD);
    fill(hover ? PANEL_2 : PANEL);
    rect(1200, 725, 260, 40, 20);
    label("Back to all routes", 1330, 744, 14, GOLD, CENTER);
  }

  void click() {
    if (mx > 1160) {
      if ((selectedRoute != null || selectedAirport != null) && mouseIn(1200, 725, 260, 40)) {
        selectedRoute = null;
        selectedAirport = null;
        playClick();
      }
      return;
    }
    findHover();
    if (hoverAirport != null) {
      selectedAirport = hoverAirport;
      selectedRoute = null;
      playClick();
    } else if (hoverRoute != null) {
      selectedRoute = hoverRoute;
      playClick();
    } else {
      selectedRoute = null;
      selectedAirport = null;
    }
  }
}
