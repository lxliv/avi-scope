// Landing page: what the app is and the headline numbers
class HomeScreen extends Screen {
  Summary all = new Summary("all");

  HomeScreen() {
    for (Flight f : data.flights) all.add(f);
  }

  void draw() {
    textFont(titleFont);
    label("Avi-Scope", APP_W / 2, 165, 80, GOLD, CENTER);
    textFont(uiFont);
    label("Explore US flights from " + data.dates[0] + " to " + data.dates[data.dates.length - 1],
      APP_W / 2, 240, 22, TEXT, CENTER);

    card(0, nfc(all.flights), "flights");
    card(1, nfc(data.cities.size()), "airports");
    card(2, nfc(all.cancelled), "cancelled");
    card(3, nf(all.averageDelay(), 0, 1) + " min", "average arrival delay");

    link(APP_W / 2 - 250, "Open the route map", 1);
    link(APP_W / 2 + 10, "Explore the statistics", 2);
  }

  void card(int i, String value, String caption) {
    float x = 140 + i * 310;
    panel(x, 320, 290, 160);
    label(value, x + 145, 385, 46, TEXT, CENTER);
    label(caption, x + 145, 440, 16, MUTED, CENTER);
  }

  void link(float x, String text, int target) {
    boolean hover = mouseIn(x, 560, 240, 56);
    if (hover) cursor(HAND);
    stroke(GOLD);
    fill(hover ? GOLD : BG);
    rect(x, 560, 240, 56, 28);
    label(text, x + 120, 587, 17, hover ? BG : GOLD, CENTER);
  }

  void click() {
    for (int i = 0; i < 2; i++) {
      if (mouseIn(APP_W / 2 - 250 + i * 260, 560, 240, 56)) {
        currentScreen = i + 1;
        playClick();
      }
    }
  }
}
