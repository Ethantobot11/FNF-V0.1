package citro.state;

import CrashHandler;
import citro.object.CitroObject;
import citro.object.CitroText;

class CitroState {
    public static var fpsText:CitroText;
    public var members:Array<CitroObject> = [];

    public function new() {};
    public function create() {};
    public function update(delta:Int) {}

    public function destroy() {
        for (member in members) {
            if (member != null) member.destroy();
        }
        members = [];
    }

    public function add(member:CitroObject) {
        if (member == null) return;
        if (members.indexOf(member) > -1) return;
        members.push(member);
    }

    public function insert(index:Int, member:CitroObject) {
        if (member == null) return;
        if (members.indexOf(member) > -1) return;
        members.insert(index, member);
    }

    public function remove(member:CitroObject, once:Bool = true) {
        var idx = members.indexOf(member);
        if (idx == -1) return;
        var last = members.length - 1;
        if (idx != last) {
            members[idx] = members[last];
        }
        members.pop();
    }

    public function openSubstate(substate:CitroSubState) {
        if (CitroG.substate != null) return;
        CitroG.substate = substate;
        substate.create();
    }
}
