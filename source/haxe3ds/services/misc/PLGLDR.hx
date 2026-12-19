package haxe3ds.services.misc;

import haxe3ds.types.Result;


@:cppInclude('haxe3ds_Utils.h')
@:cppNamespaceCode('
static int	plgldr_refcount;
static Handle plgldr_handle;
')
class PLGLDR {
	
	public static function init():Result {
		var result:Result = 0;
		untyped __cpp__('
			if (AtomicPostIncrement(&plgldr_refcount) == 0) {
				result = svcConnectToPort(&plgldr_handle, "plg:ldr");
			}
		');
		return result;
	}

	
	public static function exit() {
		untyped __cpp__('
			if (AtomicDecrement(&plgldr_refcount)) {
				return;
			} if (plgldr_handle) {
				svcCloseHandle(plgldr_handle);
			}
			plgldr_handle = 0;
		');
	}

	
	public static function displayMessage(title:String, message:String, result:Result = 0):Result {
		var res:Result = 0;

		untyped __cpp__('
			bool resultIsNone = result != 0;

			u32 *cmdBuf = getThreadCommandBuffer();
			cmdBuf[0] = IPC_MakeHeader(resultIsNone ? 7 : 6, resultIsNone ? 1 : 0, 4);
			if (resultIsNone) cmdBuf[1] = (u32)result;
			cmdBuf[1 + resultIsNone] = IPC_Desc_Buffer(title.length, IPC_BUFFER_R);
			cmdBuf[2 + resultIsNone] = (u32)title.c_str();
			cmdBuf[3 + resultIsNone] = IPC_Desc_Buffer(message.length, IPC_BUFFER_R);
			cmdBuf[4 + resultIsNone] = (u32)message.c_str();

			if (R_SUCCEEDED((res = svcSendSyncRequest(plgldr_handle)))) res = cmdBuf[1];
		');
		return res;
	}
}