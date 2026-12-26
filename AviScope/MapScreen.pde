// The map screen: draws the USA, the flight routes and the pop-up with route details
float flightAnimationTime = 0;
float lastUpdateTime = 0;
// Gives each route its own starting point, so the arrows don't all move together
HashMap<String, Float> routeAnimationOffsets = new HashMap<String, Float>();
FlightRoute clickedRoute = null;
boolean showRoutePopup = false;
int popupCloseTime = 0;

void createDropdowns() {
}

void displayPanelWithMessage(String message, float yPosition) {
  float panelWidth = SCREENX - 200;
  float panelHeight = 200;
  float panelX = (SCREENX - panelWidth) / 2;
  float panelY = yPosition - panelHeight / 2;

  drawPanelWithShadow(panelX, panelY, panelWidth, panelHeight);

  fill(textColor);
  textSize(18);
  textAlign(CENTER, CENTER);
  text(message, SCREENX / 2, yPosition);
}

// Draws the whole map every frame: background, routes, hover effect, legend and pop-up
void drawFlightMap(float x, float y, float w, float h, String filterType, String dateRange, String distanceRange, String viewType) {
  float currentTime = millis() / 1000.0;
  float deltaTime = currentTime - lastUpdateTime;
  lastUpdateTime = currentTime;

  // Goes from 0 to 1 and wraps round: how far along its path each arrow is
  flightAnimationTime = (flightAnimationTime + deltaTime * 0.03) % 1.0;

  fill(#152338);
  noStroke();
  rect(x, y, w, h, 5);

  drawUSAMap(x, y, w, h);

  ArrayList<FlightRoute> routes = getFilteredFlightRoutes("N/A", "N/A", "N/A", "N/A");

  if (routes.size() == 0) {
    fill(textColor);
    textAlign(CENTER, CENTER);
    textSize(16);
    text("No flight routes available in the dataset", x + w/2, y + h/2);
    return;
  }

  boolean mouseOverAnyRoute = false;
  FlightRoute highlightedRoute = null;

  for (FlightRoute route : routes) {
    if (route.hasValidCoordinates()) {
      // Airport positions are stored as fractions (0 to 1), so scale them to the map's size
      float originX = x + route.originX * w;
      float originY = y + route.originY * h;
      float destX = x + route.destX * w;
      float destY = y + route.destY * h;

      boolean isWithinBounds = isPointWithinMap(originX, originY, x, y, w, h) &&
                               isPointWithinMap(destX, destY, x, y, w, h);

      if (!isWithinBounds) continue;

      String routeKey = route.originCode + "-" + route.destCode;
      if (!routeAnimationOffsets.containsKey(routeKey)) {
        routeAnimationOffsets.put(routeKey, (route.originCode.hashCode() % 100) / 100.0f);
      }
      float routeOffset = routeAnimationOffsets.get(routeKey);

      boolean isMouseOver = isMouseNearPath(mouseX, mouseY, originX, originY, destX, destY, 10);

      if (isMouseOver) {
        mouseOverAnyRoute = true;
        highlightedRoute = route;

        if (mousePressed && mouseButton == LEFT && !showRoutePopup) {
          clickedRoute = route;
          showRoutePopup = true;
          popupCloseTime = millis() + 10000;
          queryRouteData(route);
        }
      } else {
        drawFlightPath(originX, originY, destX, destY, false, flightAnimationTime + routeOffset);

        fill(#1A2942);
        stroke(#bf9b30);
        strokeWeight(1.5);
        ellipse(originX, originY, 8, 8);

        fill(#d4af37);
        stroke(255);
        strokeWeight(1);
        ellipse(destX, destY, 10, 10);

        fill(textColor);
        textSize(11);
        textAlign(CENTER, BOTTOM);
        text(route.originCode, originX, originY - 5);
        textAlign(CENTER, TOP);
        text(route.destCode, destX, destY + 5);
      }
    }
  }

  if (mouseOverAnyRoute && highlightedRoute != null) {
    float originX = x + highlightedRoute.originX * w;
    float originY = y + highlightedRoute.originY * h;
    float destX = x + highlightedRoute.destX * w;
    float destY = y + highlightedRoute.destY * h;

    String routeKey = highlightedRoute.originCode + "-" + highlightedRoute.destCode;
    float routeOffset = routeAnimationOffsets.containsKey(routeKey) ?
                        routeAnimationOffsets.get(routeKey) : 0.0;

    drawFlightPath(originX, originY, destX, destY, true, flightAnimationTime + routeOffset);

    fill(#1A2942);
    stroke(#bf9b30);
    strokeWeight(2.5);
    ellipse(originX, originY, 12, 12);

    fill(#d4af37);
    stroke(255);
    strokeWeight(2);
    ellipse(destX, destY, 14, 14);

    fill(textColor);
    textSize(13);
    textAlign(CENTER, BOTTOM);
    text(highlightedRoute.originCode, originX, originY - 7);
    textAlign(CENTER, TOP);
    text(highlightedRoute.destCode, destX, destY + 7);

    String infoText = highlightedRoute.originCode + " to " + highlightedRoute.destCode + " (Click for details)";

    fill(50, 220);
    noStroke();
    rectMode(CENTER);
    rect(mouseX, mouseY - 25, textWidth(infoText) + 20, 30, 5);

    fill(255);
    textAlign(CENTER, CENTER);
    textSize(12);
    text(infoText, mouseX, mouseY - 25);
    rectMode(CORNER);
  }

  drawMapLegend(x + 20, y + h - 80, 150, 60);

  if (showRoutePopup && millis() > popupCloseTime) {
    showRoutePopup = false;
    clickedRoute = null;
  }

  if (showRoutePopup && clickedRoute != null) {
    displayRoutePopup(clickedRoute, x + w/2, y + h/2);
  }
}

// A curved line from origin to destination with a moving arrow (a Bezier curve)
void drawFlightPath(float x1, float y1, float x2, float y2, boolean highlighted, float animationOffset) {
  float midX = (x1 + x2) / 2;
  float midY = (y1 + y2) / 2;
  float distance = dist(x1, y1, x2, y2);

  float dx = x2 - x1;
  float dy = y2 - y1;

  float curveScale = min(0.2, 40.0 / distance);
  float nx = -dy / distance * distance * curveScale;
  float ny = dx / distance * distance * curveScale;

  float cpX = midX + nx;
  float cpY = midY + ny;

  if (highlighted) {
    stroke(#bf9b30, 250);
    strokeWeight(3);
  } else {
    stroke(#bf9b30, 200);
    strokeWeight(2.5);
  }

  noFill();
  int segments = 30;
  beginShape();
  vertex(x1, y1);
  for (int i = 1; i < segments; i++) {
    float t = i / (float)segments;
    float px = bezierPoint(x1, cpX, cpX, x2, t);
    float py = bezierPoint(y1, cpY, cpY, y2, t);
    vertex(px, py);
  }
  vertex(x2, y2);
  endShape();

  float t = (animationOffset) % 1.0;

  float arrowX = bezierPoint(x1, cpX, cpX, x2, t);
  float arrowY = bezierPoint(y1, cpY, cpY, y2, t);

  float tDirection = min(t + 0.02, 0.99);
  float arrowX2 = bezierPoint(x1, cpX, cpX, x2, tDirection);
  float arrowY2 = bezierPoint(y1, cpY, cpY, y2, tDirection);

  float distToStart = dist(arrowX, arrowY, x1, y1);
  float distToEnd = dist(arrowX, arrowY, x2, y2);
  if (distToStart > 10 && distToEnd > 10 && distToStart + distToEnd < distance * 1.5) {
    float adx = arrowX2 - arrowX;
    float ady = arrowY2 - arrowY;
    float arrowLength = dist(arrowX, arrowY, arrowX2, arrowY2);

    if (arrowLength > 0) {
      adx = adx / arrowLength * 10;
      ady = ady / arrowLength * 10;

      if (highlighted) {
        fill(#d4af37, 250);
        stroke(#d4af37, 250);
        strokeWeight(2.5);
      } else {
        fill(#d4af37, 230);
        stroke(#d4af37, 230);
        strokeWeight(1.5);
      }

      pushMatrix();
      translate(arrowX, arrowY);
      rotate(atan2(ady, adx));
      triangle(0, 0, -10, -4, -10, 4);
      popMatrix();
    }
  }
}

void drawFlightPath(float x1, float y1, float x2, float y2, boolean highlighted) {
  drawFlightPath(x1, y1, x2, y2, highlighted, flightAnimationTime);
}

// Checks 20 points along the curve to see if the mouse is close to any of them
boolean isMouseNearPath(float mx, float my, float x1, float y1, float x2, float y2, float threshold) {
  float midX = (x1 + x2) / 2;
  float midY = (y1 + y2) / 2;
  float distance = dist(x1, y1, x2, y2);

  float dx = x2 - x1;
  float dy = y2 - y1;
  float nx = -dy / distance * distance * 0.2;
  float ny = dx / distance * distance * 0.2;

  float cpX = midX + nx;
  float cpY = midY + ny;

  int steps = 20;
  for (int i = 0; i <= steps; i++) {
    float t = i / (float)steps;
    float px = bezierPoint(x1, cpX, cpX, x2, t);
    float py = bezierPoint(y1, cpY, cpY, y2, t);

    if (dist(mx, my, px, py) < threshold) {
      return true;
    }
  }

  return false;
}

// Where each airport sits on the map: {across, down}, as fractions of width and height
void initializeAirportCoordinates() {
  airportCoordinates = new HashMap<String, float[]>();

  airportCoordinates.put("JFK", new float[] {0.85, 0.31});
  airportCoordinates.put("LGA", new float[] {0.84, 0.30});
  airportCoordinates.put("EWR", new float[] {0.83, 0.32});
  airportCoordinates.put("BOS", new float[] {0.89, 0.25});
  airportCoordinates.put("PHL", new float[] {0.82, 0.34});
  airportCoordinates.put("DCA", new float[] {0.80, 0.38});
  airportCoordinates.put("IAD", new float[] {0.79, 0.37});
  airportCoordinates.put("BWI", new float[] {0.80, 0.36});

  airportCoordinates.put("ATL", new float[] {0.69, 0.52});
  airportCoordinates.put("MIA", new float[] {0.78, 0.78});
  airportCoordinates.put("MCO", new float[] {0.78, 0.70});
  airportCoordinates.put("TPA", new float[] {0.73, 0.70});
  airportCoordinates.put("CLT", new float[] {0.75, 0.46});
  airportCoordinates.put("RDU", new float[] {0.78, 0.43});

  airportCoordinates.put("ORD", new float[] {0.60, 0.30});
  airportCoordinates.put("MDW", new float[] {0.61, 0.31});
  airportCoordinates.put("DTW", new float[] {0.69, 0.30});
  airportCoordinates.put("MSP", new float[] {0.49, 0.20});
  airportCoordinates.put("CLE", new float[] {0.71, 0.32});
  airportCoordinates.put("CVG", new float[] {0.68, 0.38});
  airportCoordinates.put("IND", new float[] {0.65, 0.35});
  airportCoordinates.put("STL", new float[] {0.57, 0.40});
  airportCoordinates.put("MCI", new float[] {0.48, 0.38});

  airportCoordinates.put("DFW", new float[] {0.47, 0.53});
  airportCoordinates.put("DAL", new float[] {0.46, 0.54});
  airportCoordinates.put("IAH", new float[] {0.50, 0.62});
  airportCoordinates.put("HOU", new float[] {0.51, 0.63});
  airportCoordinates.put("MSY", new float[] {0.59, 0.64});
  airportCoordinates.put("BNA", new float[] {0.65, 0.46});
  airportCoordinates.put("MEM", new float[] {0.59, 0.50});

  airportCoordinates.put("LAX", new float[] {0.13, 0.48});
  airportCoordinates.put("SFO", new float[] {0.10, 0.37});
  airportCoordinates.put("LAS", new float[] {0.18, 0.43});
  airportCoordinates.put("PHX", new float[] {0.22, 0.51});
  airportCoordinates.put("SEA", new float[] {0.15, 0.15});
  airportCoordinates.put("PDX", new float[] {0.15, 0.20});
  airportCoordinates.put("DEN", new float[] {0.35, 0.36});
  airportCoordinates.put("SLC", new float[] {0.26, 0.33});
  airportCoordinates.put("ABQ", new float[] {0.30, 0.49});
  airportCoordinates.put("SAN", new float[] {0.14, 0.52});
  airportCoordinates.put("SJC", new float[] {0.09, 0.38});
  airportCoordinates.put("SMF", new float[] {0.10, 0.34});
}

// The outline of the country, point by point
void drawUSAMap(float x, float y, float w, float h) {
  fill(#152338);
  noStroke();
  rect(x, y, w, h, 5);

  fill(#121212);
  stroke(#1a1a1a);
  strokeWeight(0.5);

  beginShape();
  vertex(x + w * 0.045, y + h * 0.210);
  vertex(x + w * 0.050, y + h * 0.180);
  vertex(x + w * 0.068, y + h * 0.165);
  vertex(x + w * 0.072, y + h * 0.175);
  vertex(x + w * 0.077, y + h * 0.190);
  vertex(x + w * 0.072, y + h * 0.235);
  vertex(x + w * 0.076, y + h * 0.260);
  vertex(x + w * 0.068, y + h * 0.280);
  vertex(x + w * 0.082, y + h * 0.305);
  vertex(x + w * 0.078, y + h * 0.335);
  vertex(x + w * 0.072, y + h * 0.365);
  vertex(x + w * 0.088, y + h * 0.390);
  vertex(x + w * 0.082, y + h * 0.425);
  vertex(x + w * 0.088, y + h * 0.460);
  vertex(x + w * 0.110, y + h * 0.485);

  vertex(x + w * 0.140, y + h * 0.510);
  vertex(x + w * 0.170, y + h * 0.530);
  vertex(x + w * 0.210, y + h * 0.570);
  vertex(x + w * 0.250, y + h * 0.600);
  vertex(x + w * 0.290, y + h * 0.620);
  vertex(x + w * 0.330, y + h * 0.640);
  vertex(x + w * 0.370, y + h * 0.655);
  vertex(x + w * 0.410, y + h * 0.665);

  vertex(x + w * 0.450, y + h * 0.675);
  vertex(x + w * 0.490, y + h * 0.685);
  vertex(x + w * 0.530, y + h * 0.690);
  vertex(x + w * 0.570, y + h * 0.690);
  vertex(x + w * 0.610, y + h * 0.685);

  vertex(x + w * 0.645, y + h * 0.690);
  vertex(x + w * 0.670, y + h * 0.710);
  vertex(x + w * 0.685, y + h * 0.750);
  vertex(x + w * 0.680, y + h * 0.780);
  vertex(x + w * 0.670, y + h * 0.765);
  vertex(x + w * 0.660, y + h * 0.730);
  vertex(x + w * 0.648, y + h * 0.700);

  vertex(x + w * 0.650, y + h * 0.670);
  vertex(x + w * 0.670, y + h * 0.630);
  vertex(x + w * 0.685, y + h * 0.590);
  vertex(x + w * 0.700, y + h * 0.550);
  vertex(x + w * 0.720, y + h * 0.510);
  vertex(x + w * 0.735, y + h * 0.470);
  vertex(x + w * 0.750, y + h * 0.430);
  vertex(x + w * 0.770, y + h * 0.390);
  vertex(x + w * 0.790, y + h * 0.350);
  vertex(x + w * 0.810, y + h * 0.320);
  vertex(x + w * 0.825, y + h * 0.290);
  vertex(x + w * 0.830, y + h * 0.265);
  vertex(x + w * 0.828, y + h * 0.240);

  vertex(x + w * 0.815, y + h * 0.220);
  vertex(x + w * 0.790, y + h * 0.205);
  vertex(x + w * 0.765, y + h * 0.190);

  vertex(x + w * 0.730, y + h * 0.195);
  vertex(x + w * 0.700, y + h * 0.185);
  vertex(x + w * 0.670, y + h * 0.205);
  vertex(x + w * 0.640, y + h * 0.185);
  vertex(x + w * 0.610, y + h * 0.205);
  vertex(x + w * 0.580, y + h * 0.175);

  vertex(x + w * 0.545, y + h * 0.160);
  vertex(x + w * 0.510, y + h * 0.150);
  vertex(x + w * 0.475, y + h * 0.145);
  vertex(x + w * 0.440, y + h * 0.155);
  vertex(x + w * 0.405, y + h * 0.140);
  vertex(x + w * 0.370, y + h * 0.145);
  vertex(x + w * 0.335, y + h * 0.140);
  vertex(x + w * 0.300, y + h * 0.150);
  vertex(x + w * 0.265, y + h * 0.155);
  vertex(x + w * 0.230, y + h * 0.145);
  vertex(x + w * 0.195, y + h * 0.155);
  vertex(x + w * 0.160, y + h * 0.150);
  vertex(x + w * 0.125, y + h * 0.160);
  vertex(x + w * 0.090, y + h * 0.165);
  vertex(x + w * 0.065, y + h * 0.175);
  vertex(x + w * 0.055, y + h * 0.190);
  vertex(x + w * 0.045, y + h * 0.210);
  endShape(CLOSE);

  fill(#152338);
  noStroke();

  beginShape();
  vertex(x + w * 0.520, y + h * 0.200);
  vertex(x + w * 0.555, y + h * 0.185);
  vertex(x + w * 0.585, y + h * 0.205);
  vertex(x + w * 0.560, y + h * 0.225);
  vertex(x + w * 0.535, y + h * 0.230);
  vertex(x + w * 0.510, y + h * 0.215);
  endShape(CLOSE);

  beginShape();
  vertex(x + w * 0.590, y + h * 0.240);
  vertex(x + w * 0.600, y + h * 0.275);
  vertex(x + w * 0.590, y + h * 0.315);
  vertex(x + w * 0.575, y + h * 0.325);
  vertex(x + w * 0.565, y + h * 0.290);
  vertex(x + w * 0.575, y + h * 0.255);
  endShape(CLOSE);

  beginShape();
  vertex(x + w * 0.610, y + h * 0.235);
  vertex(x + w * 0.630, y + h * 0.255);
  vertex(x + w * 0.620, y + h * 0.290);
  vertex(x + w * 0.600, y + h * 0.305);
  vertex(x + w * 0.595, y + h * 0.275);
  vertex(x + w * 0.605, y + h * 0.245);
  endShape(CLOSE);

  beginShape();
  vertex(x + w * 0.640, y + h * 0.295);
  vertex(x + w * 0.670, y + h * 0.290);
  vertex(x + w * 0.685, y + h * 0.305);
  vertex(x + w * 0.655, y + h * 0.320);
  vertex(x + w * 0.630, y + h * 0.310);
  endShape(CLOSE);

  beginShape();
  vertex(x + w * 0.690, y + h * 0.275);
  vertex(x + w * 0.715, y + h * 0.270);
  vertex(x + w * 0.725, y + h * 0.285);
  vertex(x + w * 0.705, y + h * 0.295);
  vertex(x + w * 0.685, y + h * 0.285);
  endShape(CLOSE);

  stroke(#303030);
  strokeWeight(0.4);

  line(x + w * 0.080, y + h * 0.200, x + w * 0.170, y + h * 0.200);
  line(x + w * 0.085, y + h * 0.310, x + w * 0.180, y + h * 0.310);

  line(x + w * 0.170, y + h * 0.170, x + w * 0.170, y + h * 0.450);
  line(x + w * 0.180, y + h * 0.310, x + w * 0.255, y + h * 0.310);
  line(x + w * 0.180, y + h * 0.170, x + w * 0.255, y + h * 0.170);
  line(x + w * 0.255, y + h * 0.170, x + w * 0.255, y + h * 0.450);
  line(x + w * 0.170, y + h * 0.450, x + w * 0.255, y + h * 0.450);
  line(x + w * 0.180, y + h * 0.310, x + w * 0.180, y + h * 0.450);

  line(x + w * 0.255, y + h * 0.170, x + w * 0.355, y + h * 0.170);
  line(x + w * 0.355, y + h * 0.170, x + w * 0.355, y + h * 0.310);
  line(x + w * 0.255, y + h * 0.310, x + w * 0.355, y + h * 0.310);
  line(x + w * 0.255, y + h * 0.450, x + w * 0.355, y + h * 0.450);
  line(x + w * 0.355, y + h * 0.310, x + w * 0.355, y + h * 0.450);

  line(x + w * 0.355, y + h * 0.170, x + w * 0.455, y + h * 0.170);
  line(x + w * 0.455, y + h * 0.170, x + w * 0.455, y + h * 0.280);
  line(x + w * 0.455, y + h * 0.170, x + w * 0.520, y + h * 0.170);

  line(x + w * 0.355, y + h * 0.310, x + w * 0.455, y + h * 0.310);
  line(x + w * 0.455, y + h * 0.310, x + w * 0.455, y + h * 0.450);
  line(x + w * 0.455, y + h * 0.280, x + w * 0.535, y + h * 0.280);

  line(x + w * 0.355, y + h * 0.450, x + w * 0.455, y + h * 0.450);
  line(x + w * 0.455, y + h * 0.450, x + w * 0.455, y + h * 0.580);

  line(x + w * 0.355, y + h * 0.450, x + w * 0.355, y + h * 0.615);
  line(x + w * 0.355, y + h * 0.580, x + w * 0.455, y + h * 0.580);

  line(x + w * 0.535, y + h * 0.280, x + w * 0.535, y + h * 0.400);
  line(x + w * 0.535, y + h * 0.400, x + w * 0.610, y + h * 0.400);
  line(x + w * 0.610, y + h * 0.280, x + w * 0.610, y + h * 0.400);

  line(x + w * 0.455, y + h * 0.580, x + w * 0.610, y + h * 0.580);
  line(x + w * 0.535, y + h * 0.400, x + w * 0.535, y + h * 0.580);

  line(x + w * 0.610, y + h * 0.400, x + w * 0.610, y + h * 0.580);
  line(x + w * 0.610, y + h * 0.580, x + w * 0.700, y + h * 0.580);

  line(x + w * 0.610, y + h * 0.280, x + w * 0.720, y + h * 0.280);
  line(x + w * 0.610, y + h * 0.340, x + w * 0.700, y + h * 0.340);
  line(x + w * 0.610, y + h * 0.280, x + w * 0.610, y + h * 0.340);
  line(x + w * 0.650, y + h * 0.340, x + w * 0.650, y + h * 0.400);
  line(x + w * 0.650, y + h * 0.400, x + w * 0.700, y + h * 0.400);
  line(x + w * 0.700, y + h * 0.400, x + w * 0.700, y + h * 0.580);

  fill(#dddddd);
  textAlign(CENTER, CENTER);
  textSize(15);
  text("UNITED STATES", x + w * 0.45, y + h * 0.38);

  if (mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h) {
    String stateUnderMouse = getStateAtPosition(mouseX, mouseY, x, y, w, h);

    if (stateUnderMouse != null) {
      fill(50, 200);
      noStroke();
      rectMode(CENTER);
      rect(mouseX, mouseY - 20, textWidth(stateUnderMouse) + 10, 25, 5);

      fill(255);
      textAlign(CENTER, CENTER);
      textSize(12);
      text(stateUnderMouse, mouseX, mouseY - 20);
      rectMode(CORNER);
    }
  }
}

String getStateAtPosition(float mx, float my, float mapX, float mapY, float mapW, float mapH) {
  float nx = (mx - mapX) / mapW;
  float ny = (my - mapY) / mapH;

  if (nx < 0.12) {
    if (ny < 0.2) return "Washington";
    if (ny < 0.31) return "Oregon";
    if (ny < 0.48) return "California";
  }

  if (nx >= 0.12 && nx < 0.18) {
    if (ny < 0.2) return "Idaho";
    if (ny < 0.45 && ny >= 0.31) return "Nevada";
  }

  if (nx >= 0.35 && nx < 0.45) {
    if (ny < 0.31) return "North/South Dakota";
    if (ny < 0.45) return "Nebraska";
    if (ny < 0.58) return "Kansas/Oklahoma";
    if (ny >= 0.58) return "Texas";
  }

  if (nx >= 0.7) {
    if (ny < 0.3) return "New England";
    if (ny < 0.4) return "New York/Pennsylvania";
    if (ny < 0.58) return "Virginia/Carolinas";
    if (ny >= 0.58) return "Florida";
  }

  return null;
}

// One line on the map
class FlightRoute {
  String originCode;
  String destCode;
  float originX, originY;
  float destX, destY;

  FlightRoute(String origin, String dest) {
    originCode = origin;
    destCode = dest;

    if (airportCoordinates.containsKey(origin)) {
      float[] coords = airportCoordinates.get(origin);
      originX = coords[0];
      originY = coords[1];
    } else {
      originX = -1;
      originY = -1;
    }

    if (airportCoordinates.containsKey(dest)) {
      float[] coords = airportCoordinates.get(dest);
      destX = coords[0];
      destY = coords[1];
    } else {
      destX = -1;
      destY = -1;
    }
  }

  boolean hasValidCoordinates() {
    return originX >= 0 && originY >= 0 && destX >= 0 && destY >= 0;
  }
}

// Picks the routes to draw: no repeats, on-screen only, at most 80
ArrayList<FlightRoute> getFilteredFlightRoutes(String filterType, String dateRange, String distanceRange, String viewType) {
  ArrayList<FlightRoute> routes = new ArrayList<FlightRoute>();

  Flight[] flights = pp.getFlights();

  HashSet<String> uniqueRoutes = new HashSet<String>();

  for (Flight flight : flights) {
    if (filterType.equals("Cancelled") && !flight.cancelled) continue;
    if (filterType.equals("Diverted") && !flight.diverted) continue;

    if (!filterType.equals("N/A") && !filterType.equals("Cancelled") && !filterType.equals("Diverted") &&
        (flight.cancelled || flight.diverted)) continue;

    if (!dateRange.equals("N/A")) {
      String flightDateStr = formatFlightDate(flight.flightDate);
      String flightRange = getDateRange(flightDateStr);
      if (!flightRange.equals(dateRange)) continue;
    }

    if (!distanceRange.equals("N/A")) {
      boolean inRange = false;
      if (distanceRange.endsWith("+")) {
        int minDist = Integer.parseInt(distanceRange.split("km")[0].trim());
        inRange = flight.distance >= minDist;
      } else {
        String[] parts = distanceRange.split(" - ");
        int minDist = Integer.parseInt(parts[0].replace("km", "").trim());
        int maxDist = Integer.parseInt(parts[1].replace("km", "").trim());
        inRange = flight.distance >= minDist && flight.distance < maxDist;
      }
      if (!inRange) continue;
    }

    if (!viewType.equals("N/A")) {
      if (viewType.equals("Arrivals") || viewType.equals("Departures")) {
      } else {
        continue;
      }
    }

    String routeKey = flight.origin + "-" + flight.dest;

    if (uniqueRoutes.contains(routeKey)) continue;
    uniqueRoutes.add(routeKey);

    FlightRoute route = new FlightRoute(flight.origin, flight.dest);

    if (!route.hasValidCoordinates()) continue;

    if (route.originY < 0.17 || route.destY < 0.17) continue;

    if (route.originY < 0.20 || route.destY < 0.20) continue;

    float midX = (route.originX + route.destX) / 2;
    float midY = (route.originY + route.destY) / 2;
    float distance = dist(route.originX, route.originY, route.destX, route.destY);
    float dx = route.destX - route.originX;
    float dy = route.destY - route.originY;

    float curveScale = min(0.2, 40.0 / distance);
    float nx = -dy / distance * distance * curveScale;
    float ny = dx / distance * distance * curveScale;

    float cpY = midY + ny;

    if (cpY < 0.20) continue;

    routes.add(route);

    if (routes.size() >= 80) break;
  }

  return routes;
}

String formatFlightDate(int flightDate) {
  String dateStr = String.valueOf(flightDate);
  if (dateStr.length() == 8) {
    String year = dateStr.substring(0, 4);
    String month = dateStr.substring(4, 6);
    String day = dateStr.substring(6, 8);
    return month + "/" + day + "/" + year;
  }
  return String.valueOf(flightDate);
}

String getDateRange(String dateStr) {
  String[] parts = dateStr.split("/");
  if (parts.length >= 3) {
    int month = Integer.parseInt(parts[0]);
    if (month >= 1 && month <= 3) return "Jan - Mar";
    if (month >= 4 && month <= 6) return "Apr - Jun";
    if (month >= 7 && month <= 9) return "Jul - Sep";
    if (month >= 10 && month <= 12) return "Oct - Dec";
  }
  return "N/A";
}

void drawMapLegend(float x, float y, float w, float h) {
  fill(20, 30, 50, 240);
  stroke(#d4af37);
  strokeWeight(2);
  rect(x, y, w, h, 5);

  fill(255);
  textSize(14);
  textAlign(LEFT, TOP);
  text("Legend", x + 10, y + 5);

  fill(#1A2942);
  stroke(#bf9b30);
  strokeWeight(2);
  ellipse(x + 20, y + 30, 10, 10);
  fill(255);
  textAlign(LEFT, CENTER);
  textSize(12);
  text("Origin Airport", x + 35, y + 30);

  fill(#d4af37);
  stroke(255);
  strokeWeight(2);
  ellipse(x + 20, y + 50, 12, 12);
  fill(255);
  textAlign(LEFT, CENTER);
  text("Destination Airport", x + 35, y + 50);
}

boolean isMouseOverRect(float x, float y, float w, float h) {
  return (mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h);
}

boolean isMouseOverCircle(float x, float y, float radius) {
  return (dist(mouseX, mouseY, x, y) <= radius);
}

// True if the mouse is within the slice's angle and close enough to the centre
boolean isMouseOverPieSlice(float cx, float cy, float radius, float startAngle, float endAngle) {
  float mouseAngle = atan2(mouseY - cy, mouseX - cx);
  if (mouseAngle < 0) mouseAngle += TWO_PI;

  startAngle = startAngle % TWO_PI;
  if (startAngle < 0) startAngle += TWO_PI;

  endAngle = endAngle % TWO_PI;
  if (endAngle < 0) endAngle += TWO_PI;

  boolean angleInRange;
  if (startAngle > endAngle) {
    angleInRange = (mouseAngle >= startAngle || mouseAngle <= endAngle);
  } else {
    angleInRange = (mouseAngle >= startAngle && mouseAngle <= endAngle);
  }

  float distToCenter = dist(mouseX, mouseY, cx, cy);
  return angleInRange && distToCenter <= radius*2;
}

boolean isPointWithinMap(float px, float py, float mapX, float mapY, float mapW, float mapH) {
  float marginLeft = 0.05;
  float marginRight = 0.05;
  float marginTop = 0.02;
  float marginBottom = 0.05;

  return px >= mapX - marginLeft * mapW &&
         px <= mapX + mapW + marginRight * mapW &&
         py >= mapY + marginTop * mapH &&
         py <= mapY + mapH + marginBottom * mapH;
}

// The box of statistics shown when a route is clicked
void displayRoutePopup(FlightRoute route, float centerX, float centerY) {
  float popupWidth = 400;
  float popupHeight = 350;
  float popupX = centerX - popupWidth / 2;
  float popupY = centerY - popupHeight / 2;

  fill(0, 100);
  noStroke();
  rect(popupX + 8, popupY + 8, popupWidth, popupHeight, 10);

  fill(#1A2942);
  stroke(#d4af37);
  strokeWeight(2);
  rect(popupX, popupY, popupWidth, popupHeight, 10);

  fill(#d4af37);
  noStroke();
  float closeX = popupX + popupWidth - 30;
  float closeY = popupY + 25;
  ellipse(closeX, closeY, 24, 24);

  fill(#1A2942);
  textSize(14);
  textAlign(CENTER, CENTER);
  text("X", closeX, closeY);

  if (mousePressed && mouseButton == LEFT &&
      dist(mouseX, mouseY, closeX, closeY) < 12) {
    showRoutePopup = false;
    clickedRoute = null;
  }

  fill(#d4af37);
  textSize(20);
  textAlign(CENTER, TOP);
  text("Flight Route Details", popupX + popupWidth/2, popupY + 20);

  textSize(18);
  fill(255);
  text(route.originCode + " → " + route.destCode, popupX + popupWidth/2, popupY + 50);

  textAlign(LEFT, TOP);

  ArrayList<RouteData> routeData = getRouteData(route);

  if (routeData.size() > 0) {
    float textY = popupY + 90;
    float colWidth = popupWidth - 60;

    fill(#d4af37);
    textSize(16);
    text("Route Statistics:", popupX + 30, textY);
    textY += 30;

    float avgDelay = 0;
    float avgDistance = 0;
    int totalFlights = 0;
    int cancelledFlights = 0;
    int divertedFlights = 0;
    String mostCommonAirline = "N/A";

    HashMap<String, Integer> airlineCounts = new HashMap<String, Integer>();

    for (RouteData data : routeData) {
      avgDelay += data.arrLate > 0 ? data.arrLate : 0;
      avgDistance += data.distance;
      totalFlights++;

      if (data.cancelled) cancelledFlights++;
      if (data.diverted) divertedFlights++;

      if (airlineCounts.containsKey(data.airlineCode)) {
        airlineCounts.put(data.airlineCode, airlineCounts.get(data.airlineCode) + 1);
      } else {
        airlineCounts.put(data.airlineCode, 1);
      }
    }

    if (totalFlights > 0) {
      avgDelay /= totalFlights;
      avgDistance /= totalFlights;
    }

    int maxCount = 0;
    for (String airline : airlineCounts.keySet()) {
      if (airlineCounts.get(airline) > maxCount) {
        maxCount = airlineCounts.get(airline);
        mostCommonAirline = airline;
      }
    }

    fill(255);
    textSize(14);

    text("Total Flights: " + totalFlights, popupX + 30, textY);
    textY += 25;

    text("Average Distance: " + nf(avgDistance, 0, 1) + " km", popupX + 30, textY);
    textY += 25;

    text("Average Delay: " + nf(avgDelay, 0, 1) + " minutes", popupX + 30, textY);
    textY += 25;

    text("Cancelled Flights: " + cancelledFlights + " (" +
         nf(100 * float(cancelledFlights) / totalFlights, 0, 1) + "%)", popupX + 30, textY);
    textY += 25;

    text("Diverted Flights: " + divertedFlights + " (" +
         nf(100 * float(divertedFlights) / totalFlights, 0, 1) + "%)", popupX + 30, textY);
    textY += 25;

    text("Most Common Airline: " + mostCommonAirline, popupX + 30, textY);

  } else {
    fill(255);
    textSize(16);
    textAlign(CENTER, CENTER);
    text("No detailed flight data available for this route.",
         popupX + popupWidth/2, popupY + popupHeight/2);
  }
}

class RouteData {
  String airlineCode;
  int arrLate;
  int distance;
  boolean cancelled;
  boolean diverted;

  RouteData(String airlineCode, int arrLate, int distance, boolean cancelled, boolean diverted) {
    this.airlineCode = airlineCode;
    this.arrLate = arrLate;
    this.distance = distance;
    this.cancelled = cancelled;
    this.diverted = diverted;
  }
}

// A cache: each route is searched for once, then remembered
HashMap<String, ArrayList<RouteData>> routeDataCache = new HashMap<String, ArrayList<RouteData>>();

void queryRouteData(FlightRoute route) {
  String routeKey = route.originCode + "-" + route.destCode;
  if (routeDataCache.containsKey(routeKey)) {
    return;
  }

  ArrayList<RouteData> routeData = new ArrayList<RouteData>();

  Flight[] flights = pp.getFlights();

  int count = 0;

  for (Flight flight : flights) {
    if (flight.origin.equals(route.originCode) && flight.dest.equals(route.destCode)) {
      RouteData data = new RouteData(
        flight.iataCodeMarketingAirline,
        flight.arrLate,
        flight.distance,
        flight.cancelled,
        flight.diverted
      );
      routeData.add(data);
      count++;

      if (count >= 100) break;
    }
  }

  routeDataCache.put(routeKey, routeData);
}

ArrayList<RouteData> getRouteData(FlightRoute route) {
  String routeKey = route.originCode + "-" + route.destCode;
  if (routeDataCache.containsKey(routeKey)) {
    return routeDataCache.get(routeKey);
  }
  return new ArrayList<RouteData>();
}
