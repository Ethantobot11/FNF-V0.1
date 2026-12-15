package;

@:include("cJSON.h")
@:native("cJSON")
extern class CJsonNode {
    public var next:cpp.Pointer<CJsonNode>;
    public var prev:cpp.Pointer<CJsonNode>;
    public var child:cpp.Pointer<CJsonNode>;
    public var type:Int;
    public var valuestring:cpp.ConstCharStar;
    public var valueint:Int;
    public var valuedouble:Float;
    public var string:cpp.ConstCharStar;
}

@:include("cJSON.h")
@:buildXml('
<files id="haxe">
    <compilerflag value="-I${this_dir}/../include"/>
    <file name="${this_dir}/../include/cJSON.c"/>
</files>
')
extern class CJson {
    @:native("cJSON_Parse")
    public static function parse(value:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_Delete")
    public static function delete(item:cpp.Pointer<CJsonNode>):Void;

    @:native("cJSON_GetObjectItemCaseSensitive")
    public static function getItem(object:cpp.Pointer<CJsonNode>, string:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_GetArraySize")
    public static function getArraySize(array:cpp.Pointer<CJsonNode>):Int;

    @:native("cJSON_GetArrayItem")
    public static function getArrayItem(array:cpp.Pointer<CJsonNode>, index:Int):cpp.Pointer<CJsonNode>;
}
