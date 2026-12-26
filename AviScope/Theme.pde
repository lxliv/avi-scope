// One place for every colour, so the whole app stays consistent
final color BG        = #07111F;
final color PANEL     = #0E1D33;
final color PANEL_2   = #152A47;
final color LINE      = #24395A;
final color GOLD      = #D4AF37;
final color GOLD_SOFT = #F0D078;
final color TEXT      = #F2F4F8;
final color MUTED     = #8FA3BF;
final color LOGO_NAVY = #00234D;   // matches the background of Logo.png

// A rounded card
void panel(float x, float y, float w, float h) {
  noStroke();
  fill(PANEL);
  rect(x, y, w, h, 12);
}

// Text in one call: size, colour and alignment
void label(String s, float x, float y, float size, color c, int alignX) {
  fill(c);
  textSize(size);
  textAlign(alignX, CENTER);
  text(s, x, y);
}

boolean mouseIn(float x, float y, float w, float h) {
  return mx >= x && mx <= x + w && my >= y && my <= y + h;
}
