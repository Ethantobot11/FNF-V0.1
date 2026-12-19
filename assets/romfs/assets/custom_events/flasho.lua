--code by SebasAgua
function mysplit (inputstr, sep)
    if sep == nil then
    sep = "%s";
    end
    local t = {};
    for str in string.gmatch(inputstr, "([^"..sep.."]+)") do
    table.insert(t, str);
    end
    return t;
    end
    
function onEvent(n,v1,v2)
local table = mysplit(v1,",");
local tabledos = mysplit(v2,",");
if n == 'flasho' then
setProperty('flas.alpha',table[2])
doTweenAlpha('flasA','flas',0,table[1],'linear')
doTweenColor('flastC','flas',tabledos[1],0.00001,'linear')
end
end

function onCreatePost()
makeLuaSprite('flas','',-20,-20)
makeGraphic('flas',1080,720,'ffffff')
scaleObject('flas',2.5,2.5)
setObjectCamera('flas','other')
setBlendMode('flas','ADD')
setProperty('flas.alpha',0)
doTweenAlpha('flast','flas',0,0.7,'linear')
addLuaSprite('flas', true);
end