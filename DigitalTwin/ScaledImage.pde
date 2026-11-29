/**
 * @brief Draws an image enlarged or shrunk on screen, fast.
 * @details Processing's image() was the reason the twin ran at about 11
 * frames per second: drawing the sheet took about 60 ms a frame on a Retina
 * Mac (Processing 4.5 draws at pixelDensity 2), even when the picture was
 * already the right size. This class rescales the image only when the image
 * or its size on screen changes, keeps it as a plain Java image at the
 * screen's own pixel size, and copies it straight to the window (about 1-2 ms).
 * Call it with no translate/scale active (screen coordinates).
 */
class ScaledImage_c {
  PImage source;
  int version = -1;
  java.awt.image.BufferedImage awt;
  PImage scaled;   // the same pixels, for renderers other than the default

  void draw(PImage img, int imgVersion, float x, float y, float w, float h) {
    draw(img, imgVersion, x, y, w, h, 1);
  }

  /**
   * @param img The image to draw (opaque: transparency is ignored).
   * @param imgVersion Change this whenever img's pixels change.
   * @param x Left edge on screen.
   * @param y Top edge on screen.
   * @param w Width on screen.
   * @param h Height on screen.
   * @param alpha 1 = opaque, less to see through it.
   */
  void draw(PImage img, int imgVersion, float x, float y, float w, float h, float alpha) {
    if (img == null || w < 1 || h < 1) return;
    Object nat = g.getNative();
    java.awt.Graphics2D g2 = nat instanceof java.awt.Graphics2D ? (java.awt.Graphics2D) nat : null;
    java.awt.geom.AffineTransform t = g2 != null ? g2.getTransform() : null;
    float sx = t != null ? (float) t.getScaleX() : pixelDensity;
    float sy = t != null ? (float) t.getScaleY() : pixelDensity;
    int pw = max(1, round(w * sx)), ph = max(1, round(h * sy));
    if (img != source || imgVersion != version || scaled == null || scaled.width != pw || scaled.height != ph) {
      scaled = img.copy();
      if (pw != img.width || ph != img.height) scaled.resize(pw, ph);
      scaled.loadPixels();
      awt = new java.awt.image.BufferedImage(pw, ph, java.awt.image.BufferedImage.TYPE_INT_RGB);
      awt.setRGB(0, 0, pw, ph, scaled.pixels, 0, pw);
      source = img;
      version = imgVersion;
    }
    if (g2 == null) {
      pushStyle();
      imageMode(CORNER);
      tint(255, 255 * alpha);
      image(scaled, x, y, w, h);
      popStyle();
      return;
    }
    java.awt.geom.Point2D p = t.transform(new java.awt.geom.Point2D.Float(x, y), null);
    java.awt.Composite savedComposite = g2.getComposite();
    g2.setTransform(new java.awt.geom.AffineTransform());
    if (alpha < 1) g2.setComposite(java.awt.AlphaComposite.getInstance(java.awt.AlphaComposite.SRC_OVER, alpha));
    g2.drawImage(awt, round((float) p.getX()), round((float) p.getY()), null);
    g2.setComposite(savedComposite);
    g2.setTransform(t);
  }
}
