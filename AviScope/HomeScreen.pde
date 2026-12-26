// Home screen with welcome animation

// Constants for logo position and size
final float LOGO_BUTTON_SIZE = 100;
float logoButtonX, logoButtonY;

// Animation variables
boolean showWelcomeScreen = true;
boolean animatingTransition = false;
boolean prepareTransition = false;
boolean showPlaneFly = false;
boolean showAviScope = false;  // Track if we should show AviScope screen
float zoomFactor = 1.0;
float zoomSpeed = 0.03;  // Reduced from 0.05 for smoother zoom
float targetZoom = 2.0;  // Target zoom factor
float opacity = 255;
float fadeSpeed = 2.0;   // Reduced from 3.0 for smoother fade
int transitionDelay = 0;
final int TRANSITION_DELAY_FRAMES = 15; // About 1/4 second at 60fps

// Welcome screen images
PImage homeScreenImage;
PImage aviScopeImage;
PImage planeImage;

// Flashing text variables
int flashCounter = 0;
final int FLASH_RATE = 15; // Controls the speed of flashing (reduced from 30 for faster flash)
float textAlpha = 255;    // Text opacity for smooth fade in/out
float textAlphaSpeed = 20; // Speed of text fade
boolean textFadingIn = false;  // Direction of text fade
color textGold = #d4af37;  // Gold color for text

// Plane animation variables
float planeX = -200; // Start off-screen
float planeY = 0;
float planeSpeed = 10;  // Reduced from 15 for smoother motion
float planeTargetSpeed = 10; // Target speed for smooth acceleration
boolean playedPlaneSound = false;
ArrayList<PVector> trailPoints; // Store trail points
float trailWidth = 390; // Adjusted to match the larger plane height (400px)
float trailOpacity = 200; // Trail opacity
float eraserProgress = 0; // Progress of the eraser effect
color trailGold = #d4af37;  // Gold color for trail matching text gold

// Font for welcome screen
PFont boldFont;

// Time tracking for framerate-independent animation
long lastFrameTime = 0;
float deltaTime = 0;

void setupHomeScreen() {
  // Initialize time tracking
  lastFrameTime = millis();
  
  // Initialize trail points
  trailPoints = new ArrayList<PVector>();
  
  // Try to load the welcome screen image
  println("Loading homepage image...");
  homeScreenImage = loadImage("HomePage.png");
  
  // Load AviScope image
  aviScopeImage = loadImage("AviScope.png");
  if (aviScopeImage == null) {
    println("AviScope.png not found. Please make sure it's in the sketch folder.");
    // Create a placeholder
    aviScopeImage = createImage(SCREENX, SCREENY, RGB);
    aviScopeImage.loadPixels();
    for (int i = 0; i < aviScopeImage.pixels.length; i++) {
      aviScopeImage.pixels[i] = color(0, 0, 50); // Dark blue
    }
    aviScopeImage.updatePixels();
  } else {
    println("AviScope.png loaded successfully.");
  }
  
  // Load plane image
  planeImage = loadImage("Plane.png");
  if (planeImage == null) {
    println("Plane.png not found. Please make sure it's in the sketch folder.");
    // Create a placeholder
    planeImage = createImage(200, 100, ARGB);
    planeImage.loadPixels();
    for (int y = 0; y < 100; y++) {
      for (int x = 0; x < 200; x++) {
        if (x > 50 && x < 150 && y > 25 && y < 75) {
          planeImage.pixels[y * 200 + x] = color(255, 255, 255, 255); // White plane
        } else {
          planeImage.pixels[y * 200 + x] = color(0, 0, 0, 0); // Transparent
        }
      }
    }
    planeImage.updatePixels();
  } else {
    println("Plane.png loaded successfully.");
  }
  
  // Create a bold font for the welcome screen
  boldFont = createFont("Georgia", 64, true);
  println("Using custom styled font for welcome screen");
  
  // If homepage image doesn't exist, show an error
  if (homeScreenImage == null) {
    println("HomePage.png not found. Please make sure it's in the sketch folder.");
    
    // Create a basic placeholder image
    homeScreenImage = createImage(SCREENX, SCREENY, RGB);
    homeScreenImage.loadPixels();
    for (int y = 0; y < SCREENY; y++) {
      for (int x = 0; x < SCREENX; x++) {
        float gradientValue = map(y, 0, SCREENY, 50, 200);
        homeScreenImage.pixels[y * SCREENX + x] = color(gradientValue, gradientValue + 30, gradientValue + 50);
      }
    }
    homeScreenImage.updatePixels();
    
    // Add text to indicate missing image
    PGraphics pg = createGraphics(SCREENX, SCREENY);
    pg.beginDraw();
    pg.image(homeScreenImage, 0, 0);
    pg.fill(255, 200);
    pg.textAlign(CENTER, CENTER);
    pg.textSize(24);
    pg.text("HomePage.png is missing", SCREENX/2, SCREENY/2 - 40);
    pg.textSize(16);
    pg.text("Please place it in the sketch folder", SCREENX/2, SCREENY/2);
    pg.endDraw();
    homeScreenImage = pg.get();
  } else {
    println("HomePage.png loaded successfully.");
  }
  
  // Position the clickable area directly over the airplane in the GATE screen
  // Based on the image, the airplane appears to be higher than the center
  logoButtonX = SCREENX / 2 - LOGO_BUTTON_SIZE / 2;
  logoButtonY = SCREENY / 2 - LOGO_BUTTON_SIZE / 2 - 230; // Moved higher up by adjusting Y coordinate
  println("Logo position: " + logoButtonX + ", " + logoButtonY);
}

