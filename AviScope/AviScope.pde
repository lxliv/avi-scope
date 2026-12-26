// The main tab: settings, the draw loop, the statistics screen and all mouse and key input
import java.io.File;
import java.util.Collections;
import java.util.Comparator;
import processing.sound.*;

final int FRAME_RATE = 15;

PP2025 pp;
String csvPath;
String currentBox = "";
SoundFile buttonSound;
SoundFile themeSong;
SoundFile planeFlySound;

boolean showButtonClickEffect = false;
float clickEffectX = 0;
float clickEffectY = 0;
int clickEffectTimer = 0;
final int CLICK_EFFECT_DURATION = 5;

boolean dropdownOpen = false;
String destinationText = "";
String arrivalText = "";
String distanceText = "";

// Which screen is showing: 0 = home, 1 = map, 2 = stats
int currentScreen = 0;

String[] distanceOptions;
String[] arrivalOptions;
String[] divertedCancelledOptions = {
  "N/A",
  "Cancelled",
  "Diverted"
};

int selectedDistanceIndex = 0;
int selectedArrivalIndex = 0;
int selectedDivertedCancelledIndex = 0;

int appliedDistanceIndex = 0;
int appliedArrivalIndex = 0;
int appliedDivertedCancelledIndex = 0;
int appliedArrivalDepartureIndex = 0;

boolean distanceDropdownOpen = false;
boolean arrivalDropdownOpen = false;
boolean divertedCancelledDropdownOpen = false;

int filterDivertedCancelled = 0;

String chartType = "Bar Chart";
String[] chartTypes = {"Bar Chart", "Line Chart", "Pie Chart", "Scatter Plot", "Histogram"};
int chartTypeIndex = 0;

String[] arrivalDepartureOptions = {"N/A", "Arrivals", "Departures"};
int selectedArrivalDepartureIndex = 0;
boolean arrivalDepartureDropdownOpen = false;

String filterType = "N/A";
String dateRange = "N/A";
String airportFilter = "Origin";
String[] filterOptions = {"N/A", "Cancelled", "Diverted"};
String[] dateRanges;
String[] airportOptions = {"Origin", "Destination"};

// Colour palette, kept in one place so the app looks consistent
color bgColor = #000000;
color navBarColor = #0a1a2a;
color navHoverColor = #12283d;
color panelBgColor = #ffffff;
color headerColor = #0a1a2a;
color headerEndColor = #091625;
color dropdownHoverColor = #e6e6e6;
color goButtonColor = #bf9b30;
color goButtonHoverColor = #d4af37;
color barStartColor = #0a1a2a;
color barEndColor = #000000;
color gridLineColor = #e0e0e0;
color axisColor = #707070;
color textColor = #ffffff;
color lightTextColor = #cccccc;
color graphTextColor = #000000;
JSONObject statesData;
JSONArray airports;
boolean mapLoaded = false;
float mapZoom = 1.0;
float mapX = 0;
float mapY = 0;
boolean isDragging = false;
float dragStartX, dragStartY;
int selectedAirportIndex = -1;
final int SCREENX = 1500;
final int SCREENY = 800;
PShape usMap;

HashMap<String, float[]> airportCoordinates;

boolean filterDropdownOpen = false;

// Processing calls this first, to set the window size
void settings() {
  size(SCREENX, SCREENY);
}

// Runs once: loads the data and sounds and fills the dropdowns
void setup() {
  frameRate(FRAME_RATE);

  pp = new PP2025();
  csvPath = sketchPath() + "/flights2k.csv";
  pp.loadFlights(csvPath);

  buttonSound = new SoundFile(this, "Sounddata/ButtonSoundEffect.mp3");
  themeSong = new SoundFile(this, "Sounddata/ThemeSong.mp3");
  planeFlySound = new SoundFile(this, "Sounddata/PlaneFly.mp3");

  themeSong.amp(0.1);
  planeFlySound.amp(0.4);
  buttonSound.amp(0.5);

  distanceOptions = pp.getUniqueDistanceRanges();
  arrivalOptions = pp.getUniqueDateRanges();
  dateRanges = arrivalOptions;
  airportOptions = pp.getAirportFilterOptions();

  filterType = filterOptions[0];
  dateRange = dateRanges[0];
  airportFilter = airportOptions[0];

  appliedDistanceIndex = selectedDistanceIndex;
  appliedArrivalIndex = selectedArrivalIndex;
  appliedDivertedCancelledIndex = selectedDivertedCancelledIndex;
  appliedArrivalDepartureIndex = selectedArrivalDepartureIndex;

  createDropdowns();

  initializeAirportCoordinates();

  setupHomeScreen();
}

// Runs every frame: intro screens first, otherwise the nav bar and current screen
void draw() {
  background(bgColor);

  if (showWelcomeScreen) {
    drawWelcomeScreen();
    return;
  }

  fill(navBarColor);
  noStroke();
  rect(0, 0, SCREENX, 50);

  fill(textColor);
  textSize(16);
  textAlign(LEFT, CENTER);
  text("", 15, 25);

  drawNavButton("HOME", SCREENX / 6, 0);
  drawNavButton("MAP", SCREENX / 2, 0);
  drawNavButton("STATS", SCREENX * 5 / 6, 0);

  switch (currentScreen) {
    case 0:
      displayHomeScreen();
      break;
    case 1:
      displayMapScreen();
      break;
    case 2:
      displayStatsScreen();
      break;
  }

  if (currentScreen == 2 && filterDropdownOpen) {
    fill(0, 30);
    noStroke();
    rect(0, 0, SCREENX, SCREENY);

    drawOpenDropdowns();
  }
  else if (currentScreen == 2) {
    if (divertedCancelledDropdownOpen || arrivalDropdownOpen || distanceDropdownOpen || arrivalDepartureDropdownOpen) {
      fill(0, 30);
      noStroke();
      rect(0, 0, SCREENX, SCREENY);

      drawOpenDropdowns();
    }
  }

  if (showButtonClickEffect && clickEffectTimer > 0) {
    drawButtonClickEffect();
    clickEffectTimer--;
    if (clickEffectTimer <= 0) {
      showButtonClickEffect = false;
    }
  }
}

