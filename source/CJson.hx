package;

@:include("cJSON.h")
@:include("cJSON_Utils.h")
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
@:include("cJSON_Utils.h")
@:buildXml('
<files id="haxe">
    <compilerflag value="-I${this_dir}/../include"/>
    <file name="${this_dir}/../include/cJSON.c"/>
    <file name="${this_dir}/../include/cJSON_Utils.c"/>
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

    @:native("cJSONUtils_GetPointer")
    public static function getPointer(object:cpp.Pointer<CJsonNode>, pointer:cpp.ConstCharStar):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_GetPointerCaseSensitive")
    public static function getPointerCaseSensitive(object:cpp.Pointer<CJsonNode>, pointer:cpp.ConstCharStar):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_GeneratePatches")
    public static function generatePatches(from:cpp.Pointer<CJsonNode>, to:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_GeneratePatchesCaseSensitive")
    public static function generatePatchesCaseSensitive(from:cpp.Pointer<CJsonNode>, to:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_AddPatchToArray")
    public static function addPatchToArray(array:cpp.Pointer<CJsonNode>, operation:cpp.ConstCharStar, path:cpp.ConstCharStar, value:cpp.Pointer<CJsonNode>):Void;

    @:native("cJSONUtils_ApplyPatches")
    public static function applyPatches(object:cpp.Pointer<CJsonNode>, patches:cpp.Pointer<CJsonNode>):Int;

    @:native("cJSONUtils_ApplyPatchesCaseSensitive")
    public static function applyPatchesCaseSensitive(object:cpp.Pointer<CJsonNode>, patches:cpp.Pointer<CJsonNode>):Int;

    @:native("cJSONUtils_MergePatch")
    public static function mergePatch(target:cpp.Pointer<CJsonNode>, patch:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_MergePatchCaseSensitive")
    public static function mergePatchCaseSensitive(target:cpp.Pointer<CJsonNode>, patch:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_GenerateMergePatch")
    public static function generateMergePatch(from:cpp.Pointer<CJsonNode>, to:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_GenerateMergePatchCaseSensitive")
    public static function generateMergePatchCaseSensitive(from:cpp.Pointer<CJsonNode>, to:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_FindPointerFromObjectTo")
    public static function findPointerFromObjectTo(object:cpp.Pointer<CJsonNode>, target:cpp.Pointer<CJsonNode>):cpp.ConstCharStar;

    @:native("cJSONUtils_SortObject")
    public static function sortObject(object:cpp.Pointer<CJsonNode>):Void;

    @:native("cJSONUtils_SortObjectCaseSensitive")
    public static function sortObjectCaseSensitive(object:cpp.Pointer<CJsonNode>):Void;
}