void drawWelcomeScreen() {
  // Calculate delta time for smooth animation
  long currentTime = millis();
  deltaTime = (currentTime - lastFrameTime) / 1000.0;  // Convert to seconds
  lastFrameTime = currentTime;
  
  // Limit deltaTime to avoid jumps if frame rate drops dramatically
  deltaTime = min(deltaTime, 0.1);
  
  if (showWelcomeScreen) {
    if (prepareTransition) {
      // Add a short delay before starting the animation
      transitionDelay++;
      
      // Show subtle highlight around the logo during delay
      image(homeScreenImage, 0, 0, SCREENX, SCREENY);
      
      if (transitionDelay >= TRANSITION_DELAY_FRAMES) {
        prepareTransition = false;
        animatingTransition = true;
        transitionDelay = 0;
      }
    }
    else if (animatingTransition) {
      // Draw the zooming animation to AviScope image
      background(bgColor); // Clear the background with the app's background color
      
      // Calculate the zoom center (the center of the logo)
      float centerX = logoButtonX + LOGO_BUTTON_SIZE/2;
      float centerY = logoButtonY + LOGO_BUTTON_SIZE/2;
      
      // Apply the zoom effect centered on the logo
      pushMatrix();
      translate(centerX, centerY);  // Move origin to center of logo
      scale(zoomFactor);
      translate(-centerX, -centerY); // Move back
      
      // Draw the image with increasing transparency as we zoom in
      tint(255, opacity);
      image(homeScreenImage, 0, 0, SCREENX, SCREENY);
      noTint();
      popMatrix();
      
      // Update the animation values with smooth interpolation based on deltaTime
      zoomFactor += zoomSpeed * deltaTime * 60; // Scale by deltaTime and normalize to 60fps
      opacity -= fadeSpeed * deltaTime * 60;    // Scale by deltaTime and normalize to 60fps
      
      // When the animation is complete, show AviScope with "Press to continue"
      if (zoomFactor >= targetZoom || opacity <= 0) {
        animatingTransition = false;
        showPlaneFly = false;
        showAviScope = true;
        textFadingIn = true;
        // Reset animation values for next time
        zoomFactor = 1.0;
        opacity = 255;
        textAlpha = 0; // Start with text invisible for fade-in
      }
    } else if (showPlaneFly) {
      // Start with a clear canvas
      background(bgColor);
      
      // Draw AviScope image with fade-out effect
      float logoFade = constrain(map(eraserProgress, 0, 1, 255, 0), 0, 255);
      tint(255, logoFade);
      image(aviScopeImage, 0, 0, SCREENX, SCREENY);
      noTint();
      
      // Play plane sound once at the beginning of animation
      if (!playedPlaneSound) {
        planeFlySound.play();
        playedPlaneSound = true;
        // Clear any existing trail points
        trailPoints.clear();
      }
      
      // Smooth acceleration of plane at the beginning
      if (planeX < 0) {
        planeSpeed = lerp(planeSpeed, planeTargetSpeed, 0.1);
      }
      
      // Update plane position with smooth, framerate-independent movement
      float previousX = planeX;
      planeX += planeSpeed * deltaTime * 60;
      
      // Add current point to trail - center it with the plane
      if (planeX >= 0) { // Only add trail points once plane is on screen
        // Position trail point at the center of the plane
        trailPoints.add(new PVector(planeX, planeY));
        
        // Update eraser progress based on plane position
        eraserProgress = constrain(map(planeX, 0, SCREENX, 0, 1.2), 0, 1);
      }
      
      // Draw white trail with gradient opacity
      noStroke();
      beginShape(QUAD_STRIP);
      for (int i = 0; i < trailPoints.size(); i++) {
        PVector p = trailPoints.get(i);
        // Calculate alpha based on distance from the plane
        float distFromPlane = planeX - p.x;
        float alpha = map(distFromPlane, 0, 400, trailOpacity, 0);
        alpha = constrain(alpha, 0, trailOpacity);
        
        // Draw the trail with vertical offset to create a ribbon in gold color
        fill(trailGold, alpha);  // Gold trail instead of white
        vertex(p.x, p.y - trailWidth/2);
        vertex(p.x, p.y + trailWidth/2);
      }
      endShape();
      
      // Draw the plane flying across the screen - make it larger
      image(planeImage, planeX - 250, planeY - 200, 500, 400); // Adjusted positioning to center properly
      
      // Limit trail points to improve performance
      while (trailPoints.size() > 30) {
        trailPoints.remove(0);
      }
      
      // Check if plane has completed its animation
      if (planeX > SCREENX + 200) {
        // Transition to main UI
        showWelcomeScreen = false;
        
        // Play the theme song when entering the main application
        if (!themeSong.isPlaying()) {
          themeSong.loop();
        }
        
        // Reset for next time
        planeX = -200;
        playedPlaneSound = false;
        showAviScope = false;
        planeSpeed = 5; // Reset to slow starting speed for next time
        eraserProgress = 0;
        trailPoints.clear();
      }
    } else {
      // Display the AviScope image if we should show it, otherwise show homepage
      if (showAviScope) {
        image(aviScopeImage, 0, 0, SCREENX, SCREENY);
        
        // Handle text fade in/out for smoother appearance
        if (textFadingIn) {
          textAlpha = min(255, textAlpha + textAlphaSpeed);
          if (textAlpha >= 255) {
            textFadingIn = false;
          }
        } else {
          // Use smooth sine wave oscillation instead of binary on/off flashing
          // Slower oscillation with reduced frequency for more subtle effect
          textAlpha = 175 + 80 * sin(millis() * 0.005); // Reduced from 0.01 to 0.005 for slower flash
        }
        
        // Draw "Press to continue" text with smooth opacity
        if (textAlpha > 0) {
          // Use custom styled text to simulate a decorative font like Revalia
          
          // Set font and size
          textFont(boldFont, 64);  // Very large text (64pt)
          textAlign(CENTER, CENTER);
          
          // Draw the text with a stylized approach to mimic Revalia font
          String message = "Press to continue";
          
          // Draw multiple layers with slight offsets for a more stylized look
          
          // 1. Draw shadow/outline with current alpha
          fill(30, map(textAlpha, 0, 255, 0, 180)); // Dark gray with mapped alpha
          for (int i = -2; i <= 2; i += 2) {
            for (int j = -2; j <= 2; j += 2) {
              if (i != 0 || j != 0) { // Skip the center
                text(message, SCREENX/2 + i, SCREENY/2 + 250 + j);  // Moved down from 150 to 250
              }
            }
          }
          
          // 2. Draw main text with slightly stretched appearance (gold color)
          pushMatrix();
          translate(SCREENX/2, SCREENY/2 + 250);  // Moved down from 150 to 250
          scale(1.0, 1.05); // Slight vertical stretch
          fill(textGold, textAlpha); // Gold color with current alpha
          text(message, 0, 0);
          popMatrix();
          
          // 3. Draw highlight for a slightly 3D effect - lighter gold
          fill(#f0d078, map(textAlpha, 0, 255, 0, 100)); // Light gold with mapped alpha
          text(message, SCREENX/2 - 1, SCREENY/2 + 249);  // Moved down from 149 to 249
        }
      } else {
        // Display the welcome screen image normally
        image(homeScreenImage, 0, 0, SCREENX, SCREENY);
      }
      
      // Add a subtle hover effect for the clickable area
      if (isMouseOverLogo() && !showAviScope) {
        // Add a subtle glow effect on hover
        noFill();
        
        // Change cursor to hand to indicate clickable area
        cursor(HAND);
      } else if (showAviScope) {
        cursor(HAND); // Hand cursor for "Press to continue"
      } else {
        cursor(ARROW);
      }
    }
  }
}

boolean isMouseOverLogo() {
  // Check if mouse is over the circular flight logo
  float centerX = logoButtonX + LOGO_BUTTON_SIZE/2;
  float centerY = logoButtonY + LOGO_BUTTON_SIZE/2;
  float distance = dist(mouseX, mouseY, centerX, centerY);
  return distance < LOGO_BUTTON_SIZE/2;
}

void handleWelcomeScreenClick() {
  if (showWelcomeScreen && !animatingTransition && !prepareTransition) {
    if (showAviScope) {
      // We're at the AviScope screen with "Press to continue"
      showPlaneFly = true;
      // Play button sound when user clicks "Press to continue"
      buttonSound.play();
      // Initialize plane position for the fly-by animation
      planeX = -200;
      planeY = SCREENY/2 - 60;
      planeSpeed = 5; // Start slow and accelerate for smoother effect
      // Reset trail and eraser
      trailPoints.clear();
      eraserProgress = 0;
    } else if (isMouseOverLogo()) {
      // Start the transition animation from homepage to AviScope
      prepareTransition = true;
      // Play button sound when user clicks the logo
      buttonSound.play();
      // Stop the theme song if it's already playing (in case user is restarting)
      if (themeSong.isPlaying()) {
        themeSong.stop();
      }
      println("Logo clicked, preparing animation");
    }
  }
}
