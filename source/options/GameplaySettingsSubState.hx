package options;

class GameplaySettingsSubState extends BaseOptionsMenu {
    public function new() {
        super();
        title = 'Gameplay';
        
        addOption(new Option('Downscroll', 'Notes go down instead of up', 'downScroll', 'bool'));
        addOption(new Option('Middlescroll', 'Notes appear in center', 'middleScroll', 'bool'));
        addOption(new Option('Ghost Tapping', 'No miss when pressing without notes', 'ghostTapping', 'bool'));
        addOption(new Option('Bot Play Name', 'Display name for bot play', 'botplayName', 'string', ['Normal', 'Song Name', 'None']));
        addOption(new Option('Hitsound Volume', 'Volume of hit sounds', 'hitsoundVolume', 'percent'));
        
        var sickWindow = new Option('Sick Hit Window', 'Time window for sick rating (ms)', 'sickWindow', 'int');
        sickWindow.minValue = 15;
        sickWindow.maxValue = 45;
        sickWindow.changeValue = 5;
        addOption(sickWindow);
    }
}