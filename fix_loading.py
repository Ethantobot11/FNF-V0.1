#!/usr/bin/env python3
with open('source/states/LoadingState.hx', 'r') as f:
    content = f.read()

old = """        if (taskIndex < tasks.length) {
            var label = 'task $taskIndex';
            try tasks[taskIndex](label) catch (e:Dynamic) trace("preload error: " + e);
            taskIndex++;
            progress = taskIndex / tasks.length;
            statusText.text = "Loading... " + Std.int(progress * 100) + "%";
        } else if (elapsedTotal >= MIN_TIME && !finished) {"""

new = """        if (taskIndex < tasks.length) {
            var label = 'task ' + taskIndex + ' / ' + tasks.length;
            try {
                tasks[taskIndex](label);
                statusText.text = "Loading... " + Std.int(progress * 100) + "% - " + label;
            } catch (e:Dynamic) {
                trace("preload error: " + e);
                statusText.text = "Loading... " + Std.int(progress * 100) + "% - " + label + " (failed)";
            }
            taskIndex++;
            progress = taskIndex / tasks.length;
        } else if (elapsedTotal >= MIN_TIME && !finished) {"""

if old in content:
    content = content.replace(old, new)
    with open('source/states/LoadingState.hx', 'w') as f:
        f.write(content)
    print("LoadingState updated successfully")
else:
    print("Pattern not found!")
    idx = content.find('taskIndex < tasks.length')
    if idx >= 0:
        print(repr(content[idx:idx+300]))
