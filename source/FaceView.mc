import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// The watch face: on each update it reads one snapshot and hands it to the renderer.
class FaceView extends WatchUi.WatchFace {
    (:nodemo)
    private var _provider as DataProvider = new DataProvider();
    private var _renderer as Renderer = new Renderer();

    function initialize() {
        WatchFace.initialize();
    }

    // Formats hour and minute as HH:MM with two digits each.
    static function timeText(hour as Number, minute as Number) as String {
        return hour.format("%02d") + ":" + minute.format("%02d");
    }

    (:nodemo)
    function onUpdate(dc as Graphics.Dc) as Void {
        _renderer.draw(dc, snapshot());
    }

    // Demo build only: the state "palette" shows the colour strip instead of the face.
    (:demo)
    function onUpdate(dc as Graphics.Dc) as Void {
        if (DEMO_STATE.equals("palette")) {
            PaletteStrip.draw(dc);
            return;
        }
        _renderer.draw(dc, snapshot());
    }

    (:nodemo)
    private function snapshot() as FaceData {
        return _provider.read();
    }

    // Demo build only (demo.jungle): a fixed state chosen by scripts/ciq.sh demo <state>.
    (:demo)
    private function snapshot() as FaceData {
        return DemoStates.get(DEMO_STATE);
    }
}
