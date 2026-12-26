// The welcome sequence: departure hall -> zoom into the sign -> logo -> plane fly-by.
// Timings use millis(), so it plays at the same speed on every computer.
class Intro {
  final int HALL = 0, ZOOM = 1, LOGO = 2, FLY = 3, DONE = 4;
  final float ZOOM_MS = 900, FLY_MS = 2600;

  int stage = HALL;
  int stageStart = 0;

  PImage hall, logo, plane;
  PGraphics hallBackdrop;

  // Where the home page photo is drawn, and where the round sign is inside it
  float hallScale, hallX, signX, signY, signR;

  Intro() {
    hall = loadImage("HomePage.png");
    logo = loadImage("Logo.png");
    plane = loadImage("Plane.png");

    // Keep the photo's shape: fit it to the height instead of stretching it
    hallScale = APP_H / float(hall.height);
    hallX = (APP_W - hall.width * hallScale) / 2;
    signX = hallX + 269 * hallScale;
    signY = 130 * hallScale;
    signR = 64 * hallScale;

    // A dim, blurred copy fills the sides. Made once, because blurring is slow.
    hallBackdrop = createGraphics(APP_W / 4, APP_H / 4);
    hallBackdrop.beginDraw();
    hallBackdrop.image(hall, 0, -hallBackdrop.width * 0.23, hallBackdrop.width, hallBackdrop.width);
    hallBackdrop.filter(BLUR, 3);
    hallBackdrop.noStroke();
    hallBackdrop.fill(7, 17, 31, 150);
    hallBackdrop.rect(0, 0, hallBackdrop.width, hallBackdrop.height);
    hallBackdrop.endDraw();
  }

  boolean running() {
    return stage != DONE;
  }

  void next(int newStage) {
    stage = newStage;
    stageStart = millis();
  }

  // 0 at the start of a stage, 1 at the end
  float progress(float duration) {
    return constrain((millis() - stageStart) / duration, 0, 1);
  }

  void draw() {
    if (stage == HALL) {
      drawHall();
      boolean hover = dist(mx, my, signX, signY) < signR;
      if (hover) cursor(HAND);
      noFill();
      strokeWeight(3);
      stroke(GOLD_SOFT, hover ? 255 : 90 + 80 * sin(millis() * 0.004));
      circle(signX, signY, signR * 2 + (hover ? 14 : 8));
      strokeWeight(1);
      noStroke();
      fill(BG, 200);
      rect(APP_W / 2 - 130, APP_H - 52, 260, 38, 19);
      label("Click the sign to check in", APP_W / 2, APP_H - 34, 18, TEXT, CENTER);
    } else if (stage == ZOOM) {
      float t = progress(ZOOM_MS);
      float eased = t * t;
      pushMatrix();
      translate(signX, signY);
      scale(1 + eased * 5);
      translate(-signX, -signY);
      drawHall();
      popMatrix();
      noStroke();
      fill(LOGO_NAVY, 255 * eased);
      rect(0, 0, APP_W, APP_H);
      if (t >= 1) next(LOGO);
    } else if (stage == LOGO) {
      cursor(HAND);
      drawLogo();
      float pulse = 205 + 50 * sin(millis() * 0.004);
      textFont(titleFont);
      label("Press to continue", APP_W / 2, APP_H - 90, 44, color(GOLD, int(pulse)), CENTER);
      textFont(uiFont);
    } else if (stage == FLY) {
      drawFlyBy();
    }
  }

  void drawHall() {
    background(BG);
    image(hallBackdrop, 0, 0, APP_W, APP_H);
    image(hall, hallX, 0, hall.width * hallScale, APP_H);
  }

  void drawLogo() {
    background(LOGO_NAVY);
    float size = 700;
    image(logo, (APP_W - size * logo.width / logo.height) / 2, 0, size * logo.width / logo.height, size);
  }

  // The plane crosses the screen and "wipes" the logo away, revealing the app behind it
  void drawFlyBy() {
    float t = progress(FLY_MS);
    float eased = t * t * (3 - 2 * t);             // slow, fast, slow
    float planeW = 420;
    float planeH = planeW * plane.height / plane.width;
    float x = lerp(-planeW, APP_W + 500, eased);   // nose-to-tail position (left edge)
    float y = APP_H / 2 - planeH / 2 - 60 * sin(eased * PI);

    drawApp();

    // Draw the logo only to the right of the plane
    float edge = constrain(x + planeW * 0.5, 0, APP_W);
    if (edge < APP_W) {
      clip(edge * uiScale, 0, (APP_W - edge) * uiScale + 1, APP_H * uiScale);
      drawLogo();
      noClip();
      // Soften the leading edge of the wipe
      noStroke();
      for (int i = 0; i < 20; i++) {
        fill(LOGO_NAVY, 255 * (1 - i / 20.0));
        rect(edge - (i + 1) * 4, 0, 4, APP_H);
      }
    }

    // Two soft contrails that fade out behind the plane
    strokeCap(SQUARE);  // flat ends, so the pieces join without bumps
    for (int i = 0; i < 40; i++) {
      float start = x + planeW * 0.3 - i * 22;
      float fade = 1 - i / 40.0;
      stroke(GOLD_SOFT, 170 * fade);
      strokeWeight(3 + i * 0.35);
      line(start, y + planeH * 0.62, start - 22, y + planeH * 0.62);
      stroke(GOLD_SOFT, 90 * fade);
      line(start, y + planeH * 0.78, start - 22, y + planeH * 0.78);
    }
    strokeWeight(1);
    strokeCap(ROUND);

    // A slight nose-up tilt makes it feel like it is flying
    pushMatrix();
    translate(x + planeW / 2, y + planeH / 2);
    rotate(radians(-6 * cos(eased * PI)));
    // A dark outline keeps the gold plane readable as it passes over the gold logo
    tint(BG);
    for (int i = 0; i < 8; i++) {
      image(plane, -planeW / 2 + 5 * cos(i * QUARTER_PI), -planeH / 2 + 5 * sin(i * QUARTER_PI), planeW, planeH);
    }
    noTint();
    image(plane, -planeW / 2, -planeH / 2, planeW, planeH);
    popMatrix();

    if (t >= 1) finish();
  }

  void click() {
    if (stage == HALL && dist(mx, my, signX, signY) < signR) {
      playClick();
      next(ZOOM);
    } else if (stage == LOGO) {
      playClick();
      if (!muted) planeSound.play();
      next(FLY);
    }
  }

  void skip() {
    finish();
  }

  void finish() {
    next(DONE);
    if (!themeSong.isPlaying()) themeSong.loop();
  }
}
