const assert = require('node:assert/strict')
const Model = require('../Model.js')
const I18n = require('../I18n.js')
const remap = { keys: [
  { key: 0, label: 'Primary click', value: 80 },
  { key: '82', label: 'Middle button', value: 82 },
  { key: '999', label: 'New device control', value: 999 }
] }
const divert = { keys: [
  { key: 82, label: 'Middle button', value: 0 },
  { key: '195', label: 'Gesture button', value: 1 }
] }
const controls = Model.assignmentControls(remap, divert)
assert.deepEqual(controls.map(c => c.key), ['0', '82', '999', '195'])
assert.equal(controls[1].remap, remap.keys[1])
assert.equal(controls[1].divert, divert.keys[0])
assert.equal(controls[2].label, 'New device control')
assert.equal(controls[3].remap, null)
assert.deepEqual(Model.assignmentControls(null, null), [])
assert.equal(Model.assignmentControls(null, { keys: [{}, null, { key: '__proto__' }] }).length, 1)
const extras = [
  { name: 'pointer_speed', kind: 'range' },
  { name: 'report_rate', kind: 'choice' },
  { name: 'custom-remap', kind: 'map_choice' },
  { name: 'custom-lock', kind: 'multiple_toggle' }
]
assert.deepEqual(Model.remainingSettings({ settings: extras }, ['dpi']), extras)
assert.equal(Model.stepsText([
  { type: 'shortcut', shortcut: 'CTRL+c' },
  { type: 'menu', verb: 'toggle', route: 'system' },
  { type: 'command', command: 'nightlight-toggle' },
  { type: 'launch', target: 'webapp', url: 'https://example.com' }
]), 'CTRL+c\nmenu toggle system\ncommand nightlight-toggle\nlaunch webapp https://example.com')
assert.equal(Model.actionSummary({ mode: 'menu', verb: 'summon', route: 'theme' }), 'Menu · summon · theme')
assert.equal(Model.actionSummary({ mode: 'sequence', steps: [{ type: 'shortcut', shortcut: 'CTRL+c' }] }), '1 action: CTRL+c')
assert.equal(Model.controlLabel({ name: 'MX Master 4' }, { key: '416', label: 'Haptic' }), 'Actions Ring (Haptic)')
assert.equal(Model.controlLabel({ name: 'MX Master 3S' }, { key: '416', label: 'Haptic' }), 'Haptic')
const master3 = { name: 'MX Master 3', kind: 'mouse', productId: '4082' }
const master3s = { name: 'MX Master 3S', kind: 'mouse', productId: 'B034' }
const master4 = { name: 'MX Master 4', kind: 'mouse', productId: 'B042' }
for (const device of [master3, master3s]) {
  const masterControls = Model.assignmentControls(
    { keys: ['82', '83', '86', '195', '196'].map(key => ({ key, label: 'x' })) },
    { keys: ['82', '83', '86', '195', '196'].map(key => ({ key, label: 'x' })) }
  )
  assert.deepEqual(masterControls.map(c => Model.controlLabel(device, c)), ['Middle button', 'Back button', 'Forward button', 'Gesture button', 'SmartShift button'])
  assert.deepEqual(Model.controlPresets(device, { key: '195' }).map(p => p.label), ['Back', 'Next tab', 'Clipboard', 'Swipe gestures'])
  assert.equal(Model.controlPresets(device, { key: '416' }).length, 0)
}
const controls4 = Model.assignmentControls(
  { keys: ['82', '83', '86', '195', '196', '416'].map(key => ({ key, label: 'x' })) },
  { keys: ['82', '83', '86', '195', '196', '416'].map(key => ({ key, label: 'x' })) }
)
assert.deepEqual(controls4.map(c => Model.controlLabel(master4, c)), ['Middle button', 'Back button', 'Forward button', 'Gesture button', 'SmartShift button', 'Actions Ring (Haptic)'])
assert.deepEqual(Model.controlPresets(master4, { key: '416' }).map(p => p.label), ['Open Omarchy menu', 'System menu', 'Clipboard', 'Emoji'])
assert.equal(Model.controlPresets(master4, { key: '195' }).find(p => p.label === 'Swipe gestures').mode, 'gesture')
const mxKeys = { name: 'MX Keys S', kind: 'keyboard', productId: 'B35B' }
assert.equal(Model.controlLabel(mxKeys, { key: '264', label: 'Emoji' }), 'Emoji')
assert.deepEqual(Model.controlPresets(mxKeys, { key: '264' }).map(p => p.label), ['Emoji picker', 'Clipboard'])
assert.equal(Model.controlPresets(mxKeys, { key: '416' }).length, 0)

const popKeys = { name: 'POP Keys', kind: 'keyboard' }
const popIcon = { name: 'POP Icon Keys', kind: 'keyboard' }
const popIconNameOnly = { name: 'POP Icon', kind: 'unknown' }
assert.equal(Model.isKeyboard(popIconNameOnly), true)
assert.equal(Model.keyboardFamily(popIconNameOnly, { keys: [] }), 'pop')
assert.equal(Model.keyboardFamilyLabel('pop', popIconNameOnly), 'POP Icon')
const popMouse = { name: 'POP Mouse', kind: 'mouse' }
assert.equal(Model.keyboardFamily(popKeys, { keys: [] }), 'pop')
assert.equal(Model.keyboardFamilyLabel('pop', popKeys), 'POP Keys')
assert.equal(Model.keyboardFamilyLabel('pop', popIcon), 'POP Icon')
assert.equal(Model.controlLabel(popKeys, { key: '259', label: 'Dictation' }), 'Dictation')
assert.deepEqual(Model.controlPresets(popKeys, { key: '259' }).map(p => p.label), ['Dictation', 'Clipboard'])

