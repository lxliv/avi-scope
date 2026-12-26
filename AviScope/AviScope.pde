//Lalith
// Constants
import java.io.File;
import java.util.Collections;
import java.util.Comparator;
import processing.sound.*; // Import the sound library

final int FRAME_RATE = 15;

// Variables
PP2025 pp;
String csvPath;
String currentBox = "";
SoundFile buttonSound; // Sound file for button click
SoundFile themeSong; // Sound file for the theme song
SoundFile planeFlySound; // Sound file for plane fly effect when clicking the logo

// Button click visual feedback
boolean showButtonClickEffect = false;
float clickEffectX = 0;
float clickEffectY = 0;
int clickEffectTimer = 0;
final int CLICK_EFFECT_DURATION = 5; // Frames to show the effect

// UI State
boolean dropdownOpen = false;
String destinationText = "";
String arrivalText = "";
String distanceText = "";

// Screen state
int currentScreen = 0; // 0 = Home, 1 = Map, 2 = Stats

// Dropdown options (will be populated from CSV)
String[] distanceOptions;
String[] arrivalOptions;
String[] divertedCancelledOptions = {
  "N/A",
  "Cancelled",
  "Diverted"
};

// Selected indices
int selectedDistanceIndex = 0;
int selectedArrivalIndex = 0;
int selectedDivertedCancelledIndex = 0;

// Applied filter indices (used for actual graph display)
int appliedDistanceIndex = 0;
int appliedArrivalIndex = 0;
int appliedDivertedCancelledIndex = 0;
int appliedArrivalDepartureIndex = 0;

// Dropdown states
boolean distanceDropdownOpen = false;
boolean arrivalDropdownOpen = false;
boolean divertedCancelledDropdownOpen = false;

// Missing variable declaration for filterDivertedCancelled
int filterDivertedCancelled = 0; // 0 = N/A, 1 = Only Diverted/Cancelled, 2 = Exclude Diverted/Cancelled

// Chart type
String chartType = "Bar Chart";  // Default chart type
String[] chartTypes = {"Bar Chart", "Line Chart", "Pie Chart", "Scatter Plot", "Histogram"};
int chartTypeIndex = 0;

// New variables for arrival/departure filter
String[] arrivalDepartureOptions = {"N/A", "Arrivals", "Departures"};
int selectedArrivalDepartureIndex = 0;
boolean arrivalDepartureDropdownOpen = false;

// New variables for airport filter
String filterType = "N/A";
String dateRange = "N/A";
String airportFilter = "Origin"; // Default to Origin
String[] filterOptions = {"N/A", "Cancelled", "Diverted"};
String[] dateRanges;
String[] airportOptions = {"Origin", "Destination"};

// Global variables
SupElement elements = new SupElement();

// Colors for consistent UI
color bgColor = #000000;              // Black background
color navBarColor = #0a1a2a;          // Dark blue for navigation bar
color navHoverColor = #12283d;        // Slightly lighter dark blue for hover
color panelBgColor = #ffffff;         // Keep panels white
color headerColor = #0a1a2a;          // Header color - dark blue
color headerEndColor = #091625;       // Header gradient end color - darker blue
color dropdownHoverColor = #e6e6e6;   // Light gray hover color for dropdowns
color goButtonColor = #bf9b30;        // Gold button color
color goButtonHoverColor = #d4af37;   // Slightly lighter gold for hover states
color barStartColor = #0a1a2a;        // Start color for bar gradients - dark blue
color barEndColor = #000000;          // End color for bar gradients (matching background)
color gridLineColor = #e0e0e0;        // Light gray for grid lines
color axisColor = #707070;            // Medium gray for axes
color textColor = #ffffff;            // White text for dark backgrounds
color lightTextColor = #cccccc;       // Light gray text for subtle elements
color graphTextColor = #000000;       // Black text for graphs and welcome page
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

// Store airport coordinates for major US airports
HashMap<String, float[]> airportCoordinates;

// New filter system variable
boolean filterDropdownOpen = false;

// The variable showWelcomeScreen is already defined in HomeScreen.pde

void settings() {
  size(SCREENX, SCREENY);
}

void setup() {
  frameRate(FRAME_RATE);
  
  // Initialize PP2025 and load data
  pp = new PP2025();
  csvPath = sketchPath() + "/flights2k.csv";
  pp.loadFlights(csvPath);
  
  // Initialize the sound files
  buttonSound = new SoundFile(this, "Sounddata/ButtonSoundEffect.mp3");
  themeSong = new SoundFile(this, "Sounddata/ThemeSong.mp3");
  planeFlySound = new SoundFile(this, "Sounddata/PlaneFly.mp3");
  
  // Reduce volume of sound files for a more pleasant experience
  themeSong.amp(0.1); // Set theme song to 10% volume (reduced from 30%)
  planeFlySound.amp(0.4); // Set plane fly sound to 40% volume
  buttonSound.amp(0.5); // Set button sound to 50% volume
  
  // Initialize dropdowns with data from PP2025
  distanceOptions = pp.getUniqueDistanceRanges();
  arrivalOptions = pp.getUniqueDateRanges();
  dateRanges = arrivalOptions;  // These are the same thing
  airportOptions = pp.getAirportFilterOptions();
  
  // Set default values
  filterType = filterOptions[0];
  dateRange = dateRanges[0];
  airportFilter = airportOptions[0];
  
  // Initialize applied filter indices to match selected indices
  appliedDistanceIndex = selectedDistanceIndex;
  appliedArrivalIndex = selectedArrivalIndex;
  appliedDivertedCancelledIndex = selectedDivertedCancelledIndex;
  appliedArrivalDepartureIndex = selectedArrivalDepartureIndex;
  
  // Create UI elements
  createDropdowns();
  
  // Initialize airport coordinates for the map
  initializeAirportCoordinates();
  
  
  // Initialize the welcome screen
  setupHomeScreen();
}

void draw() {
  background(bgColor);

  // Check if we need to show the welcome screen
  if (showWelcomeScreen) {
    drawWelcomeScreen();
    return; // Skip the rest of the draw method
  }

  // Top Navigation Bar with improved styling
  fill(navBarColor);
  noStroke();
  rect(0, 0, SCREENX, 50);
  
  // Add FlightData title in top left corner
  fill(textColor);
  textSize(16);
  textAlign(LEFT, CENTER);
  text("", 15, 25);
  
  // Navigation Buttons
  drawNavButton("HOME", SCREENX / 6, 0);
  drawNavButton("MAP", SCREENX / 2, 0);
  drawNavButton("STATS", SCREENX * 5 / 6, 0);

  // Draw content based on current screen
  switch (currentScreen) {
    case 0: // Home Screen
      displayHomeScreen();
      break;
    case 1: // Map Screen
      displayMapScreen();
      break;
    case 2: // Stats Screen
      displayStatsScreen();
      break;
  }
  
  // IMPORTANT: Check and draw the filter dropdown separately to ensure it works
  if (currentScreen == 2 && filterDropdownOpen) {
    // Semi-transparent overlay for dropdown
    fill(0, 30); // Increased opacity for better visibility
    noStroke();
    rect(0, 0, SCREENX, SCREENY);
    
    // Draw the filter dropdown
    drawOpenDropdowns();
  }
  // Draw other dropdowns at the very end to ensure they're always on top
  else if (currentScreen == 2) {
    if (divertedCancelledDropdownOpen || arrivalDropdownOpen || distanceDropdownOpen || arrivalDepartureDropdownOpen) {
      // Semi-transparent bit
      fill(0, 30); // Increased opacity for better visibility  
      noStroke();
      rect(0, 0, SCREENX, SCREENY); // Cover the entire canvas
      
      // Draw the appropriate dropdown
      drawOpenDropdowns();
    }
  }
  
  // Draw button click effect if active
  if (showButtonClickEffect && clickEffectTimer > 0) {
    drawButtonClickEffect();
    clickEffectTimer--;
    if (clickEffectTimer <= 0) {
      showButtonClickEffect = false;
    }
  }
}

