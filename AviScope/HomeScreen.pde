// The welcome screens shown before the main app.
// Order: home page -> zoom into the logo -> "Press to continue" -> plane fly-by.

// The clickable circle over the logo
final float LOGO_BUTTON_SIZE = 100;
float logoButtonX, logoButtonY;

// Each flag marks which stage of the intro we are in
boolean showWelcomeScreen = true;
boolean animatingTransition = false;
boolean prepareTransition = false;
boolean showPlaneFly = false;
boolean showAviScope = false;
// Zoom-and-fade settings
float zoomFactor = 1.0;
float zoomSpeed = 0.03;
float targetZoom = 2.0;
float opacity = 255;
float fadeSpeed = 2.0;
int transitionDelay = 0;
final int TRANSITION_DELAY_FRAMES = 15;

// Images
PImage homeScreenImage;
PImage aviScopeImage;
PImage planeImage;

// "Press to continue" text
int flashCounter = 0;
final int FLASH_RATE = 15;
float textAlpha = 255;
float textAlphaSpeed = 20;
boolean textFadingIn = false;
color textGold = #d4af37;

// Plane and its gold trail
float planeX = -200;
float planeY = 0;
float planeSpeed = 10;
float planeTargetSpeed = 10;
boolean playedPlaneSound = false;
ArrayList<PVector> trailPoints;
float trailWidth = 390;
float trailOpacity = 200;
float eraserProgress = 0;
color trailGold = #d4af37;

PFont boldFont;

// Used so the animation runs at the same speed on fast and slow computers
long lastFrameTime = 0;
float deltaTime = 0;