const anywhere = { name: 'MX Anywhere 3S', kind: 'mouse' }
const ergo = { name: 'MX Ergo', kind: 'mouse' }
assert.equal(Model.controlLabel(anywhere, { key: '83', label: 'Back Button' }), 'Back button')
assert.deepEqual(Model.controlPresets(anywhere, { key: '83' }).map(p => p.label), ['Back', 'Previous tab'])
assert.equal(Model.controlLabel(ergo, { key: '237', label: 'DPI Change' }), 'DPI button')
assert.equal(Model.controlPresets(ergo, { key: '195' }).find(p => p.label === 'Swipe gestures').mode, 'gesture')
assert.equal(Model.controlPresets(anywhere, { key: '416' }).length, 0)
assert.equal(Model.mouseFamily(popMouse), 'pop')
assert.equal(Model.controlLabel(popMouse, { key: '264', label: 'Emoji' }), 'Emoji')
assert.deepEqual(Model.controlPresets(popMouse, { key: '264' }).map(p => p.label), ['Emoji picker', 'Clipboard'])
assert.equal(Model.controlLabel({ name: 'MX Keys S', kind: 'keyboard' }, { key: '436', label: 'AI' }), 'AI key')
assert.equal(Model.controlPresets({ name: 'MX Keys S', kind: 'keyboard' }, { key: '436' })[0].mode, 'menu')

assert.equal(Model.controlLabel(popKeys, { key: '260', label: 'Emoji' }), 'Emoji: heart eyes')
assert.deepEqual(Model.controlPresets(popKeys, { key: '419' }).map(p => p.label), ['Emoji picker', 'Clipboard'])
assert.equal(Model.controlLabel({ name: 'MX Keys S', kind: 'keyboard' }, { key: '285', label: 'DND' }), 'Do not disturb')
assert.deepEqual(Model.controlPresets({ name: 'MX Keys S', kind: 'keyboard' }, { key: '425' }).map(p => p.label), ['Cut', 'Copy'])
assert.deepEqual(Model.controlPresets({ name: 'MX Keys S', kind: 'keyboard' }, { key: '426' }).map(p => p.label), ['Copy', 'Paste'])
assert.deepEqual(Model.controlPresets(popKeys, { key: '259' }).map(p => p.label), ['Dictation', 'Clipboard'])

assert.equal(I18n.t('pt-BR', 'common.close'), 'Sair')
assert.equal(I18n.t('es', 'nav.profiles'), 'Ajustes guardados')
assert.equal(I18n.t('xx', 'common.close'), 'Close')
assert.equal(I18n.languages().length, 3)
const grouped = Model.deviceGroups([
  { name: 'MX Master 4', kind: 'mouse' },
  { name: 'MX Keys S', kind: 'keyboard' },
  { name: 'MX Master 3S', kind: 'mouse' }
])
assert.deepEqual(grouped.map(g => g.key), ['mice', 'keyboards'])
assert.equal(grouped[0].devices.length, 2)
assert.equal(grouped[1].devices[0].name, 'MX Keys S')
const parsedOptions = Model.parseStatus(JSON.stringify({
  ok: true, devices: [], actionOptions: { commands: [{ value: 'x', label: 'X' }], launchers: [], menuRoutes: ['root'] }
}))
assert.deepEqual(parsedOptions.actionOptions.menuRoutes, ['root'])
assert.equal(parsedOptions.actionOptions.commands[0].value, 'x')
assert.deepEqual(Model.parseStatus('{"ok":true,"devices":[]}').actionOptions, { commands: [], launchers: [], menuRoutes: [] })
console.log('Settings model checks passed')

// Pointer acceleration preferences ride along in status.json, keyed by device id.
const status = Model.parseStatus(JSON.stringify({
  ok: true, devices: [], pointer: { '748DEB1B': { acceleration: 'mac' } }, pointerRuntime: { applied: ['logitech-mx-master-3s'], error: '' }
}))
assert.equal(status.hasPointer, true)
assert.equal(Model.pointerMode(status.pointer, '748DEB1B'), 'mac')
assert.equal(Model.pointerMode(status.pointer, 'other'), 'system')
assert.equal(Model.pointerMode(null, '748DEB1B'), 'system')
assert.equal(Model.pointerAccelerated(status.pointer, '748DEB1B'), true)
assert.equal(Model.parseStatus('{"ok":true,"devices":[]}').hasPointer, false)
const patched = Model.patchPointerMode(status.pointer, 'ABC', 'mac')
assert.deepEqual(patched, { '748DEB1B': { acceleration: 'mac' }, ABC: { acceleration: 'mac' } })
assert.deepEqual(Model.patchPointerMode(patched, '748DEB1B', 'system'), { ABC: { acceleration: 'mac' } })
assert.deepEqual(status.pointer, { '748DEB1B': { acceleration: 'mac' } }, 'patch must not mutate the snapshot')
assert.equal(Model.profileAccelerated({ name: 'Work', pointer: { acceleration: 'mac' } }), true)
assert.equal(Model.profileAccelerated({ name: 'Old' }), false)
assert.ok(Model.pointerAccelHelp().indexOf('macOS') !== -1)
console.log('Pointer model checks passed')