// Draw navigation button with hover effect
void drawNavButton(String label, float xPos, float yPos) {
  float buttonWidth = 130;
  float buttonHeight = 50;
  
  // Check if mouse is over the button
  boolean isHovered = mouseX >= xPos - buttonWidth / 2 && 
                      mouseX <= xPos + buttonWidth / 2 && 
                      mouseY >= yPos && 
                      mouseY <= yPos + buttonHeight;
  
  // Check if this is the active button
  boolean isActive = (label.equals("HOME") && currentScreen == 0) ||
                     (label.equals("MAP") && currentScreen == 1) ||
                     (label.equals("STATS") && currentScreen == 2);
  
  // Draw button background with gradient effect
  pushMatrix();
  pushStyle();
  
  // Draw a subtle shadow for 3D effect
  noStroke();
  fill(0, 30);
  rect(xPos - buttonWidth/2 + 2, yPos + 2, buttonWidth, buttonHeight);
  
  // Create gradient background
  if (isActive) {
    // Gradient for active button (blue to gold)
    for (int i = 0; i < buttonHeight; i++) {
      float inter = map(i, 0, buttonHeight, 0, 1);
      color c = lerpColor(navBarColor, color(#bf9b30), inter * 0.7);
      fill(c);
      rect(xPos - buttonWidth/2, yPos + i, buttonWidth, 1, i == 0 ? 5 : 0, i == 0 ? 5 : 0, i == buttonHeight-1 ? 5 : 0, i == buttonHeight-1 ? 5 : 0);
    }
  } else if (isHovered) {
    // Gradient for hovered button (slightly lighter)
    for (int i = 0; i < buttonHeight; i++) {
      float inter = map(i, 0, buttonHeight, 0, 1);
      color c = lerpColor(navHoverColor, color(#091625), inter);
      fill(c);
      rect(xPos - buttonWidth/2, yPos + i, buttonWidth, 1, i == 0 ? 5 : 0, i == 0 ? 5 : 0, i == buttonHeight-1 ? 5 : 0, i == buttonHeight-1 ? 5 : 0);
    }
  } else {
    // Gradient for normal button
    for (int i = 0; i < buttonHeight; i++) {
      float inter = map(i, 0, buttonHeight, 0, 1);
      color c = lerpColor(navBarColor, color(#091625), inter);
      fill(c);
      rect(xPos - buttonWidth/2, yPos + i, buttonWidth, 1, i == 0 ? 5 : 0, i == 0 ? 5 : 0, i == buttonHeight-1 ? 5 : 0, i == buttonHeight-1 ? 5 : 0);
    }
  }
  
  // Add subtle border
  if (isActive) {
    stroke(#d4af37, 220);
    strokeWeight(2);
    noFill();
    rect(xPos - buttonWidth/2, yPos, buttonWidth, buttonHeight, 5);
    
    // Add a highlight indicator at bottom of active button
    fill(#d4af37);
    noStroke();
    rect(xPos - buttonWidth/4, yPos + buttonHeight - 3, buttonWidth/2, 3, 2);
  } else if (isHovered) {
    stroke(#0a1a2a, 100);
    strokeWeight(1);
    noFill();
    rect(xPos - buttonWidth/2, yPos, buttonWidth, buttonHeight, 5);
  }
  
  // Draw icon based on label
  fill(isActive ? #d4af37 : textColor);
  textAlign(CENTER, CENTER);
  
  // Draw icon
  noStroke();
  if (label.equals("HOME")) {
    // House icon
    beginShape();
    vertex(xPos - 8, yPos + 25);
    vertex(xPos - 8, yPos + 18);
    vertex(xPos, yPos + 12);
    vertex(xPos + 8, yPos + 18);
    vertex(xPos + 8, yPos + 25);
    endShape(CLOSE);
    
    // Roof
    beginShape();
    vertex(xPos - 10, yPos + 19);
    vertex(xPos, yPos + 10);
    vertex(xPos + 10, yPos + 19);
    endShape(CLOSE);
  } else if (label.equals("MAP")) {
    // Map icon
    ellipse(xPos, yPos + 18, 16, 16);
    fill(isActive ? color(#0a1a2a) : color(#0a1a2a));
    ellipse(xPos, yPos + 18, 10, 10);
    fill(isActive ? #d4af37 : textColor);
    ellipse(xPos, yPos + 18, 3, 3);
  } else if (label.equals("STATS")) {
    // Stats icon
    rect(xPos - 9, yPos + 22, 4, 6);
    rect(xPos - 2, yPos + 16, 4, 12);
    rect(xPos + 5, yPos + 12, 4, 16);
  }
  
  // Draw button text
  textSize(15);
  fill(isActive ? #ffffff : textColor);
  text(label, xPos, yPos + buttonHeight/2 + 8);
  
  popStyle();
  popMatrix();
}

void displayHomeScreen() {
  // Create a clean panel for the welcome message
  drawPanelWithShadow(50, 70, SCREENX - 100, SCREENY - 120);
  
  // Calculate panel dimensions for better centering
  float panelHeight = SCREENY - 190; // Panel height (SCREENY - 120 - 70)
  
  // Calculate total content height to properly center everything
  int lineHeight = 26;
  int totalLines = 12; // Number of lines in the welcome message
  float totalContentHeight = 24 + 10 + (lineHeight * totalLines); // Title height + gap + message lines
  
  // Calculate starting Y position to center content vertically in the panel
  float startY = 70 + (panelHeight - totalContentHeight) / 2;
  
  // Set consistent text properties
  fill(graphTextColor); // Use black text on white panel background
  
  // Draw title with proper spacing and no emojis - positioned lower
  textAlign(CENTER, TOP);
  textSize(24);
  text("Welcome to Project G-30: Flight Data Analytics", SCREENX/2, startY);
  
  // Set up for the message body
  textSize(25);
  
  // Simple multi-line welcome message with no special characters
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
  
  // Draw each line centered with consistent spacing - start lower in the panel
  float yPos = startY + 40; // Gap between title and first line
  
  for (String line : welcomeLines) {
    text(line, SCREENX/2, yPos);
    yPos += lineHeight;
  }
}

void displayMapScreen() {
  // Set background for map panel with rounded corners and shadow
  drawPanelWithShadow(50, 70, SCREENX - 100, SCREENY - 120);
  
  // Title bar with gradient
  drawGradientRect(50, 70, SCREENX - 100, 50, headerColor, headerEndColor, true);
  
  // Title for the map view
  fill(textColor);
  textSize(20);
  textAlign(CENTER, CENTER);
  text("Flight Route Map", SCREENX / 2, 95);
  
  // Main map area - expanded to fill the space where filters were
  drawPanelWithShadow(50, 120, SCREENX - 100, SCREENY - 190);
  
  // Draw the map with all flights (no filters)
  drawFlightMap(55, 125, SCREENX - 110, SCREENY - 200, "N/A", "N/A", "N/A", "N/A");
}

void displayStatsScreen() {
  // Set background for stats panel with rounded corners and shadow
  drawPanelWithShadow(50, 70, SCREENX - 100, SCREENY - 120);
  
  // Title bar with gradient
  drawGradientRect(50, 70, SCREENX - 100, 50, headerColor, headerEndColor, true);

  //Lalith + Alex
  // Create an improved filter bar with precise spacing
  float panelWidth = SCREENX - 100;
  float filterBarHeight = 60;
  float dropdownHeight = 30;
  
  // Draw filter section background with updated colors
  fill(#0a1a2a); // Dark blue for filter bar
  noStroke();
  rect(50, 120, panelWidth, filterBarHeight, 0, 0, 5, 5);
  
  // Single filter dropdown that spans the entire width (removed GO button space)
  float filterDropdownWidth = panelWidth - 50; // Increased width since GO button is removed
  float filterX = (SCREENX - filterDropdownWidth) / 2; // Center the filter dropdown
  float filterY = 132;
  
  // Label for filter
  fill(255);
  textSize(15);
  textAlign(LEFT, BOTTOM);
  text("Filter...", filterX, 128);
  
  // Draw single filter dropdown with dropdown indicator
  stroke(80); // Darker stroke to match new theme
  strokeWeight(1);
  fill(255); // Keep dropdown background white for contrast
  rect(filterX, filterY, filterDropdownWidth, 30, 4);
  
  // Subtle gradient on hover
  if (mouseX >= filterX && mouseX <= filterX + filterDropdownWidth && mouseY >= filterY && mouseY <= filterY + 30) {
    fill(240);
    noStroke();
    rect(filterX + 1, filterY + 1, filterDropdownWidth - 2, 28, 3);
    
    // Add dot indicator for hover using updated colors
    fill(#d4af37);
    noStroke();
    ellipse(filterX + 5, filterY + 15, 6, 6);
  }
  
  // Show current filter selections in the filter bar
  fill(graphTextColor); // Dark blue text for white dropdown background
  textSize(14);
  textAlign(LEFT, CENTER);
  
  // Construct the filter display text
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
  
  // If no filters are selected, show placeholder
  if (filterDisplay.isEmpty()) {
    filterDisplay = "Filter...";
  }
  
  // Truncate if too long
  if (textWidth(filterDisplay) > filterDropdownWidth - 50) {
    int chars = 0;
    while (chars < filterDisplay.length() && textWidth(filterDisplay.substring(0, chars) + "...") < filterDropdownWidth - 50) {
      chars++;
    }
    filterDisplay = filterDisplay.substring(0, chars > 0 ? chars - 1 : 0) + "...";
  }
  
  text(filterDisplay, filterX + 10, filterY + 15);
  
  // Dropdown arrow
  fill(#d4af37);
  noStroke();
  beginShape();
  vertex(filterX + filterDropdownWidth - 20, filterY + 12);
  vertex(filterX + filterDropdownWidth - 10, filterY + 12);
  vertex(filterX + filterDropdownWidth - 15, filterY + 18);
  endShape(CLOSE);
  
  // Removed GO button

  // Chart type selector bar with gradient
  drawGradientRect(50, 190, SCREENX - 100, 40, color(#0a1a2a), color(#091625), true);
  
  // Chart type label and arrows
  fill(textColor);
  textSize(18);
  textAlign(CENTER, CENTER);
  text(chartType, SCREENX/2, 210);
  
  // Draw arrows with proper spacing
  drawArrow(100, 210, "<");
  drawArrow(SCREENX - 100, 210, ">");
  
  // Main graph area with fixed position and size
  drawPanelWithShadow(50, 240, SCREENX - 100, SCREENY - 290);
  
  // Get and draw graph data
  String filterType = divertedCancelledOptions[selectedDivertedCancelledIndex];
  String dateRange = arrivalOptions[selectedArrivalIndex];
  String distanceRange = distanceOptions[selectedDistanceIndex];
  String viewType = arrivalDepartureOptions[selectedArrivalDepartureIndex];
  
  // Debug output to console
  println("Drawing graph with view type: " + viewType);
  
  // Reset coordinate system and drawing settings for consistent drawing
  pushMatrix();
  pushStyle();
  
  int[] graphData = pp.getDistributionData(filterType, dateRange, distanceRange);
  drawGraph(graphData, 50, 240, SCREENX - 100, SCREENY - 290, chartType);
  
  popStyle();
  popMatrix();
}

//Gian+ Mohammed Hussain
// Helper function to draw a panel with shadow
void drawPanelWithShadow(float x, float y, float w, float h) {
  // Draw shadow
  noStroke();
  fill(0, 60); // Slightly darker shadow for better contrast with dark background
  rect(x + 4, y + 4, w, h, 5);
  
  // Draw main panel - keep white for better contrast with new dark theme
  fill(panelBgColor);
  stroke(60);
  strokeWeight(1);
  rect(x, y, w, h, 5);
  noStroke();
}

// Helper function to draw custom gradient rectangle with optional rounded corners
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

// Helper function to draw improved dropdowns
void drawDropdown(float x, float y, float width, String[] options, int selectedIndex, boolean isOpen) {
  // Dropdown container
  stroke(80);
  strokeWeight(1);
  fill(255);
  rect(x, y, width, 30, 4);
  
  // Subtle gradient on hover
  if (mouseX >= x && mouseX <= x + width && mouseY >= y && mouseY <= y + 30) {
    fill(240);
    noStroke();
    rect(x + 1, y + 1, width - 2, 28, 3);
    
    // Add indicator for hover
    fill(navBarColor);
    noStroke();
    ellipse(x + 5, y + 15, 6, 6);
  }
  
  // Selected text
  fill(graphTextColor); // Black text for white dropdown background
  textSize(14);
  textAlign(LEFT, CENTER);
  
  // Truncate long text with better algorithm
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
  
  // Dropdown arrow with improved style
  fill(navBarColor);
  noStroke();
  beginShape();
  vertex(x + width - 20, y + 12);
  vertex(x + width - 10, y + 12);
  vertex(x + width - 15, y + 20);
  endShape(CLOSE);
}

void drawGraph(int[] data, float x, float y, float w, float h, String type) {
    // Graph area setup with margins
    float margin = 70;
    float graphX = x + margin;
    float graphY = y + margin;
    float graphW = w - 2*margin;
    float graphH = h - 2*margin;
    
    // Get data based on applied filters (not selected filters)
    String filterType = divertedCancelledOptions[appliedDivertedCancelledIndex];
    String dateRange = arrivalOptions[appliedArrivalIndex];
    String distanceRange = distanceOptions[appliedDistanceIndex];
    String viewType = arrivalDepartureOptions[appliedArrivalDepartureIndex];
    
    // Print debug info to console to verify filters are being applied
    println("Current applied filters - Type: " + filterType + ", Date: " + dateRange + 
            ", Distance: " + distanceRange + ", View: " + viewType);
    
    // Get airport-based data for the visualization
    ArrayList<PP2025.AirportDistanceData> airportData = pp.getAirportData(filterType, dateRange, distanceRange, viewType);
    
    // Draw the airport-based graph with distances on Y-axis
    drawAirportDistanceGraph(airportData, graphX, graphY, graphW, graphH, type);
}

void drawAirportDistanceGraph(ArrayList<PP2025.AirportDistanceData> data, float graphX, float graphY, float graphW, float graphH, String type) {
    // Make sure we're starting with a clean panel for all chart types
    fill(255); // Keep white background for graphs for better readability
    noStroke();
    rect(graphX, graphY, graphW, graphH, 5);
    
    // Find the maximum distance for scaling
    int maxDistance = 0;
    for (PP2025.AirportDistanceData airport : data) {
        if (airport.distance > maxDistance) {
            maxDistance = airport.distance;
        }
    }
    
    // Round up max value to nearest appropriate number for clean axis labels
    if (maxDistance > 0) {
        int magnitude = 1;
        while (maxDistance > 10) {
            maxDistance /= 10;
            magnitude *= 10;
        }
        maxDistance = (int)(Math.ceil(maxDistance * 1.1) * magnitude); // Add 10% padding
    }
    
    // Ensure we have a reasonable minimum value if data is very small or empty
    maxDistance = max(maxDistance, 100);
    
    // Use consistent margins for all chart types
    float leftMargin = 120;
    float rightMargin = 20;
    float topMargin = 50;
    float bottomMargin = 70;
    
    // Adjust graph area with optimized margins
    float chartX = graphX + leftMargin;
    float chartY = graphY + topMargin;
    float chartW = graphW - (leftMargin + rightMargin);
    float chartH = graphH - (topMargin + bottomMargin);
    
    // Create cleaner title and subtitle at top of graph
    // Move title position up for better spacing
    float titleY = graphY - 20;
    fill(graphTextColor); // Dark blue text for white graph background
    textAlign(CENTER, TOP);
    textSize(20); // Slightly larger title
    String viewType = arrivalDepartureOptions[selectedArrivalDepartureIndex];
    String title = "Flight Distances by Airport";
    if (!viewType.equals("N/A")) {
        title += " (" + viewType + ")";
    }
    
    // Improve subtitle formatting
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
    
    // Draw title directly centered
    fill(graphTextColor); // Dark blue text for white graph background
    text(title, graphX + graphW/2, titleY);
    
    // Draw subtitle
    if (subtitle.length() > 0) {
        textSize(13);
        fill(graphTextColor); // Dark blue text for subtitle on white background
        text(subtitle, graphX + graphW/2, titleY + 25);
    }
    
    // Check if there's actual data to draw
    if (data.size() == 0) {
        // No data available, display a message but keep the chart visible
        fill(graphTextColor); // Dark blue text for white graph background
        textAlign(CENTER, CENTER);
        textSize(16);
        text("No matching flights found with the selected criteria", chartX + chartW/2, chartY + chartH/2);
        return;
    }
    
    // Sort data by distance for better presentation and to prevent strange label ordering
    Collections.sort(data, new Comparator<PP2025.AirportDistanceData>() {
        public int compare(PP2025.AirportDistanceData a, PP2025.AirportDistanceData b) {
            return b.distance - a.distance; // Sort in descending order
        }
    });
    
    // Limit to top 10 airports to avoid overcrowding
    if (data.size() > 10 && !type.equals("Histogram") && !type.equals("Scatter Plot")) {
        data = new ArrayList<PP2025.AirportDistanceData>(data.subList(0, 10));
    }
    
    // For scatter plot, allow more points but still cap if extremely large
    if (type.equals("Scatter Plot") && data.size() > 30) {
        data = new ArrayList<PP2025.AirportDistanceData>(data.subList(0, 30));
    }
    
    // Calculate point positions based on data
    float scale = chartH / (maxDistance > 0 ? maxDistance : 1);
    
    // Properly center the chart elements across the available space
    float totalBarsWidth = chartW * 0.9; // Use 90% of chart width for better margins
    float pointSpacing = totalBarsWidth / (data.size() > 1 ? (data.size() - 1) : 1);
    float startX = chartX + (chartW - totalBarsWidth) / 2; // Center the bars in the chart
    
    if (type.equals("Histogram")) {
        // Draw a solid white background for the entire chart section first
        fill(255);
        noStroke();
        rectMode(CORNER);
        rect(graphX, titleY - 30, graphW, graphH + 100);
        
        // Override the title for histogram - properly aligned
        fill(graphTextColor);
        textAlign(CENTER, TOP);
        textSize(20);
        
        // Draw the title with proper positioning
        text("Flight Distance Distribution", graphX + graphW/2, titleY);
        
        // Add explanatory subtitle
        textSize(13);
        fill(graphTextColor);
        text("Shows frequency of flights across distance ranges", graphX + graphW/2, titleY + 25);
        
        // Draw a clean white background for the chart area
        fill(255);
        noStroke();
        rect(chartX, chartY, chartW, chartH);
        
        // Draw axes and grid
        drawAxesAndGrid(chartX, chartY, chartW, chartH, maxDistance);
        
        // Create bins for the histogram
        int numBins = 10; // Number of bins for histogram
        int binSize = maxDistance / numBins;
        int[] bins = new int[numBins]; // Count for each bin
        
        // Count the occurrences in each bin
        for (PP2025.AirportDistanceData airport : data) {
            int binIndex = min(numBins - 1, (int)floor(airport.distance / binSize));
            bins[binIndex]++;
        }
        
        // Find maximum bin count for scaling
        int maxBinCount = 0;
        for (int count : bins) {
            maxBinCount = max(maxBinCount, count);
        }
        maxBinCount = max(maxBinCount, 1); // Avoid division by zero
        
        // Define the exact drawing area for bars - strictly inside axes
        float actualChartX = chartX + 50; // Substantial buffer from Y-axis
        float actualChartWidth = chartW - 70; // Buffer on both sides
        float actualChartY = chartY;
        float actualChartHeight = chartH - 5; // Small buffer from X-axis
        
        // Calculate bar size
        float barWidth = actualChartWidth / numBins;
        
        // Use clipping to strictly enforce bounds
        pushMatrix();
        // Create a clip region exactly matching the chart area
        clip(actualChartX, actualChartY, actualChartWidth, actualChartHeight);
        
        // Draw the histogram bars
        for (int i = 0; i < numBins; i++) {
            // Calculate bar height proportional to bin count
            float barHeight = (bins[i] / (float)maxBinCount) * actualChartHeight * 0.9; // 90% of height
            
            // Position bars precisely
            float barX = actualChartX + (i * barWidth);
            float barY = chartY + chartH - barHeight;
            
            // Check if mouse is hovering over this bar
            boolean isHovered = isMouseOverRect(barX, barY, barWidth - 1, barHeight);
            
            // Draw solid bar
            noStroke();
            beginShape();
            // Add gradient to the bars
            for (float j = 0; j < barHeight; j++) {
                float inter = map(j, 0, barHeight > 0 ? barHeight : 1, 0, 1);
                color c = lerpColor(barStartColor, barEndColor, inter);
                if (isHovered) {
                    c = lerpColor(c, color(#bf9b30), 0.3); // Gold highlight on hover
                }
                fill(c);
                rect(barX, barY + j, barWidth - 1, 1);
            }
            endShape();
            
            // If hovered, show tooltip with bin information
            if (isHovered) {
                int binStart = i * binSize;
                int binEnd = (i + 1) * binSize;
                String tooltipText = nfc(binStart) + "-" + nfc(binEnd) + " km: " + bins[i] + " flights";
                
                // Position tooltip higher above the bar to avoid overlaps
                float tooltipX = barX + barWidth/2;
                // Ensure tooltip is well above the bars and any labels
                float tooltipY = chartY + 20; // Fixed position at the top of the chart area
                
                // Draw tooltip
                float tooltipWidth = textWidth(tooltipText) + 20;
                float tooltipHeight = 25;
                
                // Semi-transparent background with better visibility
                noStroke();
                fill(0, 180); // Darker background with better opacity
                rectMode(CENTER);
                rect(tooltipX, tooltipY, tooltipWidth, tooltipHeight, 5);
                
                // Add a connecting line from tooltip to bar
                stroke(200);
                strokeWeight(0.8);
                line(tooltipX, tooltipY + tooltipHeight/2, barX + barWidth/2, barY);
                
                // Tooltip text
                fill(255);
                textAlign(CENTER, CENTER);
                textSize(12);
                text(tooltipText, tooltipX, tooltipY);
                
                // Reset drawing settings
                noStroke();
                rectMode(CORNER);
            }
            
            // Draw bin range label on x-axis (outside clipping region)
            int binStart = i * binSize;
            int binEnd = (i + 1) * binSize;
            String rangeLabel = nfc(binStart) + "-" + nfc(binEnd);
            
            // Draw tick mark for this bin
            stroke(axisColor);
            strokeWeight(1);
            line(barX + barWidth/2, chartY + chartH, barX + barWidth/2, chartY + chartH + 5);
            
            // Add count label if bin has data
            if (bins[i] > 0) {
                // Calculate a good position for the count
                float labelY = barY - 5;
                // If bars are very tall, position labels inside the bar
                if (barHeight > 40) {
                    labelY = barY + 20;
                }
                
                // Only draw if within chart height
                if (labelY >= chartY && labelY <= chartY + chartH - 20) {
                    String countLabel = str(bins[i]) + " flights";
                    fill(255);
                    textAlign(CENTER, BOTTOM);
                    textSize(11);
                    text(countLabel, barX + barWidth/2, labelY);
                }
            }
        }
        
        // Remove clipping
        noClip();
        popMatrix();
        
        // Draw x-axis labels (after removing clip region)
        for (int i = 0; i < numBins; i++) {
            int binStart = i * binSize;
            int binEnd = (i + 1) * binSize;
            String rangeLabel = nfc(binStart) + "-" + nfc(binEnd);
            
            float barX = actualChartX + (i * barWidth);
            
            // Draw tick mark for this bin
            stroke(axisColor);
            strokeWeight(1);
            line(barX + barWidth/2, chartY + chartH, barX + barWidth/2, chartY + chartH + 5);
            
            // Improve x-axis label visibility
            pushMatrix();
            translate(barX + barWidth/2, chartY + chartH + 15);
            rotate(PI/4); // Rotate labels for better fit
            textAlign(LEFT, CENTER);
            textSize(10);
            fill(graphTextColor); // Use dark text color for better visibility
            text(rangeLabel, 0, 0);
            popMatrix();
        }
        
        // Draw the x-axis line with darker color and thicker stroke
        stroke(axisColor);
        strokeWeight(2);
        line(chartX, chartY + chartH, chartX + chartW, chartY + chartH);  // X axis
        
        // Draw Y-axis title (frequency)
        pushMatrix();
        translate(chartX - 90, chartY + chartH/2);
        rotate(-HALF_PI);
        textAlign(CENTER, CENTER);
        textSize(14);
        fill(textColor);
        text("Number of Flights", 0, 0);
        popMatrix();
        
        // X-axis title
        textAlign(CENTER, CENTER);
        textSize(14);
        fill(textColor);
        // Move the x-axis title lower to ensure it's visible below the rotated labels
        text("Distance Ranges (km)", chartX + chartW/2, chartY + chartH + 80);
    } else if (type.equals("Pie Chart")) {
        // For pie chart, we don't need the axes and grid
        float pieX = graphX + graphW/2;
        float pieY = graphY + graphH/2;
        float pieRadius = min(chartW, chartH) * 0.35; // Make pie slightly smaller
        
        // Draw clear white background first to ensure visibility
        fill(255);
        noStroke();
        rect(graphX, graphY, graphW, graphH, 5);
        
        // Calculate total distance for percentage calculations
        float totalDistance = 0;
        for (PP2025.AirportDistanceData airport : data) {
            totalDistance += airport.distance;
        }
        
        // Safety check - if no data or total distance is zero
        if (data.size() == 0 || totalDistance == 0) {
            // Display a message instead of trying to draw an empty pie chart
            fill(graphTextColor);
            textAlign(CENTER, CENTER);
            textSize(16);
            text("No matching flights found with the selected criteria", pieX, pieY);
            return;
        }
        
        // Draw pie slices with hover effects
        float startAngle = -HALF_PI; // Start at 12 o'clock position
        for (int i = 0; i < data.size(); i++) {
            PP2025.AirportDistanceData airport = data.get(i);
            float sliceAngle = (airport.distance / totalDistance) * TWO_PI;
            
            // Check if mouse is hovering over this slice
            boolean isHovered = isMouseOverPieSlice(pieX, pieY, pieRadius, startAngle, startAngle + sliceAngle);
            
            // Calculate slice colors with gradient
            color sliceColor = lerpColor(barStartColor, barEndColor, (float)i/data.size());
            
            // Highlight slice on hover
            if (isHovered) {
                sliceColor = lerpColor(sliceColor, color(#bf9b30), 0.3);
                // Make hovered slice slightly larger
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
            
            // Draw label line and text
            float midAngle = startAngle + sliceAngle/2;
            float labelDistance = pieRadius * 1.3; // Space labels better
            float labelX = pieX + cos(midAngle) * labelDistance;
            float labelY = pieY + sin(midAngle) * labelDistance;
            
            // Draw connecting line
            stroke(80); // Darker line for better visibility
            strokeWeight(1.2);
            line(pieX + cos(midAngle) * pieRadius,
                 pieY + sin(midAngle) * pieRadius,
                 labelX, labelY);
            
            // Draw label background
            String airportCode = getAirportCode(airport.airport);
            String percentText = nf((airport.distance/totalDistance) * 100, 0, 1) + "%";
            String labelText = airportCode + ": " + nfc(airport.distance) + "km (" + percentText + ")";
            
            float labelWidth = textWidth(labelText) + 16; // Added more padding
            float labelHeight = 24; // Increased height for better visibility
            
            noStroke();
            fill(255, 240); // Increased opacity for better visibility
            rectMode(CENTER);
            rect(labelX, labelY, labelWidth, labelHeight, 4);
            rectMode(CORNER);
            
            // Draw label text
            fill(0); // Black text for better contrast
            textAlign(CENTER, CENTER);
            textSize(12);
            text(labelText, labelX, labelY);
            
            startAngle += sliceAngle;
        }
        
        // Draw title at the top of the pie chart
        fill(graphTextColor);
        textAlign(CENTER, TOP);
        textSize(16);
        text("Flight Distances by Airport", pieX, graphY + 20);
    } else if (type.equals("Scatter Plot")) {
        // Draw white panel background to ensure clean display
        fill(255);
        noStroke();
        rect(graphX, graphY, graphW, graphH, 5);
        
        // Draw axes and grid lines first
        drawAxesAndGrid(chartX, chartY, chartW, chartH, maxDistance);
        
        // Calculate statistics for line of best fit
        float[] xValues = new float[data.size()];
        float[] yValues = new float[data.size()];
        float[] distances = new float[data.size()];
        
        // First pass - calculate positions
        for (int i = 0; i < data.size(); i++) {
            PP2025.AirportDistanceData airport = data.get(i);
            float xPos = startX + i * pointSpacing;
            float yPos = chartY + chartH - (airport.distance * scale);
            
            xValues[i] = xPos;
            yValues[i] = yPos;
            distances[i] = airport.distance;
            
            // Draw x-axis label - moved to separate loop after drawing points
        }
        
        // Calculate and draw line of best fit if we have enough data points
        if (data.size() >= 2) {
            // Use indices as x values for linear regression
            float[] indices = new float[data.size()];
            for (int i = 0; i < data.size(); i++) {
                indices[i] = i;
            }
            
            // Calculate linear regression
            float[] regressionCoeffs = linearRegression(indices, distances);
            float slope = regressionCoeffs[0];
            float intercept = regressionCoeffs[1];
            
            // Draw regression line
            stroke(#000000); // Black color for regression line
            strokeWeight(2.5);
            strokeCap(ROUND);
            
            // Calculate start and end points in chart coordinates
            float x1 = startX;
            float y1 = chartY + chartH - ((intercept + slope * 0) * scale);
            float x2 = startX + pointSpacing * (data.size() - 1);
            float y2 = chartY + chartH - ((intercept + slope * (data.size() - 1)) * scale);
            
            // Constrain line to chart area
            y1 = constrain(y1, chartY, chartY + chartH);
            y2 = constrain(y2, chartY, chartY + chartH);
            
            // Draw the line with gradient
            drawGradientLine(x1, y1, x2, y2, color(#000000, 230), color(#000000, 230), 2.5);
            
            // Add "Trend Line" label with proper positioning
            float labelX = constrain(x2 - 40, chartX + 40, chartX + chartW - 40);
            float labelY = constrain(y2 - 15, chartY + 15, chartY + chartH - 15);
            
            // Background for label
            noStroke();
            fill(255, 220);
            rectMode(CENTER);
            rect(labelX, labelY, textWidth("Trend Line") + 10, 20, 3);
            
            // Label text
            fill(#000000); // Change label text to black to match the line
            textAlign(CENTER, CENTER);
            textSize(11);
            text("Trend Line", labelX, labelY);
        }
        
        // Second pass - draw points
        for (int i = 0; i < data.size(); i++) {
            PP2025.AirportDistanceData airport = data.get(i);
            float xPos = xValues[i];
            float yPos = yValues[i];
            
            // Check if mouse is hovering over this point
            boolean isHovered = isMouseOverCircle(xPos, yPos, 7); // 7 is slightly smaller than the actual radius for better UX
            
            // Draw shadow for 3D effect
            noStroke();
            fill(0, 40);
            ellipse(xPos + 2, yPos + 2, 14, 14);
            
            // Draw point with consistent color but highlight on hover
            if (isHovered) {
                fill(#333333);  // Dark gray for hover
                stroke(255);
                strokeWeight(2.5);
                ellipse(xPos, yPos, 16, 16); // Slightly larger on hover
            } else {
                fill(#4A86E8);  // Blue color instead of gold
                stroke(255);
                strokeWeight(1.5);
                ellipse(xPos, yPos, 12, 12); // Normal size
            }
        }
        
        // Third pass - draw labels and tooltips (to ensure they're on top)
        for (int i = 0; i < data.size(); i++) {
            PP2025.AirportDistanceData airport = data.get(i);
            float xPos = xValues[i];
            float yPos = yValues[i];
            
            // Draw x-axis label
            drawXAxisLabel(chartX, chartY, chartH, xPos, airport.airport);
            
            // Show tooltip on hover
            if (dist(mouseX, mouseY, xPos, yPos) < 10) {
                String tooltipText = airport.airport + ": " + nfc(airport.distance) + " km";
                float tooltipWidth = textWidth(tooltipText) + 20;
                float tooltipHeight = 30;
                
                // Position tooltip significantly higher above the point to avoid overlaps
                float tooltipX = constrain(xPos, chartX + tooltipWidth/2, chartX + chartW - tooltipWidth/2);
                float tooltipY = constrain(yPos - 70, chartY + 20, chartY + chartH - 40); // Positioned much higher (was -40)
                
                // Semi-transparent tooltip background
                noStroke();
                fill(50, 220);
                rectMode(CENTER);
                rect(tooltipX, tooltipY, tooltipWidth, tooltipHeight, 5);
                
                // Tooltip text
                fill(255);
                textAlign(CENTER, CENTER);
                textSize(12);
                text(tooltipText, tooltipX, tooltipY);
            }
        }
        
        // Y-axis title
        drawYAxisTitle(chartX, chartY, chartH);
        
        // X-axis title
        drawXAxisTitle(chartX, chartY, chartH, chartW);
    } else {
        // Only draw axes and grid for bar and line charts
        drawAxesAndGrid(chartX, chartY, chartW, chartH, maxDistance);
        
        if (type.equals("Bar Chart")) {
            float barWidth = min(pointSpacing * 0.7, 60);
            
            for (int i = 0; i < data.size(); i++) {
                PP2025.AirportDistanceData airport = data.get(i);
                float barHeight = min(airport.distance * scale, chartH);
                float barX = startX + i * pointSpacing - barWidth/2;
                
                // Check if mouse is hovering over this bar
                boolean isHovered = isMouseOverRect(barX, chartY + chartH - barHeight, barWidth, barHeight);
                
                // Draw bar with better gradient
                noStroke();
                for (float j = 0; j < barHeight; j++) {
                    float inter = map(j, 0, barHeight > 0 ? barHeight : 1, 0, 1);
                    color c = lerpColor(barStartColor, barEndColor, inter);
                    if (isHovered) {
                        c = lerpColor(c, color(#bf9b30), 0.3); // Gold highlight on hover
                    }
                    fill(c);
                    rect(barX, chartY + chartH - j, barWidth, 1);
                }
                
                // Show tooltip with airport information on hover
                if (isHovered) {
                    String tooltipText = airport.airport + ": " + nfc(airport.distance) + " km";
                    float tooltipWidth = textWidth(tooltipText) + 20;
                    float tooltipHeight = 30;
                    
                    // Position tooltip much higher above the bar
                    float tooltipX = barX + barWidth/2;
                    float tooltipY = chartY + chartH - barHeight - 60; // Positioned much higher (was -20)
                    
                    // Semi-transparent tooltip background
                    noStroke();
                    fill(50, 220);
                    rectMode(CENTER);
                    rect(tooltipX, tooltipY, tooltipWidth, tooltipHeight, 5);
                    
                    // Tooltip text
                    fill(255);
                    textAlign(CENTER, CENTER);
                    textSize(12);
                    text(tooltipText, tooltipX, tooltipY);
                }
                
                // Draw distance value ABOVE bar with better visibility
                String distanceLabel = nfc(airport.distance) + " km";
                float labelWidth = textWidth(distanceLabel) + 10;
                float labelHeight = 20;
                
                // Position labels above the bars with consistent spacing
                float labelY = chartY + chartH - barHeight - 20;
                
                // Semi-transparent background for label
                noStroke();
                fill(255, 220); // Semi-transparent white
                rectMode(CENTER);
                rect(barX + barWidth/2, labelY, labelWidth, labelHeight, 3);
                rectMode(CORNER);
                
                // Draw text
                fill(textColor);
                textAlign(CENTER, CENTER);
                textSize(12);
                text(distanceLabel, barX + barWidth/2, labelY);
                
                // Draw x-axis label
                drawXAxisLabel(chartX, chartY, chartH, barX + barWidth/2, airport.airport);
            }
        } else if (type.equals("Line Chart")) {
            // Calculate point positions for even spacing across width
            float[] pointsX = new float[data.size()];
            float[] pointsY = new float[data.size()];
            
            for (int i = 0; i < data.size(); i++) {
                PP2025.AirportDistanceData airport = data.get(i);
                pointsX[i] = startX + i * pointSpacing;
                pointsY[i] = chartY + chartH - min(airport.distance * scale, chartH);
            }
            
            // Draw area under line with subtle gradient fill
            noStroke();
            beginShape();
            for (int i = 0; i < data.size(); i++) {
                vertex(pointsX[i], pointsY[i]);
            }
            vertex(pointsX[data.size()-1], chartY + chartH);
            vertex(pointsX[0], chartY + chartH);
            
            fill(barStartColor, 50); // Very subtle fill for better readability
            endShape(CLOSE);
            
            // Draw line with better styling
            stroke(barEndColor);
            strokeWeight(2.5);
            noFill();
            beginShape();
            for (int i = 0; i < data.size(); i++) {
                vertex(pointsX[i], pointsY[i]);
            }
            endShape();
            
            // Create direct labels for each data point
            for (int i = 0; i < data.size(); i++) {
                PP2025.AirportDistanceData airport = data.get(i);
                float pointX = pointsX[i];
                float pointY = pointsY[i];
                
                // Check if mouse is hovering over this point
                boolean isHovered = isMouseOverCircle(pointX, pointY, 5);
                
                // Draw point with different shapes for better accessibility
                strokeWeight(1.5);
                stroke(barEndColor);
                
                // Highlight on hover
                if (isHovered) {
                    strokeWeight(2.5);
                    stroke(#091625);
                    fill(#0a1a2a);
                    
                    // Show tooltip
                    String tooltipText = airport.airport + ": " + nfc(airport.distance) + " km";
                    float tooltipWidth = textWidth(tooltipText) + 20;
                    float tooltipHeight = 30;
                    
                    // Position tooltip significantly higher above the point
                    float tooltipX = pointX;
                    float tooltipY = pointY - 60; // Positioned much higher (was -20)
                    
                    // Semi-transparent tooltip background
                    noStroke();
                    fill(50, 220);
                    rectMode(CENTER);
                    rect(tooltipX, tooltipY, tooltipWidth, tooltipHeight, 5);
                    
                    // Tooltip text
                    fill(255);
                    textAlign(CENTER, CENTER);
                    textSize(12);
                    text(tooltipText, tooltipX, tooltipY);
                    
                    // Reset styles
                    strokeWeight(1.5);
                    stroke(barEndColor);
                    fill(#0a1a2a);
                } else {
                    // Changed to a darker gold fill with full opacity for better visibility
                    fill(#996600);  // Darker gold with 100% opacity
                    stroke(#091625); // Darker stroke for contrast
                    strokeWeight(1.5);
                }
                
                // Different shapes for different points
                if (i % 3 == 0) {
                    ellipse(pointX, pointY, isHovered ? 14 : 10, isHovered ? 14 : 10); // Circle
                } else if (i % 3 == 1) {
                    rectMode(CENTER);
                    rect(pointX, pointY, isHovered ? 13 : 9, isHovered ? 13 : 9); // Square
                    rectMode(CORNER);
                } else {
                    pushMatrix();
                    translate(pointX, pointY);
                    rotate(PI/4);
                    float size = isHovered ? 6.5 : 4.5;
                    rect(-size, -size, size*2, size*2); // Diamond
                    popMatrix();
                }
                
                // Extract just the airport code for cleaner labels
                String airportCode = getAirportCode(airport.airport);
                
                // Calculate optimal label position to avoid overlaps
                float labelX, labelY;
                boolean labelOnRight = (i < data.size() / 2);
                int positionMod = i % 5;
                
                labelX = labelOnRight ? pointX + 15 : pointX - 15;
                labelY = pointY - 5 - (positionMod * 8);
                
                // Draw label background
                String labelText = nfc(airport.distance) + " km - " + airportCode;
                float labelWidth = textWidth(labelText) + 10;
                float labelHeight = 20;
                
                // Make label background fully opaque with a border
                stroke(#091625);
                strokeWeight(1);
                fill(0); // Changed from semi-transparent (255, 220) to fully opaque white
                rectMode(CENTER);
                rect(labelOnRight ? labelX + labelWidth/2 - 5 : labelX - labelWidth/2 + 5, 
                     labelY, labelWidth, labelHeight, 4);
                rectMode(CORNER);
                
                // Draw connecting line - make it more visible
                stroke(#091625);  // Changed from light color to dark for visibility
                strokeWeight(1.2); // Increased from 0.8 for better visibility
                line(pointX, pointY, labelOnRight ? labelX - 5 : labelX + 5, labelY);
                
                // Draw label text
                noStroke();
                fill(textColor);
                textAlign(labelOnRight ? LEFT : RIGHT, CENTER);
                textSize(12);
                text(labelText, labelX, labelY);
                
                // Draw x-axis label
                drawXAxisLabel(chartX, chartY, chartH, pointX, airport.airport);
            }
        }
        
        // Y-axis title
        drawYAxisTitle(chartX, chartY, chartH);
        
        // X-axis title
        drawXAxisTitle(chartX, chartY, chartH, chartW);
    }
}

// Helper function to draw axes and grid lines
void drawAxesAndGrid(float chartX, float chartY, float chartW, float chartH, int maxDistance) {
    // Draw background grid with subtle colors - fewer grid lines for cleaner look
    stroke(gridLineColor);
    strokeWeight(0.8);
    
    // Horizontal grid lines
    int numHGridLines = 5; // Better number of grid lines
    for (int i = 0; i <= numHGridLines; i++) {
        float yPos = chartY + chartH * (1 - i/(float)numHGridLines);
        line(chartX, yPos, chartX + chartW, yPos);
    }
    
    // Vertical grid lines - fewer and better spaced
    int numVerticalLines = 5; // Fixed number for cleaner look
    for (int i = 0; i <= numVerticalLines; i++) {
        float xPos = chartX + (chartW/numVerticalLines) * i;
        line(xPos, chartY, xPos, chartY + chartH);
    }
    
    // Draw axes with better styling
    stroke(axisColor);
    strokeWeight(2);
    line(chartX, chartY, chartX, chartY + chartH);  // Y axis
    line(chartX, chartY + chartH, chartX + chartW, chartY + chartH);  // X axis
    
    // Draw Y axis labels with thousand separator and better formatting
    fill(graphTextColor); // Use consistent dark blue text for axis labels
    textAlign(RIGHT, CENTER);
    textSize(12);
    
    // Draw y-axis labels to match grid lines
    for (int i = 0; i <= numHGridLines; i++) {
        float labelY = chartY + chartH * (1 - i/(float)numHGridLines);
        String label = nfc(int(maxDistance * i/(float)numHGridLines)) + " km";
        text(label, chartX - 25, labelY);
        
        // Small tick mark
        stroke(axisColor);
        strokeWeight(1);
        line(chartX - 5, labelY, chartX, labelY);
    }
}

// Helper function to draw X-axis labels
void drawXAxisLabel(float chartX, float chartY, float chartH, float xPos, String airport) {
    pushMatrix();
    translate(xPos, chartY + chartH + 15);
    rotate(PI/4);
    textAlign(LEFT, CENTER);
    textSize(11);
    fill(graphTextColor);
    
    // Show only airport code on x-axis for cleaner look
    String airportCode = getAirportCode(airport);
    text(airportCode, 0, 0);
    popMatrix();
    
    // Small tick mark
    stroke(axisColor);
    strokeWeight(1);
    line(xPos, chartY + chartH, xPos, chartY + chartH + 5);
}

// Helper function to draw Y-axis title
void drawYAxisTitle(float chartX, float chartY, float chartH) {
    pushMatrix();
    translate(chartX - 90, chartY + chartH/2); // Moved further left
    rotate(-HALF_PI);
    textAlign(CENTER, CENTER);
    textSize(14);
    fill(graphTextColor);
    text("Flight Distance (km)", 0, 0);
    popMatrix();
}

// Helper function to draw X-axis title
void drawXAxisTitle(float chartX, float chartY, float chartH, float chartW) {
    textAlign(CENTER, CENTER);
    textSize(14);
    fill(graphTextColor);
    text("Airports", chartX + chartW/2, chartY + chartH + 45);
}

// Helper function to draw a gradient line
void drawGradientLine(float x1, float y1, float x2, float y2, color c1, color c2, float weight) {
    float d = dist(x1, y1, x2, y2);
    float steps = max(d/2, 10); // Number of segments to draw
    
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

// Helper function to calculate linear regression
float[] linearRegression(float[] x, float[] y) {
    // Calculate means
    float meanX = 0;
    float meanY = 0;
    
    for (int i = 0; i < x.length; i++) {
        meanX += x[i];
        meanY += y[i];
    }
    
    meanX /= x.length;
    meanY /= y.length;
    
    // Calculate slope and intercept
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

String getAirportCode(String airport) {
    // Split by space or parenthesis and get the first part which should be the code
    String[] parts = airport.split("[ \\(]");
    if (parts.length > 0) {
        return parts[0];
    }
    return airport;
}

// Helper function to draw improved arrows
void drawArrow(float x, float y, String direction) {
  // Draw circle background
  noStroke();
  fill(#0a1a2a);
  if (mouseX >= x - 15 && mouseX <= x + 15 && mouseY >= y - 15 && mouseY <= y + 15) {
    fill(#12283d);  // Darker blue highlight when hovered
  }
  ellipse(x, y, 30, 30);
  
  // Draw arrow
  fill(#d4af37);  // Gold arrow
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

// Helper function to play the button click sound
void playButtonSound() {
  // Play the sound effect
  if (buttonSound != null && !buttonSound.isPlaying()) {
    buttonSound.play();
  }
  
  // Set the click effect parameters
  showButtonClickEffect = true;
  clickEffectX = mouseX;
  clickEffectY = mouseY;
  clickEffectTimer = CLICK_EFFECT_DURATION;
}

void mousePressed() {
  // First, check if we're in the welcome screen
  if (showWelcomeScreen) {
    // Remove sound effect for welcome screen
    handleWelcomeScreenClick();
    return;
  }

  // Handle navigation button clicks
  if (mouseY >= 0 && mouseY <= 50) {
    float buttonWidth = 130; // Match the width in drawNavButton
    
    // HOME button
    if (mouseX >= SCREENX / 6 - buttonWidth/2 && mouseX <= SCREENX / 6 + buttonWidth/2) {
      playButtonSound(); // Play sound
      currentScreen = 0;
      return;
    }
    // MAP button
    if (mouseX >= SCREENX / 2 - buttonWidth/2 && mouseX <= SCREENX / 2 + buttonWidth/2) {
      playButtonSound(); // Play sound
      currentScreen = 1;
      return;
    }
    // STATS button
    if (mouseX >= SCREENX * 5 / 6 - buttonWidth/2 && mouseX <= SCREENX * 5 / 6 + buttonWidth/2) {
      playButtonSound(); // Play sound
      currentScreen = 2;
      return;
    }
  }

  if (currentScreen != 2 && currentScreen != 1) return; // Only handle filter events on stats or map screen
  
  // Calculate position for filter dropdown
  float panelWidth = SCREENX - 100;
  float filterDropdownWidth = panelWidth - 50; // Updated to match displayStatsScreen
  float filterX = (SCREENX - filterDropdownWidth) / 2; // Center the filter dropdown
  float filterY = 132;
  
  // Add debug output
  println("Mouse at: " + mouseX + ", " + mouseY);
  println("Filter area: " + filterX + " to " + (filterX + filterDropdownWidth) + ", " + filterY + " to " + (filterY + 30));
  
  // Handle filter dropdown toggle
  if (mouseY >= filterY && mouseY <= filterY + 30) {
    if (mouseX >= filterX && mouseX <= filterX + filterDropdownWidth) {
      playButtonSound(); // Play sound
      println("TOGGLING FILTER DROPDOWN, was: " + filterDropdownOpen);
      filterDropdownOpen = !filterDropdownOpen;
      println("FILTER DROPDOWN now: " + filterDropdownOpen);
      // Close other dropdowns if they were using the old system
      divertedCancelledDropdownOpen = false;
      arrivalDropdownOpen = false;
      distanceDropdownOpen = false;
      arrivalDepartureDropdownOpen = false;
      
      // Force a redraw to show the dropdown immediately
      redraw();
      return; // Add a return to prevent other click handlers from firing
    }
    // Removed GO button handling
  }

  // Handle dropdown selections
  if (filterDropdownOpen) {
    float dropdownContentX = filterX;
    float dropdownContentY = filterY + 40;
    float totalWidth = panelWidth - 50;
    float colSpacing = 20;
    float colWidth = (totalWidth - (colSpacing * 3)) / 4; // 4 columns with 3 spacings
    float dropdownItemHeight = 30;
    float maxHeight = 300;
    
    // Calculate column positions
    float dateColX = dropdownContentX + colWidth + colSpacing;
    float distColX = dateColX + colWidth + colSpacing;
    float viewColX = distColX + colWidth + colSpacing;
    
    // Only process clicks if they're within the dropdown area
    if (mouseY >= dropdownContentY && mouseY <= dropdownContentY + maxHeight) {
      // Check for Apply Filters button click
      float buttonWidth = 100;
      float buttonY = dropdownContentY + maxHeight - 40;
      float buttonX = dropdownContentX + totalWidth - buttonWidth - 20;
      
      if (mouseX >= buttonX && mouseX <= buttonX + buttonWidth &&
          mouseY >= buttonY && mouseY <= buttonY + 30) {
        // Apply filters
        playButtonSound(); // Play sound
        appliedDivertedCancelledIndex = selectedDivertedCancelledIndex;
        appliedArrivalIndex = selectedArrivalIndex;
        appliedDistanceIndex = selectedDistanceIndex;
        appliedArrivalDepartureIndex = selectedArrivalDepartureIndex;
        
        // Close dropdown
        filterDropdownOpen = false;
        redraw();
        return;
      }
      
      // Check for Reset Filters button click
      buttonX = dropdownContentX + 20;
      
      if (mouseX >= buttonX && mouseX <= buttonX + buttonWidth &&
          mouseY >= buttonY && mouseY <= buttonY + 30) {
        // Reset all filters for both selected and applied values
        playButtonSound(); // Play sound
        selectedDivertedCancelledIndex = 0;
        selectedArrivalIndex = 0;
        selectedDistanceIndex = 0;
        selectedArrivalDepartureIndex = 0;
        
        // Apply the reset values
        appliedDivertedCancelledIndex = 0;
        appliedArrivalIndex = 0;
        appliedDistanceIndex = 0;
        appliedArrivalDepartureIndex = 0;
        
        filterDropdownOpen = false;
        redraw();
        return;
      }
      
      // Type dropdown area (first column)
      if (mouseX >= dropdownContentX && mouseX <= dropdownContentX + colWidth) {
        // Header
        if (mouseY >= dropdownContentY && mouseY <= dropdownContentY + dropdownItemHeight) {
          // Do nothing - header
        } 
        // Options
        else {
          int maxVisibleOptions = min(divertedCancelledOptions.length, 8);
          for (int i = 0; i < maxVisibleOptions; i++) {
            if (mouseY >= dropdownContentY + dropdownItemHeight * (i+1) && 
                mouseY <= dropdownContentY + dropdownItemHeight * (i+2)) {
              playButtonSound(); // Play sound
              selectedDivertedCancelledIndex = i;
              // Don't redraw - wait for Apply button
              break;
            }
          }
        }
      }
      
      // Date range dropdown area (second column)
      if (mouseX >= dateColX && mouseX <= dateColX + colWidth) {
        // Header
        if (mouseY >= dropdownContentY && mouseY <= dropdownContentY + dropdownItemHeight) {
          // Do nothing - header
        } 
        // Options
        else {
          int maxVisibleOptions = min(arrivalOptions.length, 8);
          for (int i = 0; i < maxVisibleOptions; i++) {
            if (mouseY >= dropdownContentY + dropdownItemHeight * (i+1) && 
                mouseY <= dropdownContentY + dropdownItemHeight * (i+2)) {
              playButtonSound(); // Play sound
              selectedArrivalIndex = i;
              // Don't redraw - wait for Apply button
              break;
            }
          }
        }
      }
      
      // Distance dropdown area (third column)
      if (mouseX >= distColX && mouseX <= distColX + colWidth) {
        // Header
        if (mouseY >= dropdownContentY && mouseY <= dropdownContentY + dropdownItemHeight) {
          // Do nothing - header
        } 
        // Options
        else {
          int maxVisibleOptions = min(distanceOptions.length, 8);
          for (int i = 0; i < maxVisibleOptions; i++) {
            if (mouseY >= dropdownContentY + dropdownItemHeight * (i+1) && 
                mouseY <= dropdownContentY + dropdownItemHeight * (i+2)) {
              playButtonSound(); // Play sound
              selectedDistanceIndex = i;
              // Don't redraw - wait for Apply button
              break;
            }
          }
        }
      }
      
      // View type dropdown area (fourth column)
      if (mouseX >= viewColX && mouseX <= viewColX + colWidth) {
        // Header
        if (mouseY >= dropdownContentY && mouseY <= dropdownContentY + dropdownItemHeight) {
          // Do nothing - header
        } 
        // Options
        else {
          int maxVisibleOptions = min(arrivalDepartureOptions.length, 8);
          for (int i = 0; i < maxVisibleOptions; i++) {
            if (mouseY >= dropdownContentY + dropdownItemHeight * (i+1) && 
                mouseY <= dropdownContentY + dropdownItemHeight * (i+2)) {
              playButtonSound(); // Play sound
              selectedArrivalDepartureIndex = i;
              // Don't redraw - wait for Apply button
              break;
            }
          }
        }
      }
    } else {
      // Only close if we clicked outside the dropdown area and not on the filter bar itself
      if (!(mouseY >= filterY && mouseY <= filterY + 30 && 
          mouseX >= filterX && mouseX <= filterX + filterDropdownWidth)) {
        filterDropdownOpen = false;
      }
    }
  }
  
  // Handle chart type arrows
  if (mouseY >= 190 && mouseY <= 230) {
    // Left arrow
    if (dist(mouseX, mouseY, 100, 210) <= 15) {
      playButtonSound(); // Play sound
      chartTypeIndex = (chartTypeIndex - 1 + chartTypes.length) % chartTypes.length;
      chartType = chartTypes[chartTypeIndex];
    }
    // Right arrow
    else if (dist(mouseX, mouseY, SCREENX - 100, 210) <= 15) {
      playButtonSound(); // Play sound
      chartTypeIndex = (chartTypeIndex + 1) % chartTypes.length;
      chartType = chartTypes[chartTypeIndex];
    }
  }

  elements.mousePressed();
}

// Update keyPressed to handle welcome screen dismissal
void keyPressed() {
  // Allow users to press any key to exit the welcome screen
  if (showWelcomeScreen) {
    // Remove sound effect when dismissing welcome screen
    showWelcomeScreen = false;
    currentScreen = 0; // Switch to the home screen
  }
}

// Helper function to draw open dropdowns during the STATS screen
void drawOpenDropdowns() {
  if (currentScreen == 2) {
    if (filterDropdownOpen) {
      // Calculate consistent positioning
      float panelWidth = SCREENX - 100;
      float filterDropdownWidth = panelWidth - 50;
      float filterX = (SCREENX - filterDropdownWidth) / 2;
      float filterY = 132;
      float dropdownContentX = filterX;
      float dropdownContentY = filterY + 40;
      float totalWidth = panelWidth - 50;
      float colSpacing = 20;
      float colWidth = (totalWidth - (colSpacing * 3)) / 4; // 4 columns with 3 spacings
      float dropdownItemHeight = 30;
      float maxHeight = 300;
      
      // Draw drop shadow for dropdown
      fill(0, 50);
      noStroke();
      rect(dropdownContentX + 4, dropdownContentY + 4, totalWidth, maxHeight, 5);
      
      // Draw main dropdown container with border
      stroke(60);
      strokeWeight(1);
      fill(255, 245);
      rect(dropdownContentX, dropdownContentY, totalWidth, maxHeight, 5);
      
      // Calculate column positions
      float dateColX = dropdownContentX + colWidth + colSpacing;
      float distColX = dateColX + colWidth + colSpacing;
      float viewColX = distColX + colWidth + colSpacing;
      
      // Draw column headers with navy blue accent
      fill(headerColor);
      noStroke();
      // Type header
      rect(dropdownContentX, dropdownContentY, colWidth, dropdownItemHeight, 5, 5, 0, 0);
      // Date header
      rect(dateColX, dropdownContentY, colWidth, dropdownItemHeight, 5, 5, 0, 0);
      // Distance header
      rect(distColX, dropdownContentY, colWidth, dropdownItemHeight, 5, 5, 0, 0);
      // View type header
      rect(viewColX, dropdownContentY, colWidth, dropdownItemHeight, 5, 5, 0, 0);
      
      // Draw header text
      fill(textColor);
      textAlign(CENTER, CENTER);
      textSize(14);
      text("Filter Type", dropdownContentX + colWidth/2, dropdownContentY + dropdownItemHeight/2);
      text("Date Range", dateColX + colWidth/2, dropdownContentY + dropdownItemHeight/2);
      text("Distance", distColX + colWidth/2, dropdownContentY + dropdownItemHeight/2);
      text("View", viewColX + colWidth/2, dropdownContentY + dropdownItemHeight/2);
      
      // Draw divider line under headers - thicker and more visible
      stroke(100);
      strokeWeight(2);
      line(dropdownContentX, dropdownContentY + dropdownItemHeight, 
           dropdownContentX + totalWidth, dropdownContentY + dropdownItemHeight);
      
      // Draw vertical dividers between columns
      strokeWeight(1);
      stroke(200);
      line(dateColX - colSpacing/2, dropdownContentY, dateColX - colSpacing/2, dropdownContentY + maxHeight);
      line(distColX - colSpacing/2, dropdownContentY, distColX - colSpacing/2, dropdownContentY + maxHeight);
      line(viewColX - colSpacing/2, dropdownContentY, viewColX - colSpacing/2, dropdownContentY + maxHeight);
      
      // Draw type options (first column)
      int maxTypeOptions = min(divertedCancelledOptions.length, 8);
      for (int i = 0; i < maxTypeOptions; i++) {
        float optionY = dropdownContentY + dropdownItemHeight * (i+1);
        // Check if mouse is hovering
        boolean isHovered = mouseX >= dropdownContentX && mouseX <= dropdownContentX + colWidth &&
                            mouseY >= optionY && mouseY <= optionY + dropdownItemHeight;
        // Highlight selected and hovered options
        if (selectedDivertedCancelledIndex == i || isHovered) {
          fill(isHovered ? dropdownHoverColor : color(#0a1a2a), isHovered ? 180 : 120);
          noStroke();
          rect(dropdownContentX, optionY, colWidth, dropdownItemHeight);
        }
        // Draw option text
        fill(graphTextColor);
        textAlign(LEFT, CENTER);
        textSize(13);
        text(divertedCancelledOptions[i], dropdownContentX + 10, optionY + dropdownItemHeight/2);
        
        // Draw subtle horizontal divider after each item
        if (i < maxTypeOptions - 1) {
          stroke(230);
          strokeWeight(1);
          line(dropdownContentX, optionY + dropdownItemHeight, 
               dropdownContentX + colWidth, optionY + dropdownItemHeight);
        }
      }
      
      // Draw date range options (second column)
      int maxDateOptions = min(arrivalOptions.length, 8);
      for (int i = 0; i < maxDateOptions; i++) {
        float optionY = dropdownContentY + dropdownItemHeight * (i+1);
        // Check if mouse is hovering
        boolean isHovered = mouseX >= dateColX && mouseX <= dateColX + colWidth &&
                            mouseY >= optionY && mouseY <= optionY + dropdownItemHeight;
        // Highlight selected and hovered options
        if (selectedArrivalIndex == i || isHovered) {
          fill(isHovered ? dropdownHoverColor : color(#0a1a2a), isHovered ? 180 : 120);
          noStroke();
          rect(dateColX, optionY, colWidth, dropdownItemHeight);
        }
        
        // Draw option text
        fill(graphTextColor);
        textAlign(LEFT, CENTER);
        textSize(13);
        text(arrivalOptions[i], dateColX + 10, optionY + dropdownItemHeight/2);
        
        // Draw subtle horizontal divider after each item
        if (i < maxDateOptions - 1) {
          stroke(230);
          strokeWeight(1);
          line(dateColX, optionY + dropdownItemHeight, 
               dateColX + colWidth, optionY + dropdownItemHeight);
        }
      }
      
      // Draw distance options (third column)
      int maxDistOptions = min(distanceOptions.length, 8);
      for (int i = 0; i < maxDistOptions; i++) {
        float optionY = dropdownContentY + dropdownItemHeight * (i+1);
        // Check if mouse is hovering
        boolean isHovered = mouseX >= distColX && mouseX <= distColX + colWidth &&
                            mouseY >= optionY && mouseY <= optionY + dropdownItemHeight;
        // Highlight selected and hovered options
        if (selectedDistanceIndex == i || isHovered) {
          fill(isHovered ? dropdownHoverColor : color(#0a1a2a), isHovered ? 180 : 120);
          noStroke();
          rect(distColX, optionY, colWidth, dropdownItemHeight);
        }
        
        // Draw option text
        fill(graphTextColor);
        textAlign(LEFT, CENTER);
        textSize(13);
        text(distanceOptions[i], distColX + 10, optionY + dropdownItemHeight/2);
        
        // Draw subtle horizontal divider after each item
        if (i < maxDistOptions - 1) {
          stroke(230);
          strokeWeight(1);
          line(distColX, optionY + dropdownItemHeight, 
               distColX + colWidth, optionY + dropdownItemHeight);
        }
      }
      
      // Draw view type options (fourth column)
      int maxViewOptions = min(arrivalDepartureOptions.length, 8);
      for (int i = 0; i < maxViewOptions; i++) {
        float optionY = dropdownContentY + dropdownItemHeight * (i+1);
        // Check if mouse is hovering
        boolean isHovered = mouseX >= viewColX && mouseX <= viewColX + colWidth &&
                            mouseY >= optionY && mouseY <= optionY + dropdownItemHeight;
        // Highlight selected and hovered options
        if (selectedArrivalDepartureIndex == i || isHovered) {
          fill(isHovered ? dropdownHoverColor : color(#0a1a2a), isHovered ? 180 : 120);
          noStroke();
          rect(viewColX, optionY, colWidth, dropdownItemHeight);
        }
        
        // Draw option text
        fill(graphTextColor);
        textAlign(LEFT, CENTER);
        textSize(13);
        text(arrivalDepartureOptions[i], viewColX + 10, optionY + dropdownItemHeight/2);
        
        // Draw subtle horizontal divider after each item
        if (i < maxViewOptions - 1) {
          stroke(230);
          strokeWeight(1);
          line(viewColX, optionY + dropdownItemHeight, 
               viewColX + colWidth, optionY + dropdownItemHeight);
        }
      }
      
      // Draw divider above action buttons
      stroke(100);
      strokeWeight(2);
      line(dropdownContentX, dropdownContentY + maxHeight - 50, 
           dropdownContentX + totalWidth, dropdownContentY + maxHeight - 50);
      
      // Draw action buttons at the bottom
      float buttonY = dropdownContentY + maxHeight - 40;
      float buttonWidth = 100;
      float buttonHeight = 30;
      
      // Apply button with improved styling
      stroke(60);
      strokeWeight(1);
      fill(headerColor);
      rect(dropdownContentX + totalWidth - buttonWidth - 20, buttonY, buttonWidth, buttonHeight, 5);
      
      // Check if mouse is hovering over Apply button
      if (mouseX >= dropdownContentX + totalWidth - buttonWidth - 20 && 
          mouseX <= dropdownContentX + totalWidth - 20 &&
          mouseY >= buttonY && mouseY <= buttonY + buttonHeight) {
        fill(navHoverColor);
        noStroke();
        rect(dropdownContentX + totalWidth - buttonWidth - 19, buttonY + 1, buttonWidth - 2, buttonHeight - 2, 4);
      }
      
      // Apply button text
      fill(textColor);
      textAlign(CENTER, CENTER);
      textSize(14);
      text("Apply", dropdownContentX + totalWidth - buttonWidth/2 - 20, buttonY + buttonHeight/2);
      
      // Reset button with improved styling
      stroke(60);
      strokeWeight(1);
      fill(navBarColor);
      rect(dropdownContentX + 20, buttonY, buttonWidth, buttonHeight, 5);
      
      // Check if mouse is hovering over Reset button
      if (mouseX >= dropdownContentX + 20 && 
          mouseX <= dropdownContentX + 20 + buttonWidth &&
          mouseY >= buttonY && mouseY <= buttonY + buttonHeight) {
        fill(navHoverColor);
        noStroke();
        rect(dropdownContentX + 21, buttonY + 1, buttonWidth - 2, buttonHeight - 2, 4);
      }
      
      // Reset button text
      fill(textColor);
      textAlign(CENTER, CENTER);
      textSize(14);
      text("Reset", dropdownContentX + 20 + buttonWidth/2, buttonY + buttonHeight/2);
    }
  }
}

// Helper function to draw button click visual effect
void drawButtonClickEffect() {
  pushStyle();
  noFill();
  stroke(#d4af37); // Gold color for effect
  strokeWeight(3);
  float size = map(CLICK_EFFECT_DURATION - clickEffectTimer, 0, CLICK_EFFECT_DURATION, 10, 30);
  ellipse(clickEffectX, clickEffectY, size, size);
  popStyle();
}