// Runs once at start-up: loads the images and places the logo button
void setupHomeScreen() {
  lastFrameTime = millis();

  trailPoints = new ArrayList<PVector>();

  println("Loading homepage image...");
  // loadImage returns null if a file is missing, so each image gets a stand-in
  homeScreenImage = loadImage("HomePage.png");

  aviScopeImage = loadImage("AviScope.png");
  if (aviScopeImage == null) {
    println("AviScope.png not found. Please make sure it's in the sketch folder.");
    aviScopeImage = createImage(SCREENX, SCREENY, RGB);
    aviScopeImage.loadPixels();
    for (int i = 0; i < aviScopeImage.pixels.length; i++) {
      aviScopeImage.pixels[i] = color(0, 0, 50);
    }
    aviScopeImage.updatePixels();
  } else {
    println("AviScope.png loaded successfully.");
  }

  planeImage = loadImage("Plane.png");
  if (planeImage == null) {
    println("Plane.png not found. Please make sure it's in the sketch folder.");
    planeImage = createImage(200, 100, ARGB);
    planeImage.loadPixels();
    for (int y = 0; y < 100; y++) {
      for (int x = 0; x < 200; x++) {
        if (x > 50 && x < 150 && y > 25 && y < 75) {
          planeImage.pixels[y * 200 + x] = color(255, 255, 255, 255);
        } else {
          planeImage.pixels[y * 200 + x] = color(0, 0, 0, 0);
        }
      }
    }
    planeImage.updatePixels();
  } else {
    println("Plane.png loaded successfully.");
  }

  boldFont = createFont("Georgia", 64, true);
  println("Using custom styled font for welcome screen");

  if (homeScreenImage == null) {
    println("HomePage.png not found. Please make sure it's in the sketch folder.");

    homeScreenImage = createImage(SCREENX, SCREENY, RGB);
    homeScreenImage.loadPixels();
    for (int y = 0; y < SCREENY; y++) {
      for (int x = 0; x < SCREENX; x++) {
        float gradientValue = map(y, 0, SCREENY, 50, 200);
        homeScreenImage.pixels[y * SCREENX + x] = color(gradientValue, gradientValue + 30, gradientValue + 50);
      }
    }
    homeScreenImage.updatePixels();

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

  // The logo sits 230 pixels above the middle of the home page image
  logoButtonX = SCREENX / 2 - LOGO_BUTTON_SIZE / 2;
  logoButtonY = SCREENY / 2 - LOGO_BUTTON_SIZE / 2 - 230;
  println("Logo position: " + logoButtonX + ", " + logoButtonY);
}

// Runs every frame while the intro is showing
void drawWelcomeScreen() {
  // deltaTime = seconds since the last frame, capped so a lag spike can't make things jump
  long currentTime = millis();
  deltaTime = (currentTime - lastFrameTime) / 1000.0;
  lastFrameTime = currentTime;

  deltaTime = min(deltaTime, 0.1);

  if (showWelcomeScreen) {
    // Stage 1: short pause after the logo is clicked
    if (prepareTransition) {
      transitionDelay++;

      image(homeScreenImage, 0, 0, SCREENX, SCREENY);

      if (transitionDelay >= TRANSITION_DELAY_FRAMES) {
        prepareTransition = false;
        animatingTransition = true;
        transitionDelay = 0;
      }
    }
    // Stage 2: zoom into the logo while fading out
    else if (animatingTransition) {
      background(bgColor);

      float centerX = logoButtonX + LOGO_BUTTON_SIZE/2;
      float centerY = logoButtonY + LOGO_BUTTON_SIZE/2;

      // Move the origin to the logo, scale, then move back, so the zoom is centred on it
      pushMatrix();
      translate(centerX, centerY);
      scale(zoomFactor);
      translate(-centerX, -centerY);

      tint(255, opacity);
      image(homeScreenImage, 0, 0, SCREENX, SCREENY);
      noTint();
      popMatrix();

      // Multiplying by deltaTime * 60 means "this much per frame at 60 fps"
      zoomFactor += zoomSpeed * deltaTime * 60;
      opacity -= fadeSpeed * deltaTime * 60;

      if (zoomFactor >= targetZoom || opacity <= 0) {
        animatingTransition = false;
        showPlaneFly = false;
        showAviScope = true;
        textFadingIn = true;
        zoomFactor = 1.0;
        opacity = 255;
        textAlpha = 0;
      }
    // Stage 3: the plane flies across and wipes the screen away
    } else if (showPlaneFly) {
      background(bgColor);

      float logoFade = constrain(map(eraserProgress, 0, 1, 255, 0), 0, 255);
      tint(255, logoFade);
      image(aviScopeImage, 0, 0, SCREENX, SCREENY);
      noTint();

      if (!playedPlaneSound) {
        planeFlySound.play();
        playedPlaneSound = true;
        trailPoints.clear();
      }

      // lerp moves the speed 10% closer to the target each frame, giving a smooth start
      if (planeX < 0) {
        planeSpeed = lerp(planeSpeed, planeTargetSpeed, 0.1);
      }

      float previousX = planeX;
      planeX += planeSpeed * deltaTime * 60;

      if (planeX >= 0) {
        trailPoints.add(new PVector(planeX, planeY));

        eraserProgress = constrain(map(planeX, 0, SCREENX, 0, 1.2), 0, 1);
      }

      // The trail is a ribbon that gets more see-through further from the plane
      noStroke();
      beginShape(QUAD_STRIP);
      for (int i = 0; i < trailPoints.size(); i++) {
        PVector p = trailPoints.get(i);
        float distFromPlane = planeX - p.x;
        float alpha = map(distFromPlane, 0, 400, trailOpacity, 0);
        alpha = constrain(alpha, 0, trailOpacity);

        fill(trailGold, alpha);
        vertex(p.x, p.y - trailWidth/2);
        vertex(p.x, p.y + trailWidth/2);
      }
      endShape();

      image(planeImage, planeX - 250, planeY - 200, 500, 400);

      // Keep only the newest 30 points so the list doesn't keep growing
      while (trailPoints.size() > 30) {
        trailPoints.remove(0);
      }

      // Off the right edge: show the main app and reset for next time
      if (planeX > SCREENX + 200) {
        showWelcomeScreen = false;

        if (!themeSong.isPlaying()) {
          themeSong.loop();
        }

        planeX = -200;
        playedPlaneSound = false;
        showAviScope = false;
        planeSpeed = 5;
        eraserProgress = 0;
        trailPoints.clear();
      }
    } else {
      // Otherwise we are waiting for a click
      if (showAviScope) {
        image(aviScopeImage, 0, 0, SCREENX, SCREENY);

        // Fade the text in once, then make it pulse using a sine wave
        if (textFadingIn) {
          textAlpha = min(255, textAlpha + textAlphaSpeed);
          if (textAlpha >= 255) {
            textFadingIn = false;
          }
        } else {
          textAlpha = 175 + 80 * sin(millis() * 0.005);
        }

        if (textAlpha > 0) {

          textFont(boldFont, 64);
          textAlign(CENTER, CENTER);

          String message = "Press to continue";

          // Three layers of text: dark outline, gold middle, light highlight
          fill(30, map(textAlpha, 0, 255, 0, 180));
          for (int i = -2; i <= 2; i += 2) {
            for (int j = -2; j <= 2; j += 2) {
              if (i != 0 || j != 0) {
                text(message, SCREENX/2 + i, SCREENY/2 + 250 + j);
              }
            }
          }

          pushMatrix();
          translate(SCREENX/2, SCREENY/2 + 250);
          scale(1.0, 1.05);
          fill(textGold, textAlpha);
          text(message, 0, 0);
          popMatrix();

          fill(#f0d078, map(textAlpha, 0, 255, 0, 100));
          text(message, SCREENX/2 - 1, SCREENY/2 + 249);
        }
      } else {
        image(homeScreenImage, 0, 0, SCREENX, SCREENY);
      }

      // Hand cursor over anything clickable
      if (isMouseOverLogo() && !showAviScope) {
        noFill();

        cursor(HAND);
      } else if (showAviScope) {
        cursor(HAND);
      } else {
        cursor(ARROW);
      }
    }
  }
}

// True if the mouse is inside the circle (distance from centre < radius)
boolean isMouseOverLogo() {
  float centerX = logoButtonX + LOGO_BUTTON_SIZE/2;
  float centerY = logoButtonY + LOGO_BUTTON_SIZE/2;
  float distance = dist(mouseX, mouseY, centerX, centerY);
  return distance < LOGO_BUTTON_SIZE/2;
}

// Called on every mouse click while the intro is showing
void handleWelcomeScreenClick() {
  if (showWelcomeScreen && !animatingTransition && !prepareTransition) {
    if (showAviScope) {
      showPlaneFly = true;
      buttonSound.play();
      planeX = -200;
      planeY = SCREENY/2 - 60;
      planeSpeed = 5;
      trailPoints.clear();
      eraserProgress = 0;
    } else if (isMouseOverLogo()) {
      prepareTransition = true;
      buttonSound.play();
      if (themeSong.isPlaying()) {
        themeSong.stop();
      }
      println("Logo clicked, preparing animation");
    }
  }
}
