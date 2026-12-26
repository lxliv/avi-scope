// The bar along the top
class NavBar {
  static final int HEIGHT = 60;
  String[] names;
  float firstX = APP_W / 2 - 210;

  NavBar(String[] names) {
    this.names = names;
  }

  void draw() {
    noStroke();
    fill(PANEL);
    rect(0, 0, APP_W, HEIGHT);
    textFont(titleFont);
    label("Avi-Scope", 30, 28, 30, GOLD, LEFT);
    textFont(uiFont);
    label(muted ? "M: unmute music" : "M: mute music", APP_W - 30, 30, 13, MUTED, RIGHT);

    for (int i = 0; i < names.length; i++) {
      float x = firstX + i * 140;
      boolean active = i == currentScreen;
      boolean hover = mouseIn(x, 0, 140, HEIGHT);
      if (hover) cursor(HAND);
      label(names[i], x + 70, 30, 16, active ? GOLD : (hover ? TEXT : MUTED), CENTER);
      if (active) {
        fill(GOLD);
        rect(x + 40, HEIGHT - 4, 60, 4, 2);
      }
    }
  }

  void click() {
    for (int i = 0; i < names.length; i++) {
      if (mouseIn(firstX + i * 140, 0, 140, HEIGHT)) {
        currentScreen = i;
        playClick();
      }
    }
  }
}

// A drop-down list. Call drawBox() first and drawList() last, so the open list sits on top.
class Dropdown {
  String title;
  String[] options;
  int selected = 0;
  boolean open = false;
  float x, y, w, h = 36;

  Dropdown(String title, String[] options, float x, float y, float w) {
    this.title = title;
    this.options = options;
    this.x = x;
    this.y = y;
    this.w = w;
  }

  void drawBox() {
    boolean hover = mouseIn(x, y, w, h);
    if (hover) cursor(HAND);
    label(title, x, y - 12, 12, MUTED, LEFT);
    stroke(open || hover ? GOLD : LINE);
    fill(PANEL_2);
    rect(x, y, w, h, 8);
    label(options[selected], x + 12, y + h / 2 - 1, 15, TEXT, LEFT);
    noStroke();
    fill(GOLD);
    triangle(x + w - 24, y + 15, x + w - 12, y + 15, x + w - 18, y + 22);
  }

  void drawList() {
    if (!open) return;
    for (int i = 0; i < options.length; i++) {
      float itemY = y + h + 4 + i * h;
      boolean hover = mouseIn(x, itemY, w, h);
      if (hover) cursor(HAND);
      stroke(LINE);
      fill(hover ? LINE : PANEL_2);
      rect(x, itemY, w, h);
      label(options[i], x + 12, itemY + h / 2 - 1, 15, i == selected ? GOLD : TEXT, LEFT);
    }
  }

  // Returns true if the click chose a new option
  boolean choose() {
    for (int i = 0; open && i < options.length; i++) {
      if (mouseIn(x, y + h + 4 + i * h, w, h)) {
        selected = i;
        open = false;
        return true;
      }
    }
    return false;
  }
}

// A small label that follows the mouse
void tooltip(String s) {
  textSize(13);
  float w = textWidth(s) + 20;
  float x = constrain(mx - w / 2, 5, APP_W - w - 5);
  float y = my - 40;
  stroke(GOLD);
  fill(BG, 235);
  rect(x, y, w, 26, 6);
  label(s, x + w / 2, y + 12, 13, TEXT, CENTER);
}