// One button on the top bar, with different looks for active and hover
void drawNavButton(String label, float xPos, float yPos) {
  float buttonWidth = 130;
  float buttonHeight = 50;

  boolean isHovered = mouseX >= xPos - buttonWidth / 2 &&
                      mouseX <= xPos + buttonWidth / 2 &&
                      mouseY >= yPos &&
                      mouseY <= yPos + buttonHeight;

  boolean isActive = (label.equals("HOME") && currentScreen == 0) ||
                     (label.equals("MAP") && currentScreen == 1) ||
                     (label.equals("STATS") && currentScreen == 2);

  pushMatrix();
  pushStyle();

  noStroke();
  fill(0, 30);
  rect(xPos - buttonWidth/2 + 2, yPos + 2, buttonWidth, buttonHeight);

  if (isActive) {
    for (int i = 0; i < buttonHeight; i++) {
      float inter = map(i, 0, buttonHeight, 0, 1);
      color c = lerpColor(navBarColor, color(#bf9b30), inter * 0.7);
      fill(c);
      rect(xPos - buttonWidth/2, yPos + i, buttonWidth, 1, i == 0 ? 5 : 0, i == 0 ? 5 : 0, i == buttonHeight-1 ? 5 : 0, i == buttonHeight-1 ? 5 : 0);
    }
  } else if (isHovered) {
    for (int i = 0; i < buttonHeight; i++) {
      float inter = map(i, 0, buttonHeight, 0, 1);
      color c = lerpColor(navHoverColor, color(#091625), inter);
      fill(c);
      rect(xPos - buttonWidth/2, yPos + i, buttonWidth, 1, i == 0 ? 5 : 0, i == 0 ? 5 : 0, i == buttonHeight-1 ? 5 : 0, i == buttonHeight-1 ? 5 : 0);
    }
  } else {
    for (int i = 0; i < buttonHeight; i++) {
      float inter = map(i, 0, buttonHeight, 0, 1);
      color c = lerpColor(navBarColor, color(#091625), inter);
      fill(c);
      rect(xPos - buttonWidth/2, yPos + i, buttonWidth, 1, i == 0 ? 5 : 0, i == 0 ? 5 : 0, i == buttonHeight-1 ? 5 : 0, i == buttonHeight-1 ? 5 : 0);
    }
  }

  if (isActive) {
    stroke(#d4af37, 220);
    strokeWeight(2);
    noFill();
    rect(xPos - buttonWidth/2, yPos, buttonWidth, buttonHeight, 5);

    fill(#d4af37);
    noStroke();
    rect(xPos - buttonWidth/4, yPos + buttonHeight - 3, buttonWidth/2, 3, 2);
  } else if (isHovered) {
    stroke(#0a1a2a, 100);
    strokeWeight(1);
    noFill();
    rect(xPos - buttonWidth/2, yPos, buttonWidth, buttonHeight, 5);
  }

  fill(isActive ? #d4af37 : textColor);
  textAlign(CENTER, CENTER);

  noStroke();
  if (label.equals("HOME")) {
    beginShape();
    vertex(xPos - 8, yPos + 25);
    vertex(xPos - 8, yPos + 18);
    vertex(xPos, yPos + 12);
    vertex(xPos + 8, yPos + 18);
    vertex(xPos + 8, yPos + 25);
    endShape(CLOSE);

    beginShape();
    vertex(xPos - 10, yPos + 19);
    vertex(xPos, yPos + 10);
    vertex(xPos + 10, yPos + 19);
    endShape(CLOSE);
  } else if (label.equals("MAP")) {
    ellipse(xPos, yPos + 18, 16, 16);
    fill(isActive ? color(#0a1a2a) : color(#0a1a2a));
    ellipse(xPos, yPos + 18, 10, 10);
    fill(isActive ? #d4af37 : textColor);
    ellipse(xPos, yPos + 18, 3, 3);
  } else if (label.equals("STATS")) {
    rect(xPos - 9, yPos + 22, 4, 6);
    rect(xPos - 2, yPos + 16, 4, 12);
    rect(xPos + 5, yPos + 12, 4, 16);
  }

  textSize(15);
  fill(isActive ? #ffffff : textColor);
  text(label, xPos, yPos + buttonHeight/2 + 8);

  popStyle();
  popMatrix();
}

// The three screens
void displayHomeScreen() {
  drawPanelWithShadow(50, 70, SCREENX - 100, SCREENY - 120);

  float panelHeight = SCREENY - 190;

  int lineHeight = 26;
  int totalLines = 12;
  float totalContentHeight = 24 + 10 + (lineHeight * totalLines);

  float startY = 70 + (panelHeight - totalContentHeight) / 2;

  fill(graphTextColor);

  textAlign(CENTER, TOP);
  textSize(24);
  text("Welcome to Project G-30: Flight Data Analytics", SCREENX/2, startY);

  textSize(25);

  String[] welcomeLines = {
    "Greetings!",
    "",
    "We are Team G-30 (Avi-Scope) , a dynamic group of problem-solvers passionate about aviation and data analytics.",
    "",
    "Our team—Lalith Varanasi, Sherwin Santo, Tadhagath Marepalli, Alex Leung, Gian De Leon,",
    "Mohammed Mohiuddin Hossain, and Mohamed Ahmed Mohamed—is committed to delivering",
    "meaningful insights through the power of flight data.",
    "",
    "In this project, we aim to analyze and interpret flight data with precision, uncovering patterns,",
    "trends, and key insights that contribute to a deeper understanding of aviation operations.",
    "",
    "Welcome aboard!"
  };

  float yPos = startY + 40;

  for (String line : welcomeLines) {
    text(line, SCREENX/2, yPos);
    yPos += lineHeight;
  }
}

void displayMapScreen() {
  drawPanelWithShadow(50, 70, SCREENX - 100, SCREENY - 120);

  drawGradientRect(50, 70, SCREENX - 100, 50, headerColor, headerEndColor, true);

  fill(textColor);
  textSize(20);
  textAlign(CENTER, CENTER);
  text("Flight Route Map", SCREENX / 2, 95);

  drawPanelWithShadow(50, 120, SCREENX - 100, SCREENY - 190);

  drawFlightMap(55, 125, SCREENX - 110, SCREENY - 200, "N/A", "N/A", "N/A", "N/A");
}

void displayStatsScreen() {
  drawPanelWithShadow(50, 70, SCREENX - 100, SCREENY - 120);

  drawGradientRect(50, 70, SCREENX - 100, 50, headerColor, headerEndColor, true);

  float panelWidth = SCREENX - 100;
  float filterBarHeight = 60;
  float dropdownHeight = 30;

  fill(#0a1a2a);
  noStroke();
  rect(50, 120, panelWidth, filterBarHeight, 0, 0, 5, 5);

  float filterDropdownWidth = panelWidth - 50;
  float filterX = (SCREENX - filterDropdownWidth) / 2;
  float filterY = 132;

  fill(255);
  textSize(15);
  textAlign(LEFT, BOTTOM);
  text("Filter...", filterX, 128);

  stroke(80);
  strokeWeight(1);
  fill(255);
  rect(filterX, filterY, filterDropdownWidth, 30, 4);

  if (mouseX >= filterX && mouseX <= filterX + filterDropdownWidth && mouseY >= filterY && mouseY <= filterY + 30) {
    fill(240);
    noStroke();
    rect(filterX + 1, filterY + 1, filterDropdownWidth - 2, 28, 3);

    fill(#d4af37);
    noStroke();
    ellipse(filterX + 5, filterY + 15, 6, 6);
  }

  fill(graphTextColor);
  textSize(14);
  textAlign(LEFT, CENTER);

  String filterDisplay = "";
  if (appliedDivertedCancelledIndex > 0) {
    filterDisplay += "Type: " + divertedCancelledOptions[appliedDivertedCancelledIndex] + " | ";
  }
  if (appliedArrivalIndex > 0) {
    filterDisplay += "Date: " + arrivalOptions[appliedArrivalIndex] + " | ";
  }
  if (appliedDistanceIndex > 0) {
    filterDisplay += "Distance: " + distanceOptions[appliedDistanceIndex] + " | ";
  }
  if (appliedArrivalDepartureIndex > 0) {
    filterDisplay += "View: " + arrivalDepartureOptions[appliedArrivalDepartureIndex];
  }

  if (filterDisplay.isEmpty()) {
    filterDisplay = "Filter...";
  }

  if (textWidth(filterDisplay) > filterDropdownWidth - 50) {
    int chars = 0;
    while (chars < filterDisplay.length() && textWidth(filterDisplay.substring(0, chars) + "...") < filterDropdownWidth - 50) {
      chars++;
    }
    filterDisplay = filterDisplay.substring(0, chars > 0 ? chars - 1 : 0) + "...";
  }

  text(filterDisplay, filterX + 10, filterY + 15);

  fill(#d4af37);
  noStroke();
  beginShape();
  vertex(filterX + filterDropdownWidth - 20, filterY + 12);
  vertex(filterX + filterDropdownWidth - 10, filterY + 12);
  vertex(filterX + filterDropdownWidth - 15, filterY + 18);
  endShape(CLOSE);

  drawGradientRect(50, 190, SCREENX - 100, 40, color(#0a1a2a), color(#091625), true);

  fill(textColor);
  textSize(18);
  textAlign(CENTER, CENTER);
  text(chartType, SCREENX/2, 210);

  drawArrow(100, 210, "<");
  drawArrow(SCREENX - 100, 210, ">");

  drawPanelWithShadow(50, 240, SCREENX - 100, SCREENY - 290);

  String filterType = divertedCancelledOptions[selectedDivertedCancelledIndex];
  String dateRange = arrivalOptions[selectedArrivalIndex];
  String distanceRange = distanceOptions[selectedDistanceIndex];
  String viewType = arrivalDepartureOptions[selectedArrivalDepartureIndex];

  println("Drawing graph with view type: " + viewType);

  pushMatrix();
  pushStyle();

  int[] graphData = pp.getDistributionData(filterType, dateRange, distanceRange);
  drawGraph(graphData, 50, 240, SCREENX - 100, SCREENY - 290, chartType);

  popStyle();
  popMatrix();
}

// Small drawing helpers
void drawPanelWithShadow(float x, float y, float w, float h) {
  noStroke();
  fill(0, 60);
  rect(x + 4, y + 4, w, h, 5);

  fill(panelBgColor);
  stroke(60);
  strokeWeight(1);
  rect(x, y, w, h, 5);
  noStroke();
}

void drawGradientRect(float x, float y, float w, float h, color c1, color c2) {
  drawGradientRect(x, y, w, h, c1, c2, false);
}

void drawGradientRect(float x, float y, float w, float h, color c1, color c2, boolean rounded) {
  noStroke();
  for (int i = 0; i < h; i++) {
    float inter = map(i, 0, h, 0, 1);
    color c = lerpColor(c1, c2, inter);
    fill(c);
    if (rounded && i == 0) {
      rect(x, y + i, w, 1, 5, 5, 0, 0);
    } else if (rounded && i == h-1) {
      rect(x, y + i, w, 1, 0, 0, 5, 5);
    } else {
      rect(x, y + i, w, 1);
    }
  }
}

// A dropdown box, plus its list when open
void drawDropdown(float x, float y, float width, String[] options, int selectedIndex, boolean isOpen) {
  stroke(80);
  strokeWeight(1);
  fill(255);
  rect(x, y, width, 30, 4);

  if (mouseX >= x && mouseX <= x + width && mouseY >= y && mouseY <= y + 30) {
    fill(240);
    noStroke();
    rect(x + 1, y + 1, width - 2, 28, 3);

    fill(navBarColor);
    noStroke();
    ellipse(x + 5, y + 15, 6, 6);
  }

  fill(graphTextColor);
  textSize(14);
  textAlign(LEFT, CENTER);

  String displayText = options[selectedIndex];
  int maxTextWidth = int(width - 35);
  if (textWidth(displayText) > maxTextWidth) {
    int chars = 0;
    while (chars < displayText.length() && textWidth(displayText.substring(0, chars) + "...") < maxTextWidth) {
      chars++;
    }
    displayText = displayText.substring(0, chars > 0 ? chars - 1 : 0) + "...";
  }
  text(displayText, x + 10, y + 15);

  fill(navBarColor);
  noStroke();
  beginShape();
  vertex(x + width - 20, y + 12);
  vertex(x + width - 10, y + 12);
  vertex(x + width - 15, y + 20);
  endShape(CLOSE);
}

// Fetches the filtered data for the chart
void drawGraph(int[] data, float x, float y, float w, float h, String type) {
    float margin = 70;
    float graphX = x + margin;
    float graphY = y + margin;
    float graphW = w - 2*margin;
    float graphH = h - 2*margin;

    String filterType = divertedCancelledOptions[appliedDivertedCancelledIndex];
    String dateRange = arrivalOptions[appliedArrivalIndex];
    String distanceRange = distanceOptions[appliedDistanceIndex];
    String viewType = arrivalDepartureOptions[appliedArrivalDepartureIndex];

    println("Current applied filters - Type: " + filterType + ", Date: " + dateRange +
            ", Distance: " + distanceRange + ", View: " + viewType);

    ArrayList<PP2025.AirportDistanceData> airportData = pp.getAirportData(filterType, dateRange, distanceRange, viewType);

    drawAirportDistanceGraph(airportData, graphX, graphY, graphW, graphH, type);
}

// Draws the airport distances in whichever chart style is selected
void drawAirportDistanceGraph(ArrayList<PP2025.AirportDistanceData> data, float graphX, float graphY, float graphW, float graphH, String type) {
    fill(255);
    noStroke();
    rect(graphX, graphY, graphW, graphH, 5);

    int maxDistance = 0;
    for (PP2025.AirportDistanceData airport : data) {
        if (airport.distance > maxDistance) {
            maxDistance = airport.distance;
        }
    }

    if (maxDistance > 0) {
        int magnitude = 1;
        while (maxDistance > 10) {
            maxDistance /= 10;
            magnitude *= 10;
        }
        maxDistance = (int)(Math.ceil(maxDistance * 1.1) * magnitude);
    }

    maxDistance = max(maxDistance, 100);

    float leftMargin = 120;
    float rightMargin = 20;
    float topMargin = 50;
    float bottomMargin = 70;

    float chartX = graphX + leftMargin;
    float chartY = graphY + topMargin;
    float chartW = graphW - (leftMargin + rightMargin);
    float chartH = graphH - (topMargin + bottomMargin);

    float titleY = graphY - 20;
    fill(graphTextColor);
    textAlign(CENTER, TOP);
    textSize(20);
    String viewType = arrivalDepartureOptions[selectedArrivalDepartureIndex];
    String title = "Flight Distances by Airport";
    if (!viewType.equals("N/A")) {
        title += " (" + viewType + ")";
    }

    String subtitle = "";
    if (!divertedCancelledOptions[selectedDivertedCancelledIndex].equals("N/A")) {
        subtitle += divertedCancelledOptions[selectedDivertedCancelledIndex] + " Flights";
    }
    if (!arrivalOptions[selectedArrivalIndex].equals("N/A")) {
        if (subtitle.length() > 0) subtitle += " | ";
        subtitle += "Date: " + arrivalOptions[selectedArrivalIndex];
    }
    if (!distanceOptions[selectedDistanceIndex].equals("N/A")) {
        if (subtitle.length() > 0) subtitle += " | ";
        subtitle += "Distance: " + distanceOptions[selectedDistanceIndex];
    }

    fill(graphTextColor);
    text(title, graphX + graphW/2, titleY);

    if (subtitle.length() > 0) {
        textSize(13);
        fill(graphTextColor);
        text(subtitle, graphX + graphW/2, titleY + 25);
    }

    if (data.size() == 0) {
        fill(graphTextColor);
        textAlign(CENTER, CENTER);
        textSize(16);
        text("No matching flights found with the selected criteria", chartX + chartW/2, chartY + chartH/2);
        return;
    }

    Collections.sort(data, new Comparator<PP2025.AirportDistanceData>() {
        public int compare(PP2025.AirportDistanceData a, PP2025.AirportDistanceData b) {
            return b.distance - a.distance;
        }
    });

    if (data.size() > 10 && !type.equals("Histogram") && !type.equals("Scatter Plot")) {
        data = new ArrayList<PP2025.AirportDistanceData>(data.subList(0, 10));
    }

    if (type.equals("Scatter Plot") && data.size() > 30) {
        data = new ArrayList<PP2025.AirportDistanceData>(data.subList(0, 30));
    }

    float scale = chartH / (maxDistance > 0 ? maxDistance : 1);

    float totalBarsWidth = chartW * 0.9;
    float pointSpacing = totalBarsWidth / (data.size() > 1 ? (data.size() - 1) : 1);
    float startX = chartX + (chartW - totalBarsWidth) / 2;

    if (type.equals("Histogram")) {
        fill(255);
        noStroke();
        rectMode(CORNER);
        rect(graphX, titleY - 30, graphW, graphH + 100);

        fill(graphTextColor);
        textAlign(CENTER, TOP);
        textSize(20);

        text("Flight Distance Distribution", graphX + graphW/2, titleY);

        textSize(13);
        fill(graphTextColor);
        text("Shows frequency of flights across distance ranges", graphX + graphW/2, titleY + 25);

        fill(255);
        noStroke();
        rect(chartX, chartY, chartW, chartH);

        drawAxesAndGrid(chartX, chartY, chartW, chartH, maxDistance);

        int numBins = 10;
        int binSize = maxDistance / numBins;
        int[] bins = new int[numBins];

        for (PP2025.AirportDistanceData airport : data) {
            int binIndex = min(numBins - 1, (int)floor(airport.distance / binSize));
            bins[binIndex]++;
        }

        int maxBinCount = 0;
        for (int count : bins) {
            maxBinCount = max(maxBinCount, count);
        }
        maxBinCount = max(maxBinCount, 1);

        float actualChartX = chartX + 50;
        float actualChartWidth = chartW - 70;
        float actualChartY = chartY;
        float actualChartHeight = chartH - 5;

        float barWidth = actualChartWidth / numBins;

        pushMatrix();
        clip(actualChartX, actualChartY, actualChartWidth, actualChartHeight);

        for (int i = 0; i < numBins; i++) {
            float barHeight = (bins[i] / (float)maxBinCount) * actualChartHeight * 0.9;

            float barX = actualChartX + (i * barWidth);
            float barY = chartY + chartH - barHeight;

            boolean isHovered = isMouseOverRect(barX, barY, barWidth - 1, barHeight);

            noStroke();
            beginShape();
            for (float j = 0; j < barHeight; j++) {
                float inter = map(j, 0, barHeight > 0 ? barHeight : 1, 0, 1);
                color c = lerpColor(barStartColor, barEndColor, inter);
                if (isHovered) {
                    c = lerpColor(c, color(#bf9b30), 0.3);
                }
                fill(c);
                rect(barX, barY + j, barWidth - 1, 1);
            }
            endShape();

            if (isHovered) {
                int binStart = i * binSize;
                int binEnd = (i + 1) * binSize;
                String tooltipText = nfc(binStart) + "-" + nfc(binEnd) + " km: " + bins[i] + " flights";

                float tooltipX = barX + barWidth/2;
                float tooltipY = chartY + 20;

                float tooltipWidth = textWidth(tooltipText) + 20;
                float tooltipHeight = 25;

                noStroke();
                fill(0, 180);
                rectMode(CENTER);
                rect(tooltipX, tooltipY, tooltipWidth, tooltipHeight, 5);

                stroke(200);
                strokeWeight(0.8);
                line(tooltipX, tooltipY + tooltipHeight/2, barX + barWidth/2, barY);

                fill(255);
                textAlign(CENTER, CENTER);
                textSize(12);
                text(tooltipText, tooltipX, tooltipY);

                noStroke();
                rectMode(CORNER);
            }

            int binStart = i * binSize;
            int binEnd = (i + 1) * binSize;
            String rangeLabel = nfc(binStart) + "-" + nfc(binEnd);

            stroke(axisColor);
            strokeWeight(1);
            line(barX + barWidth/2, chartY + chartH, barX + barWidth/2, chartY + chartH + 5);

            if (bins[i] > 0) {
                float labelY = barY - 5;
                if (barHeight > 40) {
                    labelY = barY + 20;
                }

                if (labelY >= chartY && labelY <= chartY + chartH - 20) {
                    String countLabel = str(bins[i]) + " flights";
                    fill(255);
                    textAlign(CENTER, BOTTOM);
                    textSize(11);
                    text(countLabel, barX + barWidth/2, labelY);
                }
            }
        }

        noClip();
        popMatrix();

        for (int i = 0; i < numBins; i++) {
            int binStart = i * binSize;
            int binEnd = (i + 1) * binSize;
            String rangeLabel = nfc(binStart) + "-" + nfc(binEnd);

            float barX = actualChartX + (i * barWidth);

            stroke(axisColor);
            strokeWeight(1);
            line(barX + barWidth/2, chartY + chartH, barX + barWidth/2, chartY + chartH + 5);

            pushMatrix();
            translate(barX + barWidth/2, chartY + chartH + 15);
            rotate(PI/4);
            textAlign(LEFT, CENTER);
            textSize(10);
            fill(graphTextColor);
            text(rangeLabel, 0, 0);
            popMatrix();
        }

        stroke(axisColor);
        strokeWeight(2);
        line(chartX, chartY + chartH, chartX + chartW, chartY + chartH);

        pushMatrix();
        translate(chartX - 90, chartY + chartH/2);
        rotate(-HALF_PI);
        textAlign(CENTER, CENTER);
        textSize(14);
        fill(textColor);
        text("Number of Flights", 0, 0);
        popMatrix();

        textAlign(CENTER, CENTER);
        textSize(14);
        fill(textColor);
        text("Distance Ranges (km)", chartX + chartW/2, chartY + chartH + 80);
    } else if (type.equals("Pie Chart")) {
        float pieX = graphX + graphW/2;
        float pieY = graphY + graphH/2;
        float pieRadius = min(chartW, chartH) * 0.35;

        fill(255);
        noStroke();
        rect(graphX, graphY, graphW, graphH, 5);

        float totalDistance = 0;
        for (PP2025.AirportDistanceData airport : data) {
            totalDistance += airport.distance;
        }

        if (data.size() == 0 || totalDistance == 0) {
            fill(graphTextColor);
            textAlign(CENTER, CENTER);
            textSize(16);
            text("No matching flights found with the selected criteria", pieX, pieY);
            return;
        }

        float startAngle = -HALF_PI;
        for (int i = 0; i < data.size(); i++) {
            PP2025.AirportDistanceData airport = data.get(i);
            float sliceAngle = (airport.distance / totalDistance) * TWO_PI;

            boolean isHovered = isMouseOverPieSlice(pieX, pieY, pieRadius, startAngle, startAngle + sliceAngle);

            color sliceColor = lerpColor(barStartColor, barEndColor, (float)i/data.size());

            if (isHovered) {
                sliceColor = lerpColor(sliceColor, color(#bf9b30), 0.3);
                fill(sliceColor);
                stroke(255);
                strokeWeight(3);
                arc(pieX, pieY, pieRadius*2.1, pieRadius*2.1, startAngle, startAngle + sliceAngle, PIE);
            } else {
                fill(sliceColor);
                stroke(255);
                strokeWeight(2);
                arc(pieX, pieY, pieRadius*2, pieRadius*2, startAngle, startAngle + sliceAngle, PIE);
            }

            float midAngle = startAngle + sliceAngle/2;
            float labelDistance = pieRadius * 1.3;
            float labelX = pieX + cos(midAngle) * labelDistance;
            float labelY = pieY + sin(midAngle) * labelDistance;

            stroke(80);
            strokeWeight(1.2);
            line(pieX + cos(midAngle) * pieRadius,
                 pieY + sin(midAngle) * pieRadius,
                 labelX, labelY);

            String airportCode = getAirportCode(airport.airport);
            String percentText = nf((airport.distance/totalDistance) * 100, 0, 1) + "%";
            String labelText = airportCode + ": " + nfc(airport.distance) + "km (" + percentText + ")";

            float labelWidth = textWidth(labelText) + 16;
            float labelHeight = 24;

            noStroke();
            fill(255, 240);
            rectMode(CENTER);
            rect(labelX, labelY, labelWidth, labelHeight, 4);
            rectMode(CORNER);

            fill(0);
            textAlign(CENTER, CENTER);
            textSize(12);
            text(labelText, labelX, labelY);

            startAngle += sliceAngle;
        }

        fill(graphTextColor);
        textAlign(CENTER, TOP);
        textSize(16);
        text("Flight Distances by Airport", pieX, graphY + 20);
    } else if (type.equals("Scatter Plot")) {
        fill(255);
        noStroke();
        rect(graphX, graphY, graphW, graphH, 5);

        drawAxesAndGrid(chartX, chartY, chartW, chartH, maxDistance);

        float[] xValues = new float[data.size()];
        float[] yValues = new float[data.size()];
        float[] distances = new float[data.size()];

        for (int i = 0; i < data.size(); i++) {
            PP2025.AirportDistanceData airport = data.get(i);
            float xPos = startX + i * pointSpacing;
            float yPos = chartY + chartH - (airport.distance * scale);

            xValues[i] = xPos;
            yValues[i] = yPos;
            distances[i] = airport.distance;

        }

        if (data.size() >= 2) {
            float[] indices = new float[data.size()];
            for (int i = 0; i < data.size(); i++) {
                indices[i] = i;
            }

            float[] regressionCoeffs = linearRegression(indices, distances);
            float slope = regressionCoeffs[0];
            float intercept = regressionCoeffs[1];

            stroke(#000000);
            strokeWeight(2.5);
            strokeCap(ROUND);

            float x1 = startX;
            float y1 = chartY + chartH - ((intercept + slope * 0) * scale);
            float x2 = startX + pointSpacing * (data.size() - 1);
            float y2 = chartY + chartH - ((intercept + slope * (data.size() - 1)) * scale);

            y1 = constrain(y1, chartY, chartY + chartH);
            y2 = constrain(y2, chartY, chartY + chartH);

            drawGradientLine(x1, y1, x2, y2, color(#000000, 230), color(#000000, 230), 2.5);

            float labelX = constrain(x2 - 40, chartX + 40, chartX + chartW - 40);
            float labelY = constrain(y2 - 15, chartY + 15, chartY + chartH - 15);

            noStroke();
            fill(255, 220);
            rectMode(CENTER);
            rect(labelX, labelY, textWidth("Trend Line") + 10, 20, 3);

            fill(#000000);
            textAlign(CENTER, CENTER);
            textSize(11);
            text("Trend Line", labelX, labelY);
        }

        for (int i = 0; i < data.size(); i++) {
            PP2025.AirportDistanceData airport = data.get(i);
            float xPos = xValues[i];
            float yPos = yValues[i];

            boolean isHovered = isMouseOverCircle(xPos, yPos, 7);

            noStroke();
            fill(0, 40);
            ellipse(xPos + 2, yPos + 2, 14, 14);

            if (isHovered) {
                fill(#333333);
                stroke(255);
                strokeWeight(2.5);
                ellipse(xPos, yPos, 16, 16);
            } else {
                fill(#4A86E8);
                stroke(255);
                strokeWeight(1.5);
                ellipse(xPos, yPos, 12, 12);
            }
        }

        for (int i = 0; i < data.size(); i++) {
            PP2025.AirportDistanceData airport = data.get(i);
            float xPos = xValues[i];
            float yPos = yValues[i];

            drawXAxisLabel(chartX, chartY, chartH, xPos, airport.airport);

            if (dist(mouseX, mouseY, xPos, yPos) < 10) {
                String tooltipText = airport.airport + ": " + nfc(airport.distance) + " km";
                float tooltipWidth = textWidth(tooltipText) + 20;
                float tooltipHeight = 30;

                float tooltipX = constrain(xPos, chartX + tooltipWidth/2, chartX + chartW - tooltipWidth/2);
                float tooltipY = constrain(yPos - 70, chartY + 20, chartY + chartH - 40);

                noStroke();
                fill(50, 220);
                rectMode(CENTER);
                rect(tooltipX, tooltipY, tooltipWidth, tooltipHeight, 5);

                fill(255);
                textAlign(CENTER, CENTER);
                textSize(12);
                text(tooltipText, tooltipX, tooltipY);
            }
        }

        drawYAxisTitle(chartX, chartY, chartH);

        drawXAxisTitle(chartX, chartY, chartH, chartW);
    } else {
        drawAxesAndGrid(chartX, chartY, chartW, chartH, maxDistance);

        if (type.equals("Bar Chart")) {
            float barWidth = min(pointSpacing * 0.7, 60);

            for (int i = 0; i < data.size(); i++) {
                PP2025.AirportDistanceData airport = data.get(i);
                float barHeight = min(airport.distance * scale, chartH);
                float barX = startX + i * pointSpacing - barWidth/2;

                boolean isHovered = isMouseOverRect(barX, chartY + chartH - barHeight, barWidth, barHeight);

                noStroke();
                for (float j = 0; j < barHeight; j++) {
                    float inter = map(j, 0, barHeight > 0 ? barHeight : 1, 0, 1);
                    color c = lerpColor(barStartColor, barEndColor, inter);
                    if (isHovered) {
                        c = lerpColor(c, color(#bf9b30), 0.3);
                    }
                    fill(c);
                    rect(barX, chartY + chartH - j, barWidth, 1);
                }

                if (isHovered) {
                    String tooltipText = airport.airport + ": " + nfc(airport.distance) + " km";
                    float tooltipWidth = textWidth(tooltipText) + 20;
                    float tooltipHeight = 30;

                    float tooltipX = barX + barWidth/2;
                    float tooltipY = chartY + chartH - barHeight - 60;

                    noStroke();
                    fill(50, 220);
                    rectMode(CENTER);
                    rect(tooltipX, tooltipY, tooltipWidth, tooltipHeight, 5);

                    fill(255);
                    textAlign(CENTER, CENTER);
                    textSize(12);
                    text(tooltipText, tooltipX, tooltipY);
                }

                String distanceLabel = nfc(airport.distance) + " km";
                float labelWidth = textWidth(distanceLabel) + 10;
                float labelHeight = 20;

                float labelY = chartY + chartH - barHeight - 20;

                noStroke();
                fill(255, 220);
                rectMode(CENTER);
                rect(barX + barWidth/2, labelY, labelWidth, labelHeight, 3);
                rectMode(CORNER);

                fill(textColor);
                textAlign(CENTER, CENTER);
                textSize(12);
                text(distanceLabel, barX + barWidth/2, labelY);

                drawXAxisLabel(chartX, chartY, chartH, barX + barWidth/2, airport.airport);
            }
        } else if (type.equals("Line Chart")) {
            float[] pointsX = new float[data.size()];
            float[] pointsY = new float[data.size()];

            for (int i = 0; i < data.size(); i++) {
                PP2025.AirportDistanceData airport = data.get(i);
                pointsX[i] = startX + i * pointSpacing;
                pointsY[i] = chartY + chartH - min(airport.distance * scale, chartH);
            }

            noStroke();
            beginShape();
            for (int i = 0; i < data.size(); i++) {
                vertex(pointsX[i], pointsY[i]);
            }
            vertex(pointsX[data.size()-1], chartY + chartH);
            vertex(pointsX[0], chartY + chartH);

            fill(barStartColor, 50);
            endShape(CLOSE);

            stroke(barEndColor);
            strokeWeight(2.5);
            noFill();
            beginShape();
            for (int i = 0; i < data.size(); i++) {
                vertex(pointsX[i], pointsY[i]);
            }
            endShape();

            for (int i = 0; i < data.size(); i++) {
                PP2025.AirportDistanceData airport = data.get(i);
                float pointX = pointsX[i];
                float pointY = pointsY[i];

                boolean isHovered = isMouseOverCircle(pointX, pointY, 5);

                strokeWeight(1.5);
                stroke(barEndColor);

                if (isHovered) {
                    strokeWeight(2.5);
                    stroke(#091625);
                    fill(#0a1a2a);

                    String tooltipText = airport.airport + ": " + nfc(airport.distance) + " km";
                    float tooltipWidth = textWidth(tooltipText) + 20;
                    float tooltipHeight = 30;

                    float tooltipX = pointX;
                    float tooltipY = pointY - 60;

                    noStroke();
                    fill(50, 220);
                    rectMode(CENTER);
                    rect(tooltipX, tooltipY, tooltipWidth, tooltipHeight, 5);

                    fill(255);
                    textAlign(CENTER, CENTER);
                    textSize(12);
                    text(tooltipText, tooltipX, tooltipY);

                    strokeWeight(1.5);
                    stroke(barEndColor);
                    fill(#0a1a2a);
                } else {
                    fill(#996600);
                    stroke(#091625);
                    strokeWeight(1.5);
                }

                if (i % 3 == 0) {
                    ellipse(pointX, pointY, isHovered ? 14 : 10, isHovered ? 14 : 10);
                } else if (i % 3 == 1) {
                    rectMode(CENTER);
                    rect(pointX, pointY, isHovered ? 13 : 9, isHovered ? 13 : 9);
                    rectMode(CORNER);
                } else {
                    pushMatrix();
                    translate(pointX, pointY);
                    rotate(PI/4);
                    float size = isHovered ? 6.5 : 4.5;
                    rect(-size, -size, size*2, size*2);
                    popMatrix();
                }

                String airportCode = getAirportCode(airport.airport);

                float labelX, labelY;
                boolean labelOnRight = (i < data.size() / 2);
                int positionMod = i % 5;

                labelX = labelOnRight ? pointX + 15 : pointX - 15;
                labelY = pointY - 5 - (positionMod * 8);

                String labelText = nfc(airport.distance) + " km - " + airportCode;
                float labelWidth = textWidth(labelText) + 10;
                float labelHeight = 20;

                stroke(#091625);
                strokeWeight(1);
                fill(0);
                rectMode(CENTER);
                rect(labelOnRight ? labelX + labelWidth/2 - 5 : labelX - labelWidth/2 + 5,
                     labelY, labelWidth, labelHeight, 4);
                rectMode(CORNER);

                stroke(#091625);
                strokeWeight(1.2);
                line(pointX, pointY, labelOnRight ? labelX - 5 : labelX + 5, labelY);

                noStroke();
                fill(textColor);
                textAlign(labelOnRight ? LEFT : RIGHT, CENTER);
                textSize(12);
                text(labelText, labelX, labelY);

                drawXAxisLabel(chartX, chartY, chartH, pointX, airport.airport);
            }
        }

        drawYAxisTitle(chartX, chartY, chartH);

        drawXAxisTitle(chartX, chartY, chartH, chartW);
    }
}

// Axes, grid lines and labels
void drawAxesAndGrid(float chartX, float chartY, float chartW, float chartH, int maxDistance) {
    stroke(gridLineColor);
    strokeWeight(0.8);

    int numHGridLines = 5;
    for (int i = 0; i <= numHGridLines; i++) {
        float yPos = chartY + chartH * (1 - i/(float)numHGridLines);
        line(chartX, yPos, chartX + chartW, yPos);
    }

    int numVerticalLines = 5;
    for (int i = 0; i <= numVerticalLines; i++) {
        float xPos = chartX + (chartW/numVerticalLines) * i;
        line(xPos, chartY, xPos, chartY + chartH);
    }

    stroke(axisColor);
    strokeWeight(2);
    line(chartX, chartY, chartX, chartY + chartH);
    line(chartX, chartY + chartH, chartX + chartW, chartY + chartH);

    fill(graphTextColor);
    textAlign(RIGHT, CENTER);
    textSize(12);

    for (int i = 0; i <= numHGridLines; i++) {
        float labelY = chartY + chartH * (1 - i/(float)numHGridLines);
        String label = nfc(int(maxDistance * i/(float)numHGridLines)) + " km";
        text(label, chartX - 25, labelY);

        stroke(axisColor);
        strokeWeight(1);
        line(chartX - 5, labelY, chartX, labelY);
    }
}

void drawXAxisLabel(float chartX, float chartY, float chartH, float xPos, String airport) {
    pushMatrix();
    translate(xPos, chartY + chartH + 15);
    rotate(PI/4);
    textAlign(LEFT, CENTER);
    textSize(11);
    fill(graphTextColor);

    String airportCode = getAirportCode(airport);
    text(airportCode, 0, 0);
    popMatrix();

    stroke(axisColor);
    strokeWeight(1);
    line(xPos, chartY + chartH, xPos, chartY + chartH + 5);
}

void drawYAxisTitle(float chartX, float chartY, float chartH) {
    pushMatrix();
    translate(chartX - 90, chartY + chartH/2);
    rotate(-HALF_PI);
    textAlign(CENTER, CENTER);
    textSize(14);
    fill(graphTextColor);
    text("Flight Distance (km)", 0, 0);
    popMatrix();
}

void drawXAxisTitle(float chartX, float chartY, float chartH, float chartW) {
    textAlign(CENTER, CENTER);
    textSize(14);
    fill(graphTextColor);
    text("Airports", chartX + chartW/2, chartY + chartH + 45);
}

void drawGradientLine(float x1, float y1, float x2, float y2, color c1, color c2, float weight) {
    float d = dist(x1, y1, x2, y2);
    float steps = max(d/2, 10);

    for (int i = 0; i < steps; i++) {
        float t = i / steps;
        float xt1 = lerp(x1, x2, t);
        float yt1 = lerp(y1, y2, t);
        float xt2 = lerp(x1, x2, t + 1/steps);
        float yt2 = lerp(y1, y2, t + 1/steps);

        color c = lerpColor(c1, c2, t);
        stroke(c);
        strokeWeight(weight);
        line(xt1, yt1, xt2, yt2);
    }
}

float[] linearRegression(float[] x, float[] y) {
    float meanX = 0;
    float meanY = 0;

    for (int i = 0; i < x.length; i++) {
        meanX += x[i];
        meanY += y[i];
    }

    meanX /= x.length;
    meanY /= y.length;

    float numerator = 0;
    float denominator = 0;

    for (int i = 0; i < x.length; i++) {
        numerator += (x[i] - meanX) * (y[i] - meanY);
        denominator += (x[i] - meanX) * (x[i] - meanX);
    }

    float slope = denominator != 0 ? numerator / denominator : 0;
    float intercept = meanY - slope * meanX;

    return new float[] { slope, intercept };
}

// Cuts "JFK (NY)" down to the airport code
String getAirportCode(String airport) {
    String[] parts = airport.split("[ \\(]");
    if (parts.length > 0) {
        return parts[0];
    }
    return airport;
}

void drawArrow(float x, float y, String direction) {
  noStroke();
  fill(#0a1a2a);
  if (mouseX >= x - 15 && mouseX <= x + 15 && mouseY >= y - 15 && mouseY <= y + 15) {
    fill(#12283d);
  }
  ellipse(x, y, 30, 30);

  fill(#d4af37);
  beginShape();
  if (direction.equals("<")) {
    vertex(x + 6, y - 8);
    vertex(x - 6, y);
    vertex(x + 6, y + 8);
  } else {
    vertex(x - 6, y - 8);
    vertex(x + 6, y);
    vertex(x - 6, y + 8);
  }
  endShape(CLOSE);
}

void playButtonSound() {
  if (buttonSound != null && !buttonSound.isPlaying()) {
    buttonSound.play();
  }

  showButtonClickEffect = true;
  clickEffectX = mouseX;
  clickEffectY = mouseY;
  clickEffectTimer = CLICK_EFFECT_DURATION;
}

// Runs on every click: works out what was under the mouse
void mousePressed() {
  if (showWelcomeScreen) {
    handleWelcomeScreenClick();
    return;
  }

  if (mouseY >= 0 && mouseY <= 50) {
    float buttonWidth = 130;

    if (mouseX >= SCREENX / 6 - buttonWidth/2 && mouseX <= SCREENX / 6 + buttonWidth/2) {
      playButtonSound();
      currentScreen = 0;
      return;
    }
    if (mouseX >= SCREENX / 2 - buttonWidth/2 && mouseX <= SCREENX / 2 + buttonWidth/2) {
      playButtonSound();
      currentScreen = 1;
      return;
    }
    if (mouseX >= SCREENX * 5 / 6 - buttonWidth/2 && mouseX <= SCREENX * 5 / 6 + buttonWidth/2) {
      playButtonSound();
      currentScreen = 2;
      return;
    }
  }

  if (currentScreen != 2 && currentScreen != 1) return;

  float panelWidth = SCREENX - 100;
  float filterDropdownWidth = panelWidth - 50;
  float filterX = (SCREENX - filterDropdownWidth) / 2;
  float filterY = 132;

  println("Mouse at: " + mouseX + ", " + mouseY);
  println("Filter area: " + filterX + " to " + (filterX + filterDropdownWidth) + ", " + filterY + " to " + (filterY + 30));

  if (mouseY >= filterY && mouseY <= filterY + 30) {
    if (mouseX >= filterX && mouseX <= filterX + filterDropdownWidth) {
      playButtonSound();
      println("TOGGLING FILTER DROPDOWN, was: " + filterDropdownOpen);
      filterDropdownOpen = !filterDropdownOpen;
      println("FILTER DROPDOWN now: " + filterDropdownOpen);
      divertedCancelledDropdownOpen = false;
      arrivalDropdownOpen = false;
      distanceDropdownOpen = false;
      arrivalDepartureDropdownOpen = false;

      redraw();
      return;
    }
  }

  if (filterDropdownOpen) {
    float dropdownContentX = filterX;
    float dropdownContentY = filterY + 40;
    float totalWidth = panelWidth - 50;
    float colSpacing = 20;
    float colWidth = (totalWidth - (colSpacing * 3)) / 4;
    float dropdownItemHeight = 30;
    float maxHeight = 300;

    float dateColX = dropdownContentX + colWidth + colSpacing;
    float distColX = dateColX + colWidth + colSpacing;
    float viewColX = distColX + colWidth + colSpacing;

    if (mouseY >= dropdownContentY && mouseY <= dropdownContentY + maxHeight) {
      float buttonWidth = 100;
      float buttonY = dropdownContentY + maxHeight - 40;
      float buttonX = dropdownContentX + totalWidth - buttonWidth - 20;

      if (mouseX >= buttonX && mouseX <= buttonX + buttonWidth &&
          mouseY >= buttonY && mouseY <= buttonY + 30) {
        playButtonSound();
        appliedDivertedCancelledIndex = selectedDivertedCancelledIndex;
        appliedArrivalIndex = selectedArrivalIndex;
        appliedDistanceIndex = selectedDistanceIndex;
        appliedArrivalDepartureIndex = selectedArrivalDepartureIndex;

        filterDropdownOpen = false;
        redraw();
        return;
      }

      buttonX = dropdownContentX + 20;

      if (mouseX >= buttonX && mouseX <= buttonX + buttonWidth &&
          mouseY >= buttonY && mouseY <= buttonY + 30) {
        playButtonSound();
        selectedDivertedCancelledIndex = 0;
        selectedArrivalIndex = 0;
        selectedDistanceIndex = 0;
        selectedArrivalDepartureIndex = 0;

        appliedDivertedCancelledIndex = 0;
        appliedArrivalIndex = 0;
        appliedDistanceIndex = 0;
        appliedArrivalDepartureIndex = 0;

        filterDropdownOpen = false;
        redraw();
        return;
      }

      if (mouseX >= dropdownContentX && mouseX <= dropdownContentX + colWidth) {
        if (mouseY >= dropdownContentY && mouseY <= dropdownContentY + dropdownItemHeight) {
        }
        else {
          int maxVisibleOptions = min(divertedCancelledOptions.length, 8);
          for (int i = 0; i < maxVisibleOptions; i++) {
            if (mouseY >= dropdownContentY + dropdownItemHeight * (i+1) &&
                mouseY <= dropdownContentY + dropdownItemHeight * (i+2)) {
              playButtonSound();
              selectedDivertedCancelledIndex = i;
              break;
            }
          }
        }
      }

      if (mouseX >= dateColX && mouseX <= dateColX + colWidth) {
        if (mouseY >= dropdownContentY && mouseY <= dropdownContentY + dropdownItemHeight) {
        }
        else {
          int maxVisibleOptions = min(arrivalOptions.length, 8);
          for (int i = 0; i < maxVisibleOptions; i++) {
            if (mouseY >= dropdownContentY + dropdownItemHeight * (i+1) &&
                mouseY <= dropdownContentY + dropdownItemHeight * (i+2)) {
              playButtonSound();
              selectedArrivalIndex = i;
              break;
            }
          }
        }
      }

      if (mouseX >= distColX && mouseX <= distColX + colWidth) {
        if (mouseY >= dropdownContentY && mouseY <= dropdownContentY + dropdownItemHeight) {
        }
        else {
          int maxVisibleOptions = min(distanceOptions.length, 8);
          for (int i = 0; i < maxVisibleOptions; i++) {
            if (mouseY >= dropdownContentY + dropdownItemHeight * (i+1) &&
                mouseY <= dropdownContentY + dropdownItemHeight * (i+2)) {
              playButtonSound();
              selectedDistanceIndex = i;
              break;
            }
          }
        }
      }

      if (mouseX >= viewColX && mouseX <= viewColX + colWidth) {
        if (mouseY >= dropdownContentY && mouseY <= dropdownContentY + dropdownItemHeight) {
        }
        else {
          int maxVisibleOptions = min(arrivalDepartureOptions.length, 8);
          for (int i = 0; i < maxVisibleOptions; i++) {
            if (mouseY >= dropdownContentY + dropdownItemHeight * (i+1) &&
                mouseY <= dropdownContentY + dropdownItemHeight * (i+2)) {
              playButtonSound();
              selectedArrivalDepartureIndex = i;
              break;
            }
          }
        }
      }
    } else {
      if (!(mouseY >= filterY && mouseY <= filterY + 30 &&
          mouseX >= filterX && mouseX <= filterX + filterDropdownWidth)) {
        filterDropdownOpen = false;
      }
    }
  }

  if (mouseY >= 190 && mouseY <= 230) {
    if (dist(mouseX, mouseY, 100, 210) <= 15) {
      playButtonSound();
      chartTypeIndex = (chartTypeIndex - 1 + chartTypes.length) % chartTypes.length;
      chartType = chartTypes[chartTypeIndex];
    }
    else if (dist(mouseX, mouseY, SCREENX - 100, 210) <= 15) {
      playButtonSound();
      chartTypeIndex = (chartTypeIndex + 1) % chartTypes.length;
      chartType = chartTypes[chartTypeIndex];
    }
  }

}

// Keyboard input
void keyPressed() {
  if (showWelcomeScreen) {
    showWelcomeScreen = false;
    currentScreen = 0;
  }
}

// Open lists are drawn last so they sit on top of everything
void drawOpenDropdowns() {
  if (currentScreen == 2) {
    if (filterDropdownOpen) {
      float panelWidth = SCREENX - 100;
      float filterDropdownWidth = panelWidth - 50;
      float filterX = (SCREENX - filterDropdownWidth) / 2;
      float filterY = 132;
      float dropdownContentX = filterX;
      float dropdownContentY = filterY + 40;
      float totalWidth = panelWidth - 50;
      float colSpacing = 20;
      float colWidth = (totalWidth - (colSpacing * 3)) / 4;
      float dropdownItemHeight = 30;
      float maxHeight = 300;

      fill(0, 50);
      noStroke();
      rect(dropdownContentX + 4, dropdownContentY + 4, totalWidth, maxHeight, 5);

      stroke(60);
      strokeWeight(1);
      fill(255, 245);
      rect(dropdownContentX, dropdownContentY, totalWidth, maxHeight, 5);

      float dateColX = dropdownContentX + colWidth + colSpacing;
      float distColX = dateColX + colWidth + colSpacing;
      float viewColX = distColX + colWidth + colSpacing;

      fill(headerColor);
      noStroke();
      rect(dropdownContentX, dropdownContentY, colWidth, dropdownItemHeight, 5, 5, 0, 0);
      rect(dateColX, dropdownContentY, colWidth, dropdownItemHeight, 5, 5, 0, 0);
      rect(distColX, dropdownContentY, colWidth, dropdownItemHeight, 5, 5, 0, 0);
      rect(viewColX, dropdownContentY, colWidth, dropdownItemHeight, 5, 5, 0, 0);

      fill(textColor);
      textAlign(CENTER, CENTER);
      textSize(14);
      text("Filter Type", dropdownContentX + colWidth/2, dropdownContentY + dropdownItemHeight/2);
      text("Date Range", dateColX + colWidth/2, dropdownContentY + dropdownItemHeight/2);
      text("Distance", distColX + colWidth/2, dropdownContentY + dropdownItemHeight/2);
      text("View", viewColX + colWidth/2, dropdownContentY + dropdownItemHeight/2);

      stroke(100);
      strokeWeight(2);
      line(dropdownContentX, dropdownContentY + dropdownItemHeight,
           dropdownContentX + totalWidth, dropdownContentY + dropdownItemHeight);

      strokeWeight(1);
      stroke(200);
      line(dateColX - colSpacing/2, dropdownContentY, dateColX - colSpacing/2, dropdownContentY + maxHeight);
      line(distColX - colSpacing/2, dropdownContentY, distColX - colSpacing/2, dropdownContentY + maxHeight);
      line(viewColX - colSpacing/2, dropdownContentY, viewColX - colSpacing/2, dropdownContentY + maxHeight);

      int maxTypeOptions = min(divertedCancelledOptions.length, 8);
      for (int i = 0; i < maxTypeOptions; i++) {
        float optionY = dropdownContentY + dropdownItemHeight * (i+1);
        boolean isHovered = mouseX >= dropdownContentX && mouseX <= dropdownContentX + colWidth &&
                            mouseY >= optionY && mouseY <= optionY + dropdownItemHeight;
        if (selectedDivertedCancelledIndex == i || isHovered) {
          fill(isHovered ? dropdownHoverColor : color(#0a1a2a), isHovered ? 180 : 120);
          noStroke();
          rect(dropdownContentX, optionY, colWidth, dropdownItemHeight);
        }
        fill(graphTextColor);
        textAlign(LEFT, CENTER);
        textSize(13);
        text(divertedCancelledOptions[i], dropdownContentX + 10, optionY + dropdownItemHeight/2);

        if (i < maxTypeOptions - 1) {
          stroke(230);
          strokeWeight(1);
          line(dropdownContentX, optionY + dropdownItemHeight,
               dropdownContentX + colWidth, optionY + dropdownItemHeight);
        }
      }

      int maxDateOptions = min(arrivalOptions.length, 8);
      for (int i = 0; i < maxDateOptions; i++) {
        float optionY = dropdownContentY + dropdownItemHeight * (i+1);
        boolean isHovered = mouseX >= dateColX && mouseX <= dateColX + colWidth &&
                            mouseY >= optionY && mouseY <= optionY + dropdownItemHeight;
        if (selectedArrivalIndex == i || isHovered) {
          fill(isHovered ? dropdownHoverColor : color(#0a1a2a), isHovered ? 180 : 120);
          noStroke();
          rect(dateColX, optionY, colWidth, dropdownItemHeight);
        }

        fill(graphTextColor);
        textAlign(LEFT, CENTER);
        textSize(13);
        text(arrivalOptions[i], dateColX + 10, optionY + dropdownItemHeight/2);

        if (i < maxDateOptions - 1) {
          stroke(230);
          strokeWeight(1);
          line(dateColX, optionY + dropdownItemHeight,
               dateColX + colWidth, optionY + dropdownItemHeight);
        }
      }

      int maxDistOptions = min(distanceOptions.length, 8);
      for (int i = 0; i < maxDistOptions; i++) {
        float optionY = dropdownContentY + dropdownItemHeight * (i+1);
        boolean isHovered = mouseX >= distColX && mouseX <= distColX + colWidth &&
                            mouseY >= optionY && mouseY <= optionY + dropdownItemHeight;
        if (selectedDistanceIndex == i || isHovered) {
          fill(isHovered ? dropdownHoverColor : color(#0a1a2a), isHovered ? 180 : 120);
          noStroke();
          rect(distColX, optionY, colWidth, dropdownItemHeight);
        }

        fill(graphTextColor);
        textAlign(LEFT, CENTER);
        textSize(13);
        text(distanceOptions[i], distColX + 10, optionY + dropdownItemHeight/2);

        if (i < maxDistOptions - 1) {
          stroke(230);
          strokeWeight(1);
          line(distColX, optionY + dropdownItemHeight,
               distColX + colWidth, optionY + dropdownItemHeight);
        }
      }

      int maxViewOptions = min(arrivalDepartureOptions.length, 8);
      for (int i = 0; i < maxViewOptions; i++) {
        float optionY = dropdownContentY + dropdownItemHeight * (i+1);
        boolean isHovered = mouseX >= viewColX && mouseX <= viewColX + colWidth &&
                            mouseY >= optionY && mouseY <= optionY + dropdownItemHeight;
        if (selectedArrivalDepartureIndex == i || isHovered) {
          fill(isHovered ? dropdownHoverColor : color(#0a1a2a), isHovered ? 180 : 120);
          noStroke();
          rect(viewColX, optionY, colWidth, dropdownItemHeight);
        }

        fill(graphTextColor);
        textAlign(LEFT, CENTER);
        textSize(13);
        text(arrivalDepartureOptions[i], viewColX + 10, optionY + dropdownItemHeight/2);

        if (i < maxViewOptions - 1) {
          stroke(230);
          strokeWeight(1);
          line(viewColX, optionY + dropdownItemHeight,
               viewColX + colWidth, optionY + dropdownItemHeight);
        }
      }

      stroke(100);
      strokeWeight(2);
      line(dropdownContentX, dropdownContentY + maxHeight - 50,
           dropdownContentX + totalWidth, dropdownContentY + maxHeight - 50);

      float buttonY = dropdownContentY + maxHeight - 40;
      float buttonWidth = 100;
      float buttonHeight = 30;

      stroke(60);
      strokeWeight(1);
      fill(headerColor);
      rect(dropdownContentX + totalWidth - buttonWidth - 20, buttonY, buttonWidth, buttonHeight, 5);

      if (mouseX >= dropdownContentX + totalWidth - buttonWidth - 20 &&
          mouseX <= dropdownContentX + totalWidth - 20 &&
          mouseY >= buttonY && mouseY <= buttonY + buttonHeight) {
        fill(navHoverColor);
        noStroke();
        rect(dropdownContentX + totalWidth - buttonWidth - 19, buttonY + 1, buttonWidth - 2, buttonHeight - 2, 4);
      }

      fill(textColor);
      textAlign(CENTER, CENTER);
      textSize(14);
      text("Apply", dropdownContentX + totalWidth - buttonWidth/2 - 20, buttonY + buttonHeight/2);

      stroke(60);
      strokeWeight(1);
      fill(navBarColor);
      rect(dropdownContentX + 20, buttonY, buttonWidth, buttonHeight, 5);

      if (mouseX >= dropdownContentX + 20 &&
          mouseX <= dropdownContentX + 20 + buttonWidth &&
          mouseY >= buttonY && mouseY <= buttonY + buttonHeight) {
        fill(navHoverColor);
        noStroke();
        rect(dropdownContentX + 21, buttonY + 1, buttonWidth - 2, buttonHeight - 2, 4);
      }

      fill(textColor);
      textAlign(CENTER, CENTER);
      textSize(14);
      text("Reset", dropdownContentX + 20 + buttonWidth/2, buttonY + buttonHeight/2);
    }
  }
}

// The short flash after a button is clicked
void drawButtonClickEffect() {
  pushStyle();
  noFill();
  stroke(#d4af37);
  strokeWeight(3);
  float size = map(CLICK_EFFECT_DURATION - clickEffectTimer, 0, CLICK_EFFECT_DURATION, 10, 30);
  ellipse(clickEffectX, clickEffectY, size, size);
  popStyle();
}
