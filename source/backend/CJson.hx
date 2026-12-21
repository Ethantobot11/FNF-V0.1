package backend;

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
    @:native("cJSON_Version")
    public static function version():cpp.ConstCharStar;

    @:native("cJSON_Parse")
    public static function parse(value:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_ParseWithLength")
    public static function parseWithLength(value:String, buffer_length:Int):cpp.Pointer<CJsonNode>;

    @:native("cJSON_ParseWithOpts")
    public static function parseWithOpts(value:String, return_parse_end:cpp.Pointer<cpp.ConstCharStar>, require_null_terminated:Bool):cpp.Pointer<CJsonNode>;

    @:native("cJSON_ParseWithLengthOpts")
    public static function parseWithLengthOpts(value:String, buffer_length:Int, return_parse_end:cpp.Pointer<cpp.ConstCharStar>, require_null_terminated:Bool):cpp.Pointer<CJsonNode>;

    @:native("cJSON_Print")
    public static function print(item:cpp.Pointer<CJsonNode>):cpp.ConstCharStar;

    @:native("cJSON_PrintUnformatted")
    public static function printUnformatted(item:cpp.Pointer<CJsonNode>):cpp.Pointer<cpp.Char>;

    @:native("cJSON_PrintBuffered")
    public static function printBuffered(item:cpp.Pointer<CJsonNode>, prebuffer:Int, fmt:Bool):cpp.Pointer<cpp.Char>;

    @:native("cJSON_PrintPreallocated")
    public static function printPreallocated(item:cpp.Pointer<CJsonNode>, buffer:cpp.Pointer<cpp.Char>, length:Int, format:Bool):Bool;

    @:native("cJSON_Delete")
    public static function deleteNode(item:cpp.Pointer<CJsonNode>):Void;

    @:native("cJSON_malloc")
    public static function malloc(size:Int):cpp.Pointer<cpp.Void>;

    @:native("cJSON_free")
    public static function free(object:cpp.Pointer<cpp.Void>):Void;

    @:native("cJSON_GetArraySize")
    public static function getArraySize(array:cpp.Pointer<CJsonNode>):Int;

    @:native("cJSON_GetArrayItem")
    public static function getArrayItem(array:cpp.Pointer<CJsonNode>, index:Int):cpp.Pointer<CJsonNode>;

    @:native("cJSON_GetObjectItem")
    public static function getObjectItem(object:cpp.Pointer<CJsonNode>, string:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_GetObjectItemCaseSensitive")
    public static function getObjectItemCaseSensitive(object:cpp.Pointer<CJsonNode>, string:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_HasObjectItem")
    public static function hasObjectItem(object:cpp.Pointer<CJsonNode>, string:String):Bool;

    @:native("cJSON_GetErrorPtr")
    public static function getErrorPtr():cpp.ConstCharStar;

    @:native("cJSON_GetStringValue")
    public static function getStringValue(item:cpp.Pointer<CJsonNode>):cpp.Pointer<cpp.Char>;

    @:native("cJSON_GetNumberValue")
    public static function getNumberValue(item:cpp.Pointer<CJsonNode>):Float;

    @:native("cJSON_IsInvalid")
    public static function isInvalid(item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_IsFalse")
    public static function isFalse(item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_IsTrue")
    public static function isTrue(item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_IsBool")
    public static function isBool(item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_IsNull")
    public static function isNull(item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_IsNumber")
    public static function isNumber(item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_IsString")
    public static function isString(item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_IsArray")
    public static function isArray(item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_IsObject")
    public static function isObject(item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_IsRaw")
    public static function isRaw(item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_CreateNull")
    public static function createNull():cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateTrue")
    public static function createTrue():cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateFalse")
    public static function createFalse():cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateBool")
    public static function createBool(boolean:Bool):cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateNumber")
    public static function createNumber(num:Float):cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateString")
    public static function createString(string:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateRaw")
    public static function createRaw(raw:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateArray")
    public static function createArray():cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateObject")
    public static function createObject():cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateStringReference")
    public static function createStringReference(string:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateObjectReference")
    public static function createObjectReference(child:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateArrayReference")
    public static function createArrayReference(child:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateIntArray")
    public static function createIntArray(numbers:cpp.Pointer<Int>, count:Int):cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateFloatArray")
    public static function createFloatArray(numbers:cpp.Pointer<Float>, count:Int):cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateDoubleArray")
    public static function createDoubleArray(numbers:cpp.Pointer<Float>, count:Int):cpp.Pointer<CJsonNode>;

    @:native("cJSON_CreateStringArray")
    public static function createStringArray(strings:cpp.Pointer<cpp.ConstCharStar>, count:Int):cpp.Pointer<CJsonNode>;

    @:native("cJSON_AddItemToArray")
    public static function addItemToArray(array:cpp.Pointer<CJsonNode>, item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_AddItemToObject")
    public static function addItemToObject(object:cpp.Pointer<CJsonNode>, string:String, item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_AddItemToObjectCS")
    public static function addItemToObjectCS(object:cpp.Pointer<CJsonNode>, string:String, item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_AddItemReferenceToArray")
    public static function addItemReferenceToArray(array:cpp.Pointer<CJsonNode>, item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_AddItemReferenceToObject")
    public static function addItemReferenceToObject(object:cpp.Pointer<CJsonNode>, string:String, item:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_DetachItemViaPointer")
    public static function detachItemViaPointer(parent:cpp.Pointer<CJsonNode>, item:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSON_DetachItemFromArray")
    public static function detachItemFromArray(array:cpp.Pointer<CJsonNode>, which:Int):cpp.Pointer<CJsonNode>;

    @:native("cJSON_DeleteItemFromArray")
    public static function deleteItemFromArray(array:cpp.Pointer<CJsonNode>, which:Int):Void;

    @:native("cJSON_DetachItemFromObject")
    public static function detachItemFromObject(object:cpp.Pointer<CJsonNode>, string:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_DetachItemFromObjectCaseSensitive")
    public static function detachItemFromObjectCaseSensitive(object:cpp.Pointer<CJsonNode>, string:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_DeleteItemFromObject")
    public static function deleteItemFromObject(object:cpp.Pointer<CJsonNode>, string:String):Void;

    @:native("cJSON_DeleteItemFromObjectCaseSensitive")
    public static function deleteItemFromObjectCaseSensitive(object:cpp.Pointer<CJsonNode>, string:String):Void;

    @:native("cJSON_InsertItemInArray")
    public static function insertItemInArray(array:cpp.Pointer<CJsonNode>, which:Int, newitem:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_ReplaceItemViaPointer")
    public static function replaceItemViaPointer(parent:cpp.Pointer<CJsonNode>, item:cpp.Pointer<CJsonNode>, replacement:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_ReplaceItemInArray")
    public static function replaceItemInArray(array:cpp.Pointer<CJsonNode>, which:Int, newitem:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_ReplaceItemInObject")
    public static function replaceItemInObject(object:cpp.Pointer<CJsonNode>, string:String, newitem:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_ReplaceItemInObjectCaseSensitive")
    public static function replaceItemInObjectCaseSensitive(object:cpp.Pointer<CJsonNode>, string:String, newitem:cpp.Pointer<CJsonNode>):Bool;

    @:native("cJSON_Duplicate")
    public static function duplicate(item:cpp.Pointer<CJsonNode>, recurse:Bool):cpp.Pointer<CJsonNode>;

    @:native("cJSON_Compare")
    public static function compare(a:cpp.Pointer<CJsonNode>, b:cpp.Pointer<CJsonNode>, case_sensitive:Bool):Bool;

    @:native("cJSON_Minify")
    public static function minify(json:cpp.Pointer<cpp.Char>):Void;

    @:native("cJSON_AddNullToObject")
    public static function addNullToObject(object:cpp.Pointer<CJsonNode>, name:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_AddTrueToObject")
    public static function addTrueToObject(object:cpp.Pointer<CJsonNode>, name:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_AddFalseToObject")
    public static function addFalseToObject(object:cpp.Pointer<CJsonNode>, name:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_AddBoolToObject")
    public static function addBoolToObject(object:cpp.Pointer<CJsonNode>, name:String, boolean:Bool):cpp.Pointer<CJsonNode>;

    @:native("cJSON_AddNumberToObject")
    public static function addNumberToObject(object:cpp.Pointer<CJsonNode>, name:String, number:Float):cpp.Pointer<CJsonNode>;

    @:native("cJSON_AddStringToObject")
    public static function addStringToObject(object:cpp.Pointer<CJsonNode>, name:String, string:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_AddRawToObject")
    public static function addRawToObject(object:cpp.Pointer<CJsonNode>, name:String, raw:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_AddObjectToObject")
    public static function addObjectToObject(object:cpp.Pointer<CJsonNode>, name:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_AddArrayToObject")
    public static function addArrayToObject(object:cpp.Pointer<CJsonNode>, name:String):cpp.Pointer<CJsonNode>;

    @:native("cJSON_SetNumberHelper")
    public static function setNumberHelper(object:cpp.Pointer<CJsonNode>, number:Float):Float;

    @:native("cJSON_SetValuestring")
    public static function setValuestring(object:cpp.Pointer<CJsonNode>, valuestring:String):cpp.Pointer<cpp.Char>;

    @:native("cJSONUtils_GetPointer")
    public static function utilsGetPointer(object:cpp.Pointer<CJsonNode>, pointer:cpp.ConstCharStar):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_GetPointerCaseSensitive")
    public static function utilsGetPointerCaseSensitive(object:cpp.Pointer<CJsonNode>, pointer:cpp.ConstCharStar):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_GeneratePatches")
    public static function utilsGeneratePatches(from:cpp.Pointer<CJsonNode>, to:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_GeneratePatchesCaseSensitive")
    public static function utilsGeneratePatchesCaseSensitive(from:cpp.Pointer<CJsonNode>, to:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_AddPatchToArray")
    public static function utilsAddPatchToArray(array:cpp.Pointer<CJsonNode>, operation:cpp.ConstCharStar, path:cpp.ConstCharStar, value:cpp.Pointer<CJsonNode>):Void;

    @:native("cJSONUtils_ApplyPatches")
    public static function utilsApplyPatches(object:cpp.Pointer<CJsonNode>, patches:cpp.Pointer<CJsonNode>):Int;

    @:native("cJSONUtils_ApplyPatchesCaseSensitive")
    public static function utilsApplyPatchesCaseSensitive(object:cpp.Pointer<CJsonNode>, patches:cpp.Pointer<CJsonNode>):Int;

    @:native("cJSONUtils_MergePatch")
    public static function utilsMergePatch(target:cpp.Pointer<CJsonNode>, patch:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_MergePatchCaseSensitive")
    public static function utilsMergePatchCaseSensitive(target:cpp.Pointer<CJsonNode>, patch:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_GenerateMergePatch")
    public static function utilsGenerateMergePatch(from:cpp.Pointer<CJsonNode>, to:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_GenerateMergePatchCaseSensitive")
    public static function utilsGenerateMergePatchCaseSensitive(from:cpp.Pointer<CJsonNode>, to:cpp.Pointer<CJsonNode>):cpp.Pointer<CJsonNode>;

    @:native("cJSONUtils_FindPointerFromObjectTo")
    public static function utilsFindPointerFromObjectTo(object:cpp.Pointer<CJsonNode>, target:cpp.Pointer<CJsonNode>):cpp.ConstCharStar;

    @:native("cJSONUtils_SortObject")
    public static function utilsSortObject(object:cpp.Pointer<CJsonNode>):Void;

    @:native("cJSONUtils_SortObjectCaseSensitive")
    public static function utilsSortObjectCaseSensitive(object:cpp.Pointer<CJsonNode>):Void;
}
