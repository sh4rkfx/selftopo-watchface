import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

// #51-AC1 | Given a 260 × 260 drawing surface on the fēnix 7 | When the renderer switches on smoothing for the battery arc | Then it reports anti-aliasing as on
(:test)
function smoothingOnForArc(logger as Test.Logger) as Boolean {
    var dc = (Graphics.createBufferedBitmap({ :width => 260, :height => 260 }).get() as Graphics.BufferedBitmap).getDc();
    Test.assert(Renderer.smoothing(dc, true));
    Renderer.smoothing(dc, false);
    return true;
}

// #51-AC2 | Given a drawing surface without setAntiAlias | When the renderer switches on smoothing | Then it reports anti-aliasing as off and draws the arc anyway
(:test)
function smoothingWithoutSupport(logger as Test.Logger) as Boolean {
    Test.assert(!Renderer.smoothing(new FaceData(), true));
    var dc = (Graphics.createBufferedBitmap({ :width => 260, :height => 260 }).get() as Graphics.BufferedBitmap).getDc();
    new Renderer().drawWatch(dc, DemoStates.get("all"));
    return true;
}
