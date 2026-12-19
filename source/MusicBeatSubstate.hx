package;

import citro.state.CitroSubState;

/**
 * Substate with the MusicBeatState step/beat helpers.
 * CitroSubState already extends MusicBeatState, so everything is inherited.
 */
class MusicBeatSubstate extends CitroSubState {
    public function new(?color:Int = 0x0) {
        super(color);
    }
}
