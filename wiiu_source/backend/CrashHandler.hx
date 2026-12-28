package backend;

import haxe.CallStack;
import sys.io.File;
import sys.io.FileOutput;
import sys.FileSystem;
import citro.CitroG;
import citro.state.CitroState;

class CrashHandler {
    private static var baseDir:String = "fs:/vol/external01/FNF";
    private static var logsDir:String = "fs:/vol/external01/FNF/logs";
    private static var crashDir:String = "fs:/vol/external01/FNF/crash";
    private static var logPath:String = "fs:/vol/external01/FNF/logs/haxe_session.log";
    private static var crashPath:String = "fs:/vol/external01/FNF/crash/haxe_exception.log";
    private static var originalTrace:Dynamic;
    private static var logOutput:FileOutput = null;

    public static function init() {
        try {
            if (!FileSystem.isDirectory(baseDir)) FileSystem.createDirectory(baseDir);
            if (!FileSystem.isDirectory(logsDir)) FileSystem.createDirectory(logsDir);
            if (!FileSystem.isDirectory(crashDir)) FileSystem.createDirectory(crashDir);
            logOutput = File.append(logPath, false);
            logOutput.writeString("--- Citro Engine 3DS Haxe Session Started ---\n");
            logOutput.flush();
        } catch (e:Dynamic) {
            trace("CRITICAL: Failed to initialize CrashHandler files: " + e);
        }
        originalTrace = haxe.Log.trace;
        haxe.Log.trace = function(v:Dynamic, ?infos:haxe.PosInfos) {
            originalTrace(v, infos);
            var fileName = (infos != null && infos.fileName != null) ? infos.fileName : "Unknown";
            var lineNumber = (infos != null) ? infos.lineNumber : 0;
            appendGeneralLog('[HAXE LOG] [$fileName:$lineNumber]: $v\n');
        };
    }

    public static function appendGeneralLog(text:String) {
        try {
            if (logOutput != null) {
                logOutput.writeString(text);
                logOutput.flush();
            }
        } catch (e:Dynamic) {}
    }

    public static function logException(e:Dynamic, ?customMessage:String = "") {
        var stack = CallStack.toString(CallStack.exceptionStack());
        var fullLog = '\n[HAXE CRASH] $customMessage\nException: $e\nCallStack:\n$stack\n-------------------\n';
        try {
            var file = File.write(crashPath, false);
            file.writeString(fullLog);
            file.flush();
            file.close();
        } catch (err:Dynamic) {}
        appendGeneralLog(fullLog);
    }

    public static function protect(action:Void->Void, ?fallbackState:CitroState) {
        try {
            action();
        } catch (e:Dynamic) {
            logException(e, "Runtime Crash Caught!");
            if (fallbackState != null) CitroG.switchState(fallbackState);
        }
    }
}