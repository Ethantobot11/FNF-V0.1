package citro.backend;


class CitroSort {
	
	public static var ascending(default, null):Int = -1;

	
	public static var descending(default, null):Int = 1;

	
	public static function byValues(order:Int, x:Float, y:Float):Int {
		return x < y ? order : x > y ? -order : 0;
	}
}