package haxe3ds.applet;

import haxe3ds.types.Result;


enum abstract VoiceSelFilter(Int) {
	
	var ANY_PERCENT = 0;

	
	var LOWER_THAN_100 = 1;

	
	var LOWER_THAN_75 = 2;

	
	var LOWER_THAN_50 = 3;

	
	var LOWER_THAN_25 = 4;
}


enum VoiceSelReturnCode {
	
	UNKNOWN;

	
	INVALID_CONFIG;

	
	OUT_OF_MEMORY;

	
	NONE;

	
	SUCCESS;

	
	HOME_BUTTON;

	
	SOFTWARE_RESET;

	
	POWER_BUTTON;
}


typedef VoiceSelResult = {
	
	var filePath:String;

	
	var returnCode:VoiceSelReturnCode;

	
	var codeInt:Int;

	
	var result:Result;
}


@:cppFileCode('
#include "haxe3ds_Utils.h"
#include <3ds.h>
#include <string.h>

struct VCSELParameter {
	u32 version;

	bool homeButton;
	bool softwareReset;
	u8 padding1[6];
	u8 reserved1[24];

	u16 titleText[64];
	u32 filterFillType;
	u8 reserved2[127];

	u32 returnCode;
	u16 filePath[262];
	u8 reserved[496];
};
')
class VoiceSelector {
	
	public static inline final MAX_TITLE_LENGTH = 64;

	
	public var text = "Choose a sound.";

	
	public var filter:VoiceSelFilter = ANY_PERCENT;

	
	public var homeMenu = true;

	
	public var softwareReset:Bool;

	
	public function new() {}

	
	public function display():VoiceSelResult {
		if (text.length > MAX_TITLE_LENGTH) {
			text = text.substr(0, MAX_TITLE_LENGTH);
		}

		var ret:Result = 0;
		untyped __cpp__('
			VCSELParameter param = { 0};
			param.homeButton = this->homeMenu;
			param.softwareReset = this->softwareReset;
			param.filterFillType = this->filter;
			TRANSFER(this->text.c_str(), param.titleText);

			if R_FAILED(ret = APT_PrepareToStartLibraryApplet(APPID_SNOTE_AP)) {
				goto cleanup;
			}

			aptSetMessageCallback(NULL, &param);
			aptLaunchLibraryApplet(APPID_SNOTE_AP, (void*)&param, 0x524, 0);
			aptSetMessageCallback(NULL, NULL);

			cleanup:
		');

		return {
			result: ret,
			returnCode: switch (untyped __cpp__('param.returnCode')) {
				case -1: UNKNOWN;
				case -2: INVALID_CONFIG;
				case -3: OUT_OF_MEMORY;
				case  0: NONE;
				case  1: SUCCESS;
				case 10: HOME_BUTTON;
				case 11: SOFTWARE_RESET;
				case 12: POWER_BUTTON;
				default: UNKNOWN;
			},
			codeInt: untyped __cpp__('param.returnCode'),
			filePath: untyped __cpp__('u16ToString(param.filePath)')
		};
	}
}