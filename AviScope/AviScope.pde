// Avi-Scope: an interactive viewer for US flight data.
//
// Where to look:
//   FlightData  loads the CSV            Stats        filtering and totals
//   Intro       the animated welcome     HomeScreen   headline numbers
//   MapScreen   the route map            StatsScreen  filters and charts
//   Charts      draws each chart type    Widgets      nav bar, dropdown, tooltip

import processing.sound.*;

// The app is designed at this size, then scaled to fit whatever screen it is on
final int APP_W = 1500;
final int APP_H = 800;
float uiScale = 1;

// Mouse position in design coordinates (use these instead of mouseX / mouseY)
float mx, my;

FlightData data;
Intro intro;
NavBar nav;
Screen[] screens;
int currentScreen = 0;

SoundFile buttonSound, themeSong, planeSound;
boolean muted = false;
PFont uiFont, titleFont;

// Every page of the app can draw itself and react to a click
abstract class Screen {
  abstract void draw();
  void click() {}
}

void settings() {
  // Shrink (never enlarge) so the window fits smaller laptop screens
  uiScale = min(1, (displayWidth - 40) / float(APP_W), (displayHeight - 120) / float(APP_H));
  size(int(APP_W * uiScale), int(APP_H * uiScale));
  smooth(8);
}

void setup() {
  surface.setTitle("Avi-Scope");
  frameRate(60);
  uiFont = createFont("Segoe UI", 48, true);
  titleFont = createFont("Georgia Bold Italic", 72, true);

  data = new FlightData("flights2k.csv");

  buttonSound = new SoundFile(this, "ButtonSoundEffect.mp3");
  themeSong = new SoundFile(this, "ThemeSong.mp3");
  planeSound = new SoundFile(this, "PlaneFly.mp3");
  buttonSound.amp(0.5);
  themeSong.amp(0.1);
  planeSound.amp(0.4);

  nav = new NavBar(new String[] {"HOME", "MAP", "STATS"});
  screens = new Screen[] {new HomeScreen(), new MapScreen(), new StatsScreen()};
  intro = new Intro();
}

void draw() {
  mx = mouseX / uiScale;
  my = mouseY / uiScale;
  scale(uiScale);
  cursor(ARROW);  // anything clickable switches this to HAND while drawing
  textFont(uiFont);

  if (intro.running()) {
    intro.draw();
  } else {
    drawApp();
  }
}

void drawApp() {
  background(BG);
  screens[currentScreen].draw();
  nav.draw();
}

void mousePressed() {
  mx = mouseX / uiScale;
  my = mouseY / uiScale;
  if (intro.running()) {
    intro.click();
  } else if (my < NavBar.HEIGHT) {
    nav.click();
  } else {
    screens[currentScreen].click();
  }
}

void keyPressed() {
  if (key == 'm' || key == 'M') {
    toggleMute();
  } else if (intro.running()) {
    intro.skip();
  }
}

void toggleMute() {
  muted = !muted;
  themeSong.amp(muted ? 0 : 0.1);
}

void playClick() {
  if (!muted) buttonSound.play();
}
