package options;

class GraphicsSettingsSubState extends BaseOptionsMenu {
    public function new() {
        super();
        title = 'Graphics';
        
        addOption(new Option('Anti-Aliasing', 'Smooths edges of sprites', 'antialiasing', 'bool'));
        addOption(new Option('Low Quality', 'Disables some details for performance', 'lowQuality', 'bool'));
        addOption(new Option('Shaders', 'Enables visual effects', 'shaders', 'bool'));
        addOption(new Option('FPS Counter', 'Shows frames per second', 'showFPS', 'bool'));
        
        var fpsOption = new Option('Framerate', 'Target frames per second', 'framerate', 'int');
        fpsOption.minValue = 30;
        fpsOption.maxValue = 60;
        fpsOption.changeValue = 5;
        addOption(fpsOption);
    }
}