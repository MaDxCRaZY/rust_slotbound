import io
p = r"D:\NativePort2\Slotbound\port\luck_preamble.lua"
s = io.open(p, 'r', encoding='utf-8').read()
s = s.replace("local api = {}", """local api = {}

-- ffi.new("SbPityState[1]") yields an array; the C ABI receives &array[0].
local function pity(s)
	return s[0] or s
end""")
for fn in ('SbPityReset', 'SbPityNote', 'SbPityFinish', 'SbPityEligible', 'SbPityForce', 'SbPityImport'):
    s = s.replace('function api.%s(state' % fn, 'function api.%s(_state' % fn)
adds = {
    'SbPityReset': 'function api.SbPityReset(_state)\n\tlocal state = pity(_state)',
    'SbPityNote': 'function api.SbPityNote(_state, wave, won, excluded)\n\tlocal state = pity(_state)',
    'SbPityFinish': 'function api.SbPityFinish(_state, wave)\n\tlocal state = pity(_state)',
    'SbPityEligible': 'function api.SbPityEligible(_state, wave, excluded, alreadyForced)\n\tlocal state = pity(_state)',
    'SbPityForce': 'function api.SbPityForce(_state, futureSpins, roll)\n\tlocal state = pity(_state)',
    'SbPityImport': 'function api.SbPityImport(_state, missed, pending, current, present, hadSpin, won)\n\tlocal state = pity(_state)',
}
for fn, new in adds.items():
    old = new.replace('\n\tlocal state = pity(_state)', '')
    assert old in s, fn
    s = s.replace(old, new)
io.open(p, 'w', encoding='utf-8', newline='\n').write(s)
print('patched', p)
