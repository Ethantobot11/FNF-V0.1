package haxe3ds.applet;

import haxe3ds.types.Result;
import haxe3ds.services.CFG;

using StringTools;


@:cppInclude("cstring")
@:cppInclude("3ds.h")
class WebBrowser {
	
	public static inline final MAX_LENGTH:Int = 1024;

	
	public static function isRestricted():Bool {
		final config:CFGParental = CFG.parentalControlsInfo;
		if (config == null) return true;
		return config.restriction.contains(INTERNET_BROWSER);
	}

	
	public static function isURLValid(url:String):Bool {
		url = url.trim();

		if (
			url.length == 0 ||
			url.length > MAX_LENGTH ||
			!~/^(https?):\/\/([a-zA-Z0-9\-]+(\.[a-zA-Z0-9\-]+)*)(:[0-9]+)?(\/[^\s]*)?$/.match(url) ||
			url.contains("..") || url.contains("\\")
		) return false;
	
		try {
			final host:String = url.split("://")[1].split("/")[0];
			if (host.length == 0 || !host.contains(".")) return false;
		} catch(_) {
			return false;
		}
	
		return true;
	}

	
	public static function launchURL(url:String):Result {
		if (!isURLValid(url)) {
			return untyped __cpp__('MAKERESULT(RL_PERMANENT, RS_INVALIDSTATE, RM_WEB_BROWSER, RD_INVALID_ADDRESS)');
		}

		untyped __cpp__('
			size_t urlLen = url.length + 1;
			u8* buffer = (u8*)malloc(urlLen);
			if (!buffer) return MAKERESULT(RL_PERMANENT, RS_OUTOFRESOURCE, RM_WEB_BROWSER, RD_OUT_OF_MEMORY);
			memcpy(buffer, url.c_str(), urlLen);
			buffer[urlLen-1] = 0;
			aptLaunchSystemApplet(APPID_WEB, buffer, urlLen, 0);
			free(buffer);
		');

		return 0;
	}
}