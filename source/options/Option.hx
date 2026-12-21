package options;

import backend.ClientPrefs;

class Option {
    public var name:String;
    public var description:String;
    public var variable:String;
    public var type:String = 'bool';
    public var options:Array<String> = null;
    public var curOption:Int = 0;
    public var changeValue:Dynamic = 1;
    public var minValue:Dynamic = null;
    public var maxValue:Dynamic = null;
    public var decimals:Int = 1;
    public var scrollSpeed:Float = 50;
    public var displayFormat:String = '%v';
    public var defaultValue:Dynamic = null;
    public var onChange:Void->Void = null;

    public function new(name:String, description:String, variable:String, type:String = 'bool', ?options:Array<String> = null) {
        this.name = name;
        this.description = description;
        this.variable = variable;
        this.type = type;
        this.options = options;
        switch (type) {
            case 'bool': defaultValue = false;
            case 'int': defaultValue = 0;
            case 'float': defaultValue = 0.0;
            case 'percent':
                defaultValue = 1.0;
                changeValue = 0.1;
                minValue = 0.0;
                maxValue = 1.0;
                decimals = 1;
                displayFormat = '%v%';
            case 'string':
                defaultValue = '';
                if (options != null && options.length > 0) defaultValue = options[0];
        }
    }

    public function getValue():Dynamic {
        if (ClientPrefs.data != null && variable != null && variable.length > 0) {
            var val = Reflect.getProperty(ClientPrefs.data, variable);
            if (val != null) return val;
        }
        return defaultValue;
    }

    public function setValue(value:Dynamic):Void {
        if (ClientPrefs.data != null && variable != null && variable.length > 0) {
            Reflect.setProperty(ClientPrefs.data, variable, value);
            ClientPrefs.saveSettings(); 
        } else {
            defaultValue = value;
        }
        if (onChange != null) onChange();
    }

    public function change():Void {
        if (onChange != null) onChange();
    }
}