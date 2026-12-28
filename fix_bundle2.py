t = open('Makefile', encoding='utf-8').read()
t = t.replace('if [ ! -f ../$(TARGET)-wiiu.zip ]; then', 'if [ ! -f ../$(OUTPUT_NAME)-wiiu.zip ]; then')
open('Makefile', 'w', encoding='utf-8').write(t)
print('Done')
