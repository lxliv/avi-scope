// The plotting area shared by the charts
final float PLOT_X = 120, PLOT_Y = 285, PLOT_W = 1320, PLOT_H = 440;

void drawChart(int type, ArrayList<Summary> byDistance, ArrayList<Summary> byTraffic, ArrayList<Flight> flights) {
  String[] titles = {
    "Longest average flight distance: top 10 airports",
    "Longest average flight distance: top 10 airports",
    "Share of flights: the 8 busiest airports",
    "Flights against average distance, per airport",
    "How long are the flights?"
  };
  label(titles[type], APP_W / 2, 248, 22, TEXT, CENTER);

  if (flights.size() == 0) {
    label("No flights match these filters", APP_W / 2, 480, 20, MUTED, CENTER);
    return;
  }

  if (type == 0 || type == 1) rankingChart(byDistance, type == 1);
  else if (type == 2) pieChart(byTraffic);
  else if (type == 3) scatterPlot(byTraffic);
  else histogram(flights);
}

// Rounds up to a tidy number for the top of an axis (e.g. 2,431 becomes 2,500)
float niceMax(float value) {
  float magnitude = pow(10, floor(log(max(value, 1)) / log(10)));
  for (float step : new float[] {1, 2, 2.5, 4, 5, 10}) {
    if (step * magnitude >= value) return step * magnitude;
  }
  return 10 * magnitude;
}

// Horizontal grid lines with their values
void yAxis(float top, String title) {
  for (int i = 0; i <= 5; i++) {
    float y = PLOT_Y + PLOT_H - PLOT_H * i / 5;
    stroke(LINE);
    line(PLOT_X, y, PLOT_X + PLOT_W, y);
    float value = top * i / 5;
    label(value == int(value) ? nfc(int(value)) : nf(value, 0, 1), PLOT_X - 10, y - 1, 12, MUTED, RIGHT);
  }
  pushMatrix();
  translate(42, PLOT_Y + PLOT_H / 2);
  rotate(-HALF_PI);
  label(title, 0, 0, 13, MUTED, CENTER);
  popMatrix();
}

void rankingChart(ArrayList<Summary> list, boolean asLine) {
  int n = min(10, list.size());
  float top = niceMax(list.get(0).averageMiles());
  yAxis(top, "Average distance (miles)");
  float slot = PLOT_W / n;
  Summary hovered = null;
  float previousX = 0, previousY = 0;

  for (int i = 0; i < n; i++) {
    Summary s = list.get(i);
    float x = PLOT_X + slot * (i + 0.5);
    float y = PLOT_Y + PLOT_H - PLOT_H * s.averageMiles() / top;
    float barW = min(80, slot * 0.6);
    boolean hover = mouseIn(x - barW / 2, PLOT_Y, barW, PLOT_H);
    if (hover) hovered = s;

    if (asLine) {
      stroke(GOLD);
      strokeWeight(2.5);
      if (i > 0) line(previousX, previousY, x, y);
      strokeWeight(1);
      fill(hover ? GOLD_SOFT : BG);
      circle(x, y, hover ? 14 : 10);
    } else {
      noStroke();
      fill(hover ? GOLD_SOFT : GOLD);
      rect(x - barW / 2, y, barW, PLOT_Y + PLOT_H - y, 6, 6, 0, 0);
    }
    label(s.name, x, PLOT_Y + PLOT_H + 18, 13, TEXT, CENTER);
    label(nfc(round(s.averageMiles())), x, y - 14, 12, MUTED, CENTER);
    previousX = x;
    previousY = y;
  }
  if (hovered != null) {
    tooltip(data.cities.get(hovered.name) + ": " + nfc(round(hovered.averageMiles())) + " mi over " + hovered.flights + " flights");
  }
}

