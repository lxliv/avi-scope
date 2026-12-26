// Global variable for animation timing
float flightAnimationTime = 0;
float lastUpdateTime = 0;
// Add a map to store consistent animation offsets per route
HashMap<String, Float> routeAnimationOffsets = new HashMap<String, Float>();
// Variables to track the clicked route for popup display
FlightRoute clickedRoute = null;
boolean showRoutePopup = false;
int popupCloseTime = 0; // Time when popup should auto-close

void createDropdowns() {
  // Initialize dropdown options with default values
  // This is now handled directly in setup()
}

void displayPanelWithMessage(String message, float yPosition) {
  // Draw a panel in the center of the screen
  float panelWidth = SCREENX - 200;
  float panelHeight = 200;
  float panelX = (SCREENX - panelWidth) / 2;
  float panelY = yPosition - panelHeight / 2;
  
  // Draw panel with shadow
  drawPanelWithShadow(panelX, panelY, panelWidth, panelHeight);
  
  // Draw message
  fill(textColor);
  textSize(18);
  textAlign(CENTER, CENTER);
  text(message, SCREENX / 2, yPosition);
}

// Helper method to draw a map with flight routes
void drawFlightMap(float x, float y, float w, float h, String filterType, String dateRange, String distanceRange, String viewType) {
  // Update animation time
  float currentTime = millis() / 1000.0; // Convert to seconds
  float deltaTime = currentTime - lastUpdateTime;
  lastUpdateTime = currentTime;
  
  // Update flight animation time (looping between 0 and 1)
  // Reduce animation speed for smoother movement
  flightAnimationTime = (flightAnimationTime + deltaTime * 0.03) % 1.0; // Reduced from 0.05 to 0.03
  
  // Draw map background
  fill(#152338); // Dark blue background for map
  noStroke();
  rect(x, y, w, h, 5);
  
  // Draw US map with states
  drawUSAMap(x, y, w, h);
  
  // Get flight routes without filtering
  ArrayList<FlightRoute> routes = getFilteredFlightRoutes("N/A", "N/A", "N/A", "N/A");
  
  // If no routes found, show a message
  if (routes.size() == 0) {
    fill(textColor);
    textAlign(CENTER, CENTER);
    textSize(16);
    text("No flight routes available in the dataset", x + w/2, y + h/2);
    return;
  }
  
  // Track if mouse is over any route for interactivity
  boolean mouseOverAnyRoute = false;
  FlightRoute highlightedRoute = null;
  
  // Draw flight routes
  for (FlightRoute route : routes) {
    if (route.hasValidCoordinates()) {
      // Calculate screen coordinates
      float originX = x + route.originX * w;
      float originY = y + route.originY * h;
      float destX = x + route.destX * w;
      float destY = y + route.destY * h;
      
      // Check if both endpoints are within the map boundaries (with some margin)
      boolean isWithinBounds = isPointWithinMap(originX, originY, x, y, w, h) && 
                               isPointWithinMap(destX, destY, x, y, w, h);
      
      // Only process if both airports are within the map boundaries
      if (!isWithinBounds) continue;
      
      // Get or create a consistent animation offset for this route
      String routeKey = route.originCode + "-" + route.destCode;
      if (!routeAnimationOffsets.containsKey(routeKey)) {
        // Initialize with a value between 0 and 1 based on a more consistent hash
        routeAnimationOffsets.put(routeKey, (route.originCode.hashCode() % 100) / 100.0f);
      }
      float routeOffset = routeAnimationOffsets.get(routeKey);
      
      // Check if mouse is near this route's path for interactivity
      boolean isMouseOver = isMouseNearPath(mouseX, mouseY, originX, originY, destX, destY, 10);
      
      if (isMouseOver) {
        mouseOverAnyRoute = true;
        highlightedRoute = route;
        // Don't draw the route here, we'll draw it later with highlight
        
        // Handle click on route
        if (mousePressed && mouseButton == LEFT && !showRoutePopup) {
          clickedRoute = route;
          showRoutePopup = true;
          popupCloseTime = millis() + 10000; // Auto-close after 10 seconds
          // Query flight data for this route
          queryRouteData(route);
        }
      } else {
        // Draw the normal route with animated arrow using the consistent offset
        drawFlightPath(originX, originY, destX, destY, false, flightAnimationTime + routeOffset);
        
        // Draw origin marker - deep blue with gold outline
        fill(#1A2942); // Deep blue for origin airports
        stroke(#bf9b30); // Gold outline
        strokeWeight(1.5);
        ellipse(originX, originY, 8, 8);
        
        // Draw destination marker - gold with white outline
        fill(#d4af37); // Gold for destination
        stroke(255); // White outline
        strokeWeight(1);
        ellipse(destX, destY, 10, 10);
        
        // Draw airport codes
        fill(textColor);
        textSize(11);
        textAlign(CENTER, BOTTOM);
        text(route.originCode, originX, originY - 5);
        textAlign(CENTER, TOP);
        text(route.destCode, destX, destY + 5);
      }
    }
  }
  
  // Draw the highlighted route on top if mouse is over any route
  if (mouseOverAnyRoute && highlightedRoute != null) {
    float originX = x + highlightedRoute.originX * w;
    float originY = y + highlightedRoute.originY * h;
    float destX = x + highlightedRoute.destX * w;
    float destY = y + highlightedRoute.destY * h;
    
    // Get the consistent animation offset for this route
    String routeKey = highlightedRoute.originCode + "-" + highlightedRoute.destCode;
    float routeOffset = routeAnimationOffsets.containsKey(routeKey) ? 
                        routeAnimationOffsets.get(routeKey) : 0.0;
    
    // Draw the highlighted path with animated arrow at current time
    drawFlightPath(originX, originY, destX, destY, true, flightAnimationTime + routeOffset);
    
    // Draw origin marker (larger) - deep blue with gold outline
    fill(#1A2942); // Deep blue for origin
    stroke(#bf9b30); // Gold outline
    strokeWeight(2.5);
    ellipse(originX, originY, 12, 12);
    
    // Draw destination marker (larger) - gold with white outline
    fill(#d4af37); // Gold for destination
    stroke(255); // White outline
    strokeWeight(2);
    ellipse(destX, destY, 14, 14);
    
    // Draw airport codes (larger)
    fill(textColor);
    textSize(13);
    textAlign(CENTER, BOTTOM);
    text(highlightedRoute.originCode, originX, originY - 7);
    textAlign(CENTER, TOP);
    text(highlightedRoute.destCode, destX, destY + 7);
    
    // Show route information tooltip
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
  
  // Draw legend
  drawMapLegend(x + 20, y + h - 80, 150, 60);
  
  // Handle popup auto-close
  if (showRoutePopup && millis() > popupCloseTime) {
    showRoutePopup = false;
    clickedRoute = null;
  }
  
  // Display the route details popup if active
  if (showRoutePopup && clickedRoute != null) {
    displayRoutePopup(clickedRoute, x + w/2, y + h/2);
  }
}

// Draw a curved flight path with direction arrow
void drawFlightPath(float x1, float y1, float x2, float y2, boolean highlighted, float animationOffset) {
  // Calculate control point for bezier curve (above the straight line)
  float midX = (x1 + x2) / 2;
  float midY = (y1 + y2) / 2;
  float distance = dist(x1, y1, x2, y2);
  
  // Calculate normal vector to the line
  float dx = x2 - x1;
  float dy = y2 - y1;
  
  // Limit curve height for very long distances to prevent extreme curves
  float curveScale = min(0.2, 40.0 / distance);
  float nx = -dy / distance * distance * curveScale;
  float ny = dx / distance * distance * curveScale;
  
  // Control point
  float cpX = midX + nx;
  float cpY = midY + ny;
  
  // Draw curved path with improved visibility
  if (highlighted) {
    // Highlighted path is more vibrant and thicker
    stroke(#bf9b30, 250); // Increased opacity for vibrant gold
    strokeWeight(3);
  } else {
    // Normal path with increased opacity and thickness for better visibility
    stroke(#bf9b30, 200); // Increased opacity from 150 to 200
    strokeWeight(2.5); // Slightly thicker
  }
  
  // Draw the path with more detail for better visibility
  noFill();
  int segments = 30; // More segments for smoother curves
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
  
  // Animate arrow position along the curve based on animation time
  // Use a smoother animation cycle
  float t = (animationOffset) % 1.0; // Position along the curve (0 to 1)
  
  // Calculate point along the curve
  float arrowX = bezierPoint(x1, cpX, cpX, x2, t);
  float arrowY = bezierPoint(y1, cpY, cpY, y2, t);
  
  // Calculate direction vector at point t - use a smaller increment for smoother direction
  float tDirection = min(t + 0.02, 0.99); // Reduced from 0.05 to 0.02
  float arrowX2 = bezierPoint(x1, cpX, cpX, x2, tDirection);
  float arrowY2 = bezierPoint(y1, cpY, cpY, y2, tDirection);
  
  // Only draw the arrow if it's within the path
  float distToStart = dist(arrowX, arrowY, x1, y1);
  float distToEnd = dist(arrowX, arrowY, x2, y2);
  if (distToStart > 10 && distToEnd > 10 && distToStart + distToEnd < distance * 1.5) {
    // Normalize direction vector
    float adx = arrowX2 - arrowX;
    float ady = arrowY2 - arrowY;
    float arrowLength = dist(arrowX, arrowY, arrowX2, arrowY2);
    
    if (arrowLength > 0) { // Prevent division by zero
      adx = adx / arrowLength * 10; // Arrow length
      ady = ady / arrowLength * 10;
      
      // Draw arrow head with improved visibility
      if (highlighted) {
        fill(#d4af37, 250); // Increased opacity
        stroke(#d4af37, 250);
        strokeWeight(2.5);
      } else {
        fill(#d4af37, 230); // Increased opacity from default
        stroke(#d4af37, 230);
        strokeWeight(1.5); // Slightly thicker
      }
      
      pushMatrix();
      translate(arrowX, arrowY);
      rotate(atan2(ady, adx));
      triangle(0, 0, -10, -4, -10, 4);
      popMatrix();
    }
  }
}

// Draw a curved flight path with direction arrow (original version without animation for compatibility)
void drawFlightPath(float x1, float y1, float x2, float y2, boolean highlighted) {
  // Call the new animated version with a default animation offset
  drawFlightPath(x1, y1, x2, y2, highlighted, flightAnimationTime);
}

// Check if mouse is near a curved flight path
boolean isMouseNearPath(float mx, float my, float x1, float y1, float x2, float y2, float threshold) {
  // Calculate control point for the curve (same as in drawFlightPath)
  float midX = (x1 + x2) / 2;
  float midY = (y1 + y2) / 2;
  float distance = dist(x1, y1, x2, y2);
  
  float dx = x2 - x1;
  float dy = y2 - y1;
  float nx = -dy / distance * distance * 0.2;
  float ny = dx / distance * distance * 0.2;
  
  float cpX = midX + nx;
  float cpY = midY + ny;
  
  // Check distance at multiple points along the curve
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

// Initialize airport coordinates for major US airports
void initializeAirportCoordinates() {
  airportCoordinates = new HashMap<String, float[]>();
  
  // Map coordinates are normalized from 0 to 1 (relative to the map size)
  // Format: airportCode -> [x, y]
  
  // Northeast
  airportCoordinates.put("JFK", new float[] {0.85, 0.31}); // New York
  airportCoordinates.put("LGA", new float[] {0.84, 0.30}); // New York
  airportCoordinates.put("EWR", new float[] {0.83, 0.32}); // Newark
  airportCoordinates.put("BOS", new float[] {0.89, 0.25}); // Boston
  airportCoordinates.put("PHL", new float[] {0.82, 0.34}); // Philadelphia
  airportCoordinates.put("DCA", new float[] {0.80, 0.38}); // Washington DC
  airportCoordinates.put("IAD", new float[] {0.79, 0.37}); // Washington Dulles
  airportCoordinates.put("BWI", new float[] {0.80, 0.36}); // Baltimore
  
  // Southeast
  airportCoordinates.put("ATL", new float[] {0.69, 0.52}); // Atlanta
  airportCoordinates.put("MIA", new float[] {0.78, 0.78}); // Miami
  airportCoordinates.put("MCO", new float[] {0.78, 0.70}); // Orlando
  airportCoordinates.put("TPA", new float[] {0.73, 0.70}); // Tampa
  airportCoordinates.put("CLT", new float[] {0.75, 0.46}); // Charlotte
  airportCoordinates.put("RDU", new float[] {0.78, 0.43}); // Raleigh
  
  // Midwest
  airportCoordinates.put("ORD", new float[] {0.60, 0.30}); // Chicago
  airportCoordinates.put("MDW", new float[] {0.61, 0.31}); // Chicago Midway
  airportCoordinates.put("DTW", new float[] {0.69, 0.30}); // Detroit
  airportCoordinates.put("MSP", new float[] {0.49, 0.20}); // Minneapolis
  airportCoordinates.put("CLE", new float[] {0.71, 0.32}); // Cleveland
  airportCoordinates.put("CVG", new float[] {0.68, 0.38}); // Cincinnati
  airportCoordinates.put("IND", new float[] {0.65, 0.35}); // Indianapolis
  airportCoordinates.put("STL", new float[] {0.57, 0.40}); // St. Louis
  airportCoordinates.put("MCI", new float[] {0.48, 0.38}); // Kansas City
  
  // South
  airportCoordinates.put("DFW", new float[] {0.47, 0.53}); // Dallas/Fort Worth
  airportCoordinates.put("DAL", new float[] {0.46, 0.54}); // Dallas
  airportCoordinates.put("IAH", new float[] {0.50, 0.62}); // Houston
  airportCoordinates.put("HOU", new float[] {0.51, 0.63}); // Houston Hobby
  airportCoordinates.put("MSY", new float[] {0.59, 0.64}); // New Orleans
  airportCoordinates.put("BNA", new float[] {0.65, 0.46}); // Nashville
  airportCoordinates.put("MEM", new float[] {0.59, 0.50}); // Memphis
  
  // West
  airportCoordinates.put("LAX", new float[] {0.13, 0.48}); // Los Angeles
  airportCoordinates.put("SFO", new float[] {0.10, 0.37}); // San Francisco
  airportCoordinates.put("LAS", new float[] {0.18, 0.43}); // Las Vegas
  airportCoordinates.put("PHX", new float[] {0.22, 0.51}); // Phoenix
  airportCoordinates.put("SEA", new float[] {0.15, 0.15}); // Seattle
  airportCoordinates.put("PDX", new float[] {0.15, 0.20}); // Portland
  airportCoordinates.put("DEN", new float[] {0.35, 0.36}); // Denver
  airportCoordinates.put("SLC", new float[] {0.26, 0.33}); // Salt Lake City
  airportCoordinates.put("ABQ", new float[] {0.30, 0.49}); // Albuquerque
  airportCoordinates.put("SAN", new float[] {0.14, 0.52}); // San Diego
  airportCoordinates.put("SJC", new float[] {0.09, 0.38}); // San Jose
  airportCoordinates.put("SMF", new float[] {0.10, 0.34}); // Sacramento
}

// Draw a precise replica of the USA map from the reference image with interaction
void drawUSAMap(float x, float y, float w, float h) {
  // Set the background to a lighter shade of blue-gray for the sea
  fill(#152338);  // Lightened from #0F1A2A to #152338
  noStroke();
  rect(x, y, w, h, 5);
  
  // Draw the US landmass with a lighter color than pure black
  fill(#121212);  // Dark gray instead of pure black (#000000)
  stroke(#1a1a1a); // Slightly lighter border
  strokeWeight(0.5);
  
  // Draw continental US with more precise outline
  beginShape();
  // West coast (refined to match reference)
  vertex(x + w * 0.045, y + h * 0.210); // Washington start
  vertex(x + w * 0.050, y + h * 0.180);
  vertex(x + w * 0.068, y + h * 0.165);
  vertex(x + w * 0.072, y + h * 0.175);
  vertex(x + w * 0.077, y + h * 0.190);
  vertex(x + w * 0.072, y + h * 0.235);
  vertex(x + w * 0.076, y + h * 0.260);
  vertex(x + w * 0.068, y + h * 0.280);
  vertex(x + w * 0.082, y + h * 0.305); // Oregon/California
  vertex(x + w * 0.078, y + h * 0.335);
  vertex(x + w * 0.072, y + h * 0.365);
  vertex(x + w * 0.088, y + h * 0.390);
  vertex(x + w * 0.082, y + h * 0.425);
  vertex(x + w * 0.088, y + h * 0.460);
  vertex(x + w * 0.110, y + h * 0.485); // Southern California
  
  // Southern border (refined)
  vertex(x + w * 0.140, y + h * 0.510);
  vertex(x + w * 0.170, y + h * 0.530);
  vertex(x + w * 0.210, y + h * 0.570);
  vertex(x + w * 0.250, y + h * 0.600);
  vertex(x + w * 0.290, y + h * 0.620);
  vertex(x + w * 0.330, y + h * 0.640);
  vertex(x + w * 0.370, y + h * 0.655);
  vertex(x + w * 0.410, y + h * 0.665); // Texas tip
  
  // Gulf coast (refined)
  vertex(x + w * 0.450, y + h * 0.675);
  vertex(x + w * 0.490, y + h * 0.685);
  vertex(x + w * 0.530, y + h * 0.690);
  vertex(x + w * 0.570, y + h * 0.690);
  vertex(x + w * 0.610, y + h * 0.685); // Florida panhandle
  
  // Florida (refined)
  vertex(x + w * 0.645, y + h * 0.690);
  vertex(x + w * 0.670, y + h * 0.710);
  vertex(x + w * 0.685, y + h * 0.750);
  vertex(x + w * 0.680, y + h * 0.780);
  vertex(x + w * 0.670, y + h * 0.765);
  vertex(x + w * 0.660, y + h * 0.730);
  vertex(x + w * 0.648, y + h * 0.700);
  
  // East coast (refined)
  vertex(x + w * 0.650, y + h * 0.670);
  vertex(x + w * 0.670, y + h * 0.630);
  vertex(x + w * 0.685, y + h * 0.590);
  vertex(x + w * 0.700, y + h * 0.550);
  vertex(x + w * 0.720, y + h * 0.510);
  vertex(x + w * 0.735, y + h * 0.470);
  vertex(x + w * 0.750, y + h * 0.430);
  vertex(x + w * 0.770, y + h * 0.390);
  vertex(x + w * 0.790, y + h * 0.350);
  vertex(x + w * 0.810, y + h * 0.320); // New England
  vertex(x + w * 0.825, y + h * 0.290);
  vertex(x + w * 0.830, y + h * 0.265);
  vertex(x + w * 0.828, y + h * 0.240); // Maine tip
  
  // Northern border (refined)
  vertex(x + w * 0.815, y + h * 0.220);
  vertex(x + w * 0.790, y + h * 0.205);
  vertex(x + w * 0.765, y + h * 0.190);
  
  // Great Lakes region (more accurate)
  vertex(x + w * 0.730, y + h * 0.195);
  vertex(x + w * 0.700, y + h * 0.185);
  vertex(x + w * 0.670, y + h * 0.205);
  vertex(x + w * 0.640, y + h * 0.185);
  vertex(x + w * 0.610, y + h * 0.205);
  vertex(x + w * 0.580, y + h * 0.175);
  
  // Northern border continued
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
  vertex(x + w * 0.045, y + h * 0.210); // Back to start
  endShape(CLOSE);
  
  // Great Lakes with precise shapes - also lighten these to match the sea color
  fill(#152338); // Same lighter blue as background
  noStroke();
  
  // Lake Superior (more accurate)
  beginShape();
  vertex(x + w * 0.520, y + h * 0.200);
  vertex(x + w * 0.555, y + h * 0.185);
  vertex(x + w * 0.585, y + h * 0.205);
  vertex(x + w * 0.560, y + h * 0.225);
  vertex(x + w * 0.535, y + h * 0.230);
  vertex(x + w * 0.510, y + h * 0.215);
  endShape(CLOSE);
  
  // Lake Michigan (more accurate)
  beginShape();
  vertex(x + w * 0.590, y + h * 0.240);
  vertex(x + w * 0.600, y + h * 0.275);
  vertex(x + w * 0.590, y + h * 0.315);
  vertex(x + w * 0.575, y + h * 0.325);
  vertex(x + w * 0.565, y + h * 0.290);
  vertex(x + w * 0.575, y + h * 0.255);
  endShape(CLOSE);
  
  // Lake Huron (more accurate)
  beginShape();
  vertex(x + w * 0.610, y + h * 0.235);
  vertex(x + w * 0.630, y + h * 0.255);
  vertex(x + w * 0.620, y + h * 0.290);
  vertex(x + w * 0.600, y + h * 0.305);
  vertex(x + w * 0.595, y + h * 0.275);
  vertex(x + w * 0.605, y + h * 0.245);
  endShape(CLOSE);
  
  // Lake Erie (more accurate)
  beginShape();
  vertex(x + w * 0.640, y + h * 0.295);
  vertex(x + w * 0.670, y + h * 0.290);
  vertex(x + w * 0.685, y + h * 0.305);
  vertex(x + w * 0.655, y + h * 0.320);
  vertex(x + w * 0.630, y + h * 0.310);
  endShape(CLOSE);
  
  // Lake Ontario (more accurate)
  beginShape();
  vertex(x + w * 0.690, y + h * 0.275);
  vertex(x + w * 0.715, y + h * 0.270);
  vertex(x + w * 0.725, y + h * 0.285);
  vertex(x + w * 0.705, y + h * 0.295);
  vertex(x + w * 0.685, y + h * 0.285);
  endShape(CLOSE);
  
  // Draw state borders with slightly lighter gray lines
  stroke(#303030); // Lighter gray for state borders
  strokeWeight(0.4);
  
  // Draw all state borders precisely (copied from previous version but with lighter color)
  // West Coast state borders
  line(x + w * 0.080, y + h * 0.200, x + w * 0.170, y + h * 0.200); // Washington/Oregon
  line(x + w * 0.085, y + h * 0.310, x + w * 0.180, y + h * 0.310); // Oregon/California
  
  // Western states
  line(x + w * 0.170, y + h * 0.170, x + w * 0.170, y + h * 0.450); // Idaho/Washington/Oregon
  line(x + w * 0.180, y + h * 0.310, x + w * 0.255, y + h * 0.310); // Nevada northern border
  line(x + w * 0.180, y + h * 0.170, x + w * 0.255, y + h * 0.170); // Idaho/Montana
  line(x + w * 0.255, y + h * 0.170, x + w * 0.255, y + h * 0.450); // Utah/Nevada and Wyoming/Colorado
  line(x + w * 0.170, y + h * 0.450, x + w * 0.255, y + h * 0.450); // Nevada/Utah southern borders
  line(x + w * 0.180, y + h * 0.310, x + w * 0.180, y + h * 0.450); // Nevada/California
  
  // Mountain states
  line(x + w * 0.255, y + h * 0.170, x + w * 0.355, y + h * 0.170); // Wyoming northern border
  line(x + w * 0.355, y + h * 0.170, x + w * 0.355, y + h * 0.310); // Wyoming/Colorado eastern border
  line(x + w * 0.255, y + h * 0.310, x + w * 0.355, y + h * 0.310); // Colorado northern border
  line(x + w * 0.255, y + h * 0.450, x + w * 0.355, y + h * 0.450); // Colorado/Arizona/New Mexico
  line(x + w * 0.355, y + h * 0.310, x + w * 0.355, y + h * 0.450); // Colorado eastern border
  
  // Central states - northern tier
  line(x + w * 0.355, y + h * 0.170, x + w * 0.455, y + h * 0.170); // North Dakota
  line(x + w * 0.455, y + h * 0.170, x + w * 0.455, y + h * 0.280); // Minnesota/Wisconsin
  line(x + w * 0.455, y + h * 0.170, x + w * 0.520, y + h * 0.170); // Minnesota northern border
  
  // Central states - middle tier
  line(x + w * 0.355, y + h * 0.310, x + w * 0.455, y + h * 0.310); // South Dakota/Nebraska
  line(x + w * 0.455, y + h * 0.310, x + w * 0.455, y + h * 0.450); // Iowa/Missouri
  line(x + w * 0.455, y + h * 0.280, x + w * 0.535, y + h * 0.280); // Wisconsin/Illinois
  
  // Central states - southern tier
  line(x + w * 0.355, y + h * 0.450, x + w * 0.455, y + h * 0.450); // Kansas/Oklahoma
  line(x + w * 0.455, y + h * 0.450, x + w * 0.455, y + h * 0.580); // Missouri/Arkansas
  
  // Texas
  line(x + w * 0.355, y + h * 0.450, x + w * 0.355, y + h * 0.615); // New Mexico/Texas
  line(x + w * 0.355, y + h * 0.580, x + w * 0.455, y + h * 0.580); // Oklahoma/Texas
  
  // Eastern states - northern
  line(x + w * 0.535, y + h * 0.280, x + w * 0.535, y + h * 0.400); // Illinois/Indiana
  line(x + w * 0.535, y + h * 0.400, x + w * 0.610, y + h * 0.400); // Kentucky/Tennessee
  line(x + w * 0.610, y + h * 0.280, x + w * 0.610, y + h * 0.400); // Ohio/Kentucky
  
  // Eastern states - southern
  line(x + w * 0.455, y + h * 0.580, x + w * 0.610, y + h * 0.580); // Arkansas/Louisiana/Mississippi/Alabama
  line(x + w * 0.535, y + h * 0.400, x + w * 0.535, y + h * 0.580); // Tennessee
  
  // Southeast
  line(x + w * 0.610, y + h * 0.400, x + w * 0.610, y + h * 0.580); // Alabama/Georgia
  line(x + w * 0.610, y + h * 0.580, x + w * 0.700, y + h * 0.580); // Alabama/Georgia/Florida
  
  // Northeast
  line(x + w * 0.610, y + h * 0.280, x + w * 0.720, y + h * 0.280); // Pennsylvania/New York
  line(x + w * 0.610, y + h * 0.340, x + w * 0.700, y + h * 0.340); // West Virginia/Virginia
  line(x + w * 0.610, y + h * 0.280, x + w * 0.610, y + h * 0.340); // West Virginia
  line(x + w * 0.650, y + h * 0.340, x + w * 0.650, y + h * 0.400); // Virginia/North Carolina
  line(x + w * 0.650, y + h * 0.400, x + w * 0.700, y + h * 0.400); // North Carolina/South Carolina
  line(x + w * 0.700, y + h * 0.400, x + w * 0.700, y + h * 0.580); // South Carolina/Georgia
  
  // "UNITED STATES" text - make slightly brighter for better contrast
  fill(#dddddd); // Lighter gray for text
  textAlign(CENTER, CENTER);
  textSize(15);
  text("UNITED STATES", x + w * 0.45, y + h * 0.38);
  
  // Hover detection for interactive feedback
  if (mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h) {
    // Find which state the mouse is over (simplified for demo)
    // This would need actual hitboxes for each state in a real implementation
    String stateUnderMouse = getStateAtPosition(mouseX, mouseY, x, y, w, h);
    
    if (stateUnderMouse != null) {
      // Show tooltip with state name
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

// Helper function to determine which state is at a given position
// This is a simplified placeholder - a real implementation would need actual state boundary data
String getStateAtPosition(float mx, float my, float mapX, float mapY, float mapW, float mapH) {
  // Normalize mouse coordinates to 0-1 range relative to map
  float nx = (mx - mapX) / mapW;
  float ny = (my - mapY) / mapH;
  
  // This is a very simplified example with just a few states
  // In a real implementation, you would need precise boundary data for each state
  
  // West Coast
  if (nx < 0.12) {
    if (ny < 0.2) return "Washington";
    if (ny < 0.31) return "Oregon";
    if (ny < 0.48) return "California";
  }
  
  // Mountain West
  if (nx >= 0.12 && nx < 0.18) {
    if (ny < 0.2) return "Idaho";
    if (ny < 0.45 && ny >= 0.31) return "Nevada";
  }
  
  // Central
  if (nx >= 0.35 && nx < 0.45) {
    if (ny < 0.31) return "North/South Dakota";
    if (ny < 0.45) return "Nebraska";
    if (ny < 0.58) return "Kansas/Oklahoma";
    if (ny >= 0.58) return "Texas";
  }
  
  // East Coast
  if (nx >= 0.7) {
    if (ny < 0.3) return "New England";
    if (ny < 0.4) return "New York/Pennsylvania";
    if (ny < 0.58) return "Virginia/Carolinas";
    if (ny >= 0.58) return "Florida";
  }
  
  // Fallback
  return null;
}

// Class to store flight route information
class FlightRoute {
  String originCode;
  String destCode;
  float originX, originY; // Normalized coordinates (0-1)
  float destX, destY;     // Normalized coordinates (0-1)
  
  FlightRoute(String origin, String dest) {
    originCode = origin;
    destCode = dest;
    
    // Set coordinates if we have them
    if (airportCoordinates.containsKey(origin)) {
      float[] coords = airportCoordinates.get(origin);
      originX = coords[0];
      originY = coords[1];
    } else {
      // Default coordinates for unknown airports
      originX = -1;
      originY = -1;
    }
    
    if (airportCoordinates.containsKey(dest)) {
      float[] coords = airportCoordinates.get(dest);
      destX = coords[0];
      destY = coords[1];
    } else {
      // Default coordinates for unknown airports
      destX = -1;
      destY = -1;
    }
  }
  
  boolean hasValidCoordinates() {
    return originX >= 0 && originY >= 0 && destX >= 0 && destY >= 0;
  }
}

// Get flight routes based on selected filters
ArrayList<FlightRoute> getFilteredFlightRoutes(String filterType, String dateRange, String distanceRange, String viewType) {
  ArrayList<FlightRoute> routes = new ArrayList<FlightRoute>();
  
  // Get all flights from PP2025
  Flight[] flights = pp.getFlights();
  
  // Set to track unique routes to avoid duplicates
  HashSet<String> uniqueRoutes = new HashSet<String>();
  
  // Process each flight and apply filters
  for (Flight flight : flights) {
    // Check if cancelled/diverted based on filter
    if (filterType.equals("Cancelled") && !flight.cancelled) continue;
    if (filterType.equals("Diverted") && !flight.diverted) continue;
    
    // Skip if filtered by diverted/cancelled but neither apply
    if (!filterType.equals("N/A") && !filterType.equals("Cancelled") && !filterType.equals("Diverted") && 
        (flight.cancelled || flight.diverted)) continue;
    
    // Check date range
    if (!dateRange.equals("N/A")) {
      String flightDateStr = formatFlightDate(flight.flightDate);
      String flightRange = getDateRange(flightDateStr);
      if (!flightRange.equals(dateRange)) continue;
    }
    
    // Check distance range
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
    
    // Apply view type filter
    if (!viewType.equals("N/A")) {
      if (viewType.equals("Arrivals") || viewType.equals("Departures")) {
        // Already handled by the loop below
      } else {
        continue; // Skip if view type doesn't match
      }
    }
    
    // Create a route key to avoid duplicates
    String routeKey = flight.origin + "-" + flight.dest;
    
    // Skip if we already have this route
    if (uniqueRoutes.contains(routeKey)) continue;
    uniqueRoutes.add(routeKey);
    
    // Create a FlightRoute object
    FlightRoute route = new FlightRoute(flight.origin, flight.dest);
    
    // Skip routes with unknown airport coordinates
    if (!route.hasValidCoordinates()) continue;
    
    // Skip routes that involve airports in the northernmost region (to remove clutter)
    if (route.originY < 0.17 || route.destY < 0.17) continue;
    
    // Skip routes where either airport is near the very top edge (below the title)
    if (route.originY < 0.20 || route.destY < 0.20) continue;
    
    // Skip flight paths that would likely extend beyond the top of the map
    // Calculate the control point for the path to check its height
    float midX = (route.originX + route.destX) / 2;
    float midY = (route.originY + route.destY) / 2;
    float distance = dist(route.originX, route.originY, route.destX, route.destY);
    float dx = route.destX - route.originX;
    float dy = route.destY - route.originY;
    
    // Limit curve height for very long distances to prevent extreme curves
    float curveScale = min(0.2, 40.0 / distance);
    float nx = -dy / distance * distance * curveScale;
    float ny = dx / distance * distance * curveScale;
    
    float cpY = midY + ny;
    
    // Skip if the control point would be too high (near the title)
    if (cpY < 0.20) continue;
    
    // Add the route to our list
    routes.add(route);
    
    // Limit to 80 routes to avoid overcrowding
    if (routes.size() >= 80) break;
  }
  
  return routes;
}

// Helper method to format flight date
String formatFlightDate(int flightDate) {
  String dateStr = String.valueOf(flightDate);
  // Format from YYYYMMDD to MM/DD/YYYY
  if (dateStr.length() == 8) {
    String year = dateStr.substring(0, 4);
    String month = dateStr.substring(4, 6);
    String day = dateStr.substring(6, 8);
    return month + "/" + day + "/" + year;
  }
  return String.valueOf(flightDate);
}

// Helper method to get date range
String getDateRange(String dateStr) {
  // Use the PP2025 method to determine date range
  // For now, using a simplified version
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

// Draw a legend for the map
void drawMapLegend(float x, float y, float w, float h) {
  // Legend background - increase opacity and use a darker color
  fill(20, 30, 50, 240);  // Dark blue with high opacity
  stroke(#d4af37); // Gold border to match the theme
  strokeWeight(2);
  rect(x, y, w, h, 5);
  
  // Legend title
  fill(255); // White for better contrast
  textSize(14); // Slightly larger
  textAlign(LEFT, TOP);
  text("Legend", x + 10, y + 5);
  
  // Origin airport
  fill(#1A2942); // Deep blue for origin
  stroke(#bf9b30); // Gold outline
  strokeWeight(2); // Thicker outline
  ellipse(x + 20, y + 30, 10, 10); // Slightly larger
  fill(255); // White text for better contrast
  textAlign(LEFT, CENTER);
  textSize(12);
  text("Origin Airport", x + 35, y + 30);
  
  // Destination airport
  fill(#d4af37); // Gold for destination
  stroke(255); // White outline
  strokeWeight(2); // Thicker outline
  ellipse(x + 20, y + 50, 12, 12); // Slightly larger
  fill(255); // White text for better contrast
  textAlign(LEFT, CENTER);
  text("Destination Airport", x + 35, y + 50);
}

// Helper function to check if mouse is over a rectangle
boolean isMouseOverRect(float x, float y, float w, float h) {
  return (mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h);
}

// Helper function to check if mouse is over a circle
boolean isMouseOverCircle(float x, float y, float radius) {
  return (dist(mouseX, mouseY, x, y) <= radius);
}

// Helper function to check if mouseimage.png is over a pie slice
boolean isMouseOverPieSlice(float cx, float cy, float radius, float startAngle, float endAngle) {
  // Calculate the angle between mouse and center of pie
  float mouseAngle = atan2(mouseY - cy, mouseX - cx);
  if (mouseAngle < 0) mouseAngle += TWO_PI; // Convert to 0-2PI range
  
  // Adjust angles to 0-2PI range
  startAngle = startAngle % TWO_PI;
  if (startAngle < 0) startAngle += TWO_PI;
  
  endAngle = endAngle % TWO_PI;
  if (endAngle < 0) endAngle += TWO_PI;
  
  // Handle the case where the slice crosses the 0/2PI boundary
  boolean angleInRange;
  if (startAngle > endAngle) {
    angleInRange = (mouseAngle >= startAngle || mouseAngle <= endAngle);
  } else {
    angleInRange = (mouseAngle >= startAngle && mouseAngle <= endAngle);
  }
  
  // Check if mouse is within the radius
  // Use radius*2 to match the actual pie slice size in the drawing code
  float distToCenter = dist(mouseX, mouseY, cx, cy);
  return angleInRange && distToCenter <= radius*2;
}

// Helper function to check if a point is within the map boundaries (with a larger margin)
boolean isPointWithinMap(float px, float py, float mapX, float mapY, float mapW, float mapH) {
  // Asymmetric margins - stricter for top edge to avoid overlapping with title
  float marginLeft = 0.05;
  float marginRight = 0.05;
  float marginTop = 0.02;    // Stricter top margin
  float marginBottom = 0.05;
  
  return px >= mapX - marginLeft * mapW && 
         px <= mapX + mapW + marginRight * mapW && 
         py >= mapY + marginTop * mapH &&  // Stricter top bound
         py <= mapY + mapH + marginBottom * mapH;
}

// Display a popup with detailed route information
void displayRoutePopup(FlightRoute route, float centerX, float centerY) {
  // Calculate popup dimensions
  float popupWidth = 400;
  float popupHeight = 350;
  float popupX = centerX - popupWidth / 2;
  float popupY = centerY - popupHeight / 2;
  
  // Draw popup background with shadow effect
  fill(0, 100); // Shadow
  noStroke();
  rect(popupX + 8, popupY + 8, popupWidth, popupHeight, 10);
  
  // Main popup panel
  fill(#1A2942); // Dark blue background matching the app theme
  stroke(#d4af37); // Gold border
  strokeWeight(2);
  rect(popupX, popupY, popupWidth, popupHeight, 10);
  
  // Draw a close button (X)
  fill(#d4af37);
  noStroke();
  float closeX = popupX + popupWidth - 30;
  float closeY = popupY + 25;
  ellipse(closeX, closeY, 24, 24);
  
  fill(#1A2942);
  textSize(14);
  textAlign(CENTER, CENTER);
  text("X", closeX, closeY);
  
  // Check if close button is clicked
  if (mousePressed && mouseButton == LEFT && 
      dist(mouseX, mouseY, closeX, closeY) < 12) {
    showRoutePopup = false;
    clickedRoute = null;
  }
  
  // Header with route title
  fill(#d4af37); // Gold for title
  textSize(20);
  textAlign(CENTER, TOP);
  text("Flight Route Details", popupX + popupWidth/2, popupY + 20);
  
  // Route name
  textSize(18);
  fill(255);
  text(route.originCode + " → " + route.destCode, popupX + popupWidth/2, popupY + 50);
  
  // Draw columns for data
  textAlign(LEFT, TOP);
  
  // Get flight data for this route
  ArrayList<RouteData> routeData = getRouteData(route);
  
  if (routeData.size() > 0) {
    // Display route statistics
    float textY = popupY + 90;
    float colWidth = popupWidth - 60;
    
    fill(#d4af37); // Gold for headers
    textSize(16);
    text("Route Statistics:", popupX + 30, textY);
    textY += 30;
    
    // Calculate averages and other statistics
    float avgDelay = 0;
    float avgDistance = 0;
    int totalFlights = 0;
    int cancelledFlights = 0;
    int divertedFlights = 0;
    String mostCommonAirline = "N/A";
    
    // Count airlines
    HashMap<String, Integer> airlineCounts = new HashMap<String, Integer>();
    
    for (RouteData data : routeData) {
      avgDelay += data.arrLate > 0 ? data.arrLate : 0;
      avgDistance += data.distance;
      totalFlights++;
      
      if (data.cancelled) cancelledFlights++;
      if (data.diverted) divertedFlights++;
      
      // Count airlines
      if (airlineCounts.containsKey(data.airlineCode)) {
        airlineCounts.put(data.airlineCode, airlineCounts.get(data.airlineCode) + 1);
      } else {
        airlineCounts.put(data.airlineCode, 1);
      }
    }
    
    // Calculate averages
    if (totalFlights > 0) {
      avgDelay /= totalFlights;
      avgDistance /= totalFlights;
    }
    
    // Find most common airline
    int maxCount = 0;
    for (String airline : airlineCounts.keySet()) {
      if (airlineCounts.get(airline) > maxCount) {
        maxCount = airlineCounts.get(airline);
        mostCommonAirline = airline;
      }
    }
    
    // Display the statistics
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
    // No data available
    fill(255);
    textSize(16);
    textAlign(CENTER, CENTER);
    text("No detailed flight data available for this route.", 
         popupX + popupWidth/2, popupY + popupHeight/2);
  }
}

// Helper class to store route detail data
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

// Cached route data
HashMap<String, ArrayList<RouteData>> routeDataCache = new HashMap<String, ArrayList<RouteData>>();

// Query flight data for this route from PP2025
void queryRouteData(FlightRoute route) {
  // Check if we already have data for this route
  String routeKey = route.originCode + "-" + route.destCode;
  if (routeDataCache.containsKey(routeKey)) {
    return; // Data already cached
  }
  
  // Create new list for this route's data
  ArrayList<RouteData> routeData = new ArrayList<RouteData>();
  
  // Get flights from PP2025
  Flight[] flights = pp.getFlights();
  
  // Limit to 100 flights to avoid performance issues
  int count = 0;
  
  // Find flights matching this route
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
  
  // Store in cache
  routeDataCache.put(routeKey, routeData);
}

// Get cached route data
ArrayList<RouteData> getRouteData(FlightRoute route) {
  String routeKey = route.originCode + "-" + route.destCode;
  if (routeDataCache.containsKey(routeKey)) {
    return routeDataCache.get(routeKey);
  }
  return new ArrayList<RouteData>(); // Empty list if no data available
}
