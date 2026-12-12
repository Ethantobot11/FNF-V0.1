package;
import citro.CitroG;
import citro.backend.CitroColor;

class Main {
    public static function main() {
        CitroG.init("FNF 3DS Minimal", 400, 240, CitroColor.BLACK);
        CitroG.state.switchState(new TitleState());
        CitroG.run();
    }
}