void pieChart(ArrayList<Summary> list) {
  int slices = min(8, list.size());
  int total = 0, shown = 0;
  for (Summary s : list) total += s.flights;

  float cx = 560, cy = 510, r = 230;
  float mouseAngle = atan2(my - cy, mx - cx);
  if (mouseAngle < -HALF_PI) mouseAngle += TWO_PI;  // the pie starts at 12 o'clock

  float angle = -HALF_PI;
  String hovered = null;
  for (int i = 0; i <= slices; i++) {
    // The final slice groups every other airport together
    int count = i < slices ? list.get(i).flights : total - shown;
    if (count == 0) continue;
    shown += count;
    String name = i < slices ? list.get(i).name + "  " + data.cities.get(list.get(i).name) : "All other airports";
    float sweep = TWO_PI * count / total;
    boolean hover = dist(mx, my, cx, cy) < r && mouseAngle >= angle && mouseAngle < angle + sweep;
    color c = i < slices ? lerpColor(GOLD_SOFT, #3D6FB4, i / float(max(1, slices - 1))) : LINE;

    stroke(PANEL);
    strokeWeight(2);
    fill(c);
    arc(cx, cy, hover ? r * 2 + 18 : r * 2, hover ? r * 2 + 18 : r * 2, angle, angle + sweep, PIE);
    strokeWeight(1);

    String share = nf(100.0 * count / total, 0, 1) + "%";
    noStroke();
    fill(c);
    rect(900, 315 + i * 44, 18, 18, 4);
    label(name, 930, 323 + i * 44, 16, TEXT, LEFT);
    label(share, 1380, 323 + i * 44, 16, MUTED, RIGHT);
    if (hover) hovered = name + ": " + count + " (" + share + ")";
    angle += sweep;
  }
  if (hovered != null) tooltip(hovered);
}

// One dot per airport, with a line of best fit
void scatterPlot(ArrayList<Summary> list) {
  float maxFlights = 0, maxMiles = 0;
  for (Summary s : list) {
    maxFlights = max(maxFlights, s.flights);
    maxMiles = max(maxMiles, s.averageMiles());
  }
  float topX = niceMax(maxFlights);
  float topY = niceMax(maxMiles);
  yAxis(topY, "Average distance (miles)");
  for (int i = 0; i <= 5; i++) {
    label(nfc(round(topX * i / 5)), PLOT_X + PLOT_W * i / 5, PLOT_Y + PLOT_H + 18, 12, MUTED, CENTER);
  }
  label("Number of flights", PLOT_X + PLOT_W / 2, PLOT_Y + PLOT_H + 45, 13, MUTED, CENTER);

  Summary hovered = null;
  float n = list.size(), sumX = 0, sumY = 0, sumXY = 0, sumXX = 0;
  for (Summary s : list) {
    float x = PLOT_X + PLOT_W * s.flights / topX;
    float y = PLOT_Y + PLOT_H - PLOT_H * s.averageMiles() / topY;
    boolean hover = dist(mx, my, x, y) < 7;
    if (hover) hovered = s;
    noStroke();
    fill(GOLD, hover ? 255 : 170);
    circle(x, y, hover ? 15 : 9);
    sumX += s.flights;
    sumY += s.averageMiles();
    sumXY += s.flights * s.averageMiles();
    sumXX += sq(s.flights);
  }

  // Least-squares best fit: y = intercept + slope * x
  float spread = n * sumXX - sumX * sumX;
  if (spread != 0) {
    float slope = (n * sumXY - sumX * sumY) / spread;
    float intercept = (sumY - slope * sumX) / n;
    stroke(TEXT, 120);
    clip(PLOT_X * uiScale, PLOT_Y * uiScale, PLOT_W * uiScale, PLOT_H * uiScale);
    line(PLOT_X, PLOT_Y + PLOT_H - PLOT_H * intercept / topY,
      PLOT_X + PLOT_W, PLOT_Y + PLOT_H - PLOT_H * (intercept + slope * topX) / topY);
    noClip();
  }
  if (hovered != null) {
    tooltip(hovered.name + ": " + hovered.flights + " flights, " + nfc(round(hovered.averageMiles())) + " mi average");
  }
}

// Counts flights in 500 mile bands
void histogram(ArrayList<Flight> flights) {
  final int BAND = 500;
  int longest = 0;
  for (Flight f : flights) longest = max(longest, f.miles);
  int[] counts = new int[longest / BAND + 1];
  for (Flight f : flights) counts[f.miles / BAND]++;

  int most = 0;
  for (int c : counts) most = max(most, c);
  float top = niceMax(most);
  yAxis(top, "Flights");

  float slot = PLOT_W / counts.length;
  String hovered = null;
  for (int i = 0; i < counts.length; i++) {
    float x = PLOT_X + slot * i;
    float h = PLOT_H * counts[i] / top;
    boolean hover = mouseIn(x, PLOT_Y, slot, PLOT_H);
    noStroke();
    fill(hover ? GOLD_SOFT : GOLD);
    rect(x + 2, PLOT_Y + PLOT_H - h, slot - 4, h, 4, 4, 0, 0);
    label(nfc(i * BAND), x, PLOT_Y + PLOT_H + 18, 12, MUTED, CENTER);
    if (hover) hovered = nfc(i * BAND) + " to " + nfc((i + 1) * BAND - 1) + " mi: " + counts[i] + " flights";
  }
  label("Distance (miles)", PLOT_X + PLOT_W / 2, PLOT_Y + PLOT_H + 45, 13, MUTED, CENTER);
  if (hovered != null) tooltip(hovered);
}
