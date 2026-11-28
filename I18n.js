// Lightweight UI translations. The plugin settings store a language code;
// every binding calls t(lang, key) so changing the setting re-evaluates the
// visible labels. Unknown keys fall back to English and then to the key.

var LANGUAGES = [
  { value: "en", label: "English" },
  { value: "pt-BR", label: "Português (Brasil)" },
  { value: "es", label: "Español" }
]

var STRINGS = {
  en: {
    "app.name": "LogiCenter",
    "app.tagline": "One deck for every MX device.",
    "devices.mice": "Mice",
    "devices.keyboards": "Keyboards",
    "devices.other": "Other devices",
    "devices.mouse": "Mouse",
    "devices.keyboard": "Keyboard",
    "nav.device.mouse": "Point & scroll",
    "nav.device.keyboard": "Keyboard",
    "nav.device.mouse.detail": "Sensitivity and wheel behavior",
    "nav.device.keyboard.detail": "Function keys and backlighting",
    "nav.buttons.mouse": "Buttons & actions",
    "nav.buttons.keyboard": "Keys & actions",
    "nav.buttons.detail": "Shortcuts for the way you work",
    "nav.hosts": "Easy Switch",
    "nav.hosts.detail": "Your paired computers",
    "nav.profiles": "Profiles",
    "nav.profiles.detail": "Save and restore device settings",
    "nav.advanced": "Advanced",
    "nav.advanced.detail": "Additional device controls",
    "common.refresh": "Refresh",
    "common.close": "Close",
    "common.language": "Language",
    "common.credits": "Built on MX Control by Zach Wilke",
    "settings.eyebrow": "DEVICE SETTINGS",
    "settings.noDevice": "Your Logitech devices",
    "settings.noDeviceHint": "Connect a Logitech MX mouse or keyboard to begin.",
    "settings.noResponse": "No response from the helper yet.",
    "settings.readonly": "Waiting for device access.",
    "actions.title": "Shortcuts & actions",
    "actions.intro": "Give a button a shortcut, four directional gestures, a built-in Omarchy action, or a mixed sequence. Add an app override after saving its All apps action.",
    "actions.control": "Control",
    "actions.application": "Application",
    "actions.allApps": "All apps",
    "actions.chooseControl": "Choose a button or key",
    "actions.mode.shortcut": "Shortcut / sequence",
    "actions.mode.gesture": "Directional gestures",
    "actions.mode.menu": "Omarchy menu",
    "actions.mode.command": "Omarchy command",
    "actions.mode.launch": "Launch app",
    "actions.mode.sequence": "Action sequence",
    "actions.presets": "Presets for this button",
    "actions.presetsHint": "Clicking a preset fills the fields below. Review and choose Save assignment to apply it.",
    "actions.save": "Save assignment",
    "actions.running": "Actions running",
    "actions.starts": "Starts when saved",
    "actions.edit": "Edit",
    "actions.remove": "Remove"
  },
  "pt-BR": {
    "app.name": "LogiCenter",
    "app.tagline": "Um painel para cada dispositivo MX.",
    "devices.mice": "Mouses",
    "devices.keyboards": "Teclados",
    "devices.other": "Outros dispositivos",
    "devices.mouse": "Mouse",
    "devices.keyboard": "Teclado",
    "nav.device.mouse": "Ponteiro e rolagem",
    "nav.device.keyboard": "Teclado",
    "nav.device.mouse.detail": "Sensibilidade e comportamento da roda",
    "nav.device.keyboard.detail": "Teclas de função e iluminação",
    "nav.buttons.mouse": "Botões e ações",
    "nav.buttons.keyboard": "Teclas e ações",
    "nav.buttons.detail": "Atalhos para o seu jeito de trabalhar",
    "nav.hosts": "Easy Switch",
    "nav.hosts.detail": "Computadores pareados",
    "nav.profiles": "Perfis",
    "nav.profiles.detail": "Salve e restaure as configurações",
    "nav.advanced": "Avançado",
    "nav.advanced.detail": "Controles adicionais do dispositivo",
    "common.refresh": "Atualizar",
    "common.close": "Sair",
    "common.language": "Idioma",
    "common.credits": "Baseado no MX Control de Zach Wilke",
    "settings.eyebrow": "CONFIGURAÇÕES DO DISPOSITIVO",
    "settings.noDevice": "Seus dispositivos Logitech",
    "settings.noDeviceHint": "Conecte um mouse ou teclado Logitech MX para começar.",
    "settings.noResponse": "O helper ainda não respondeu.",
    "settings.readonly": "Aguardando acesso ao dispositivo.",
    "actions.title": "Atalhos e ações",
    "actions.intro": "Dê a um botão um atalho, quatro gestos direcionais, uma ação nativa do Omarchy ou uma sequência mista. Adicione uma exceção por aplicativo depois de salvar a ação para Todos os apps.",
    "actions.control": "Controle",
    "actions.application": "Aplicativo",
    "actions.allApps": "Todos os apps",
    "actions.chooseControl": "Escolha um botão ou tecla",
    "actions.mode.shortcut": "Atalho / sequência",
    "actions.mode.gesture": "Gestos direcionais",
    "actions.mode.menu": "Menu do Omarchy",
    "actions.mode.command": "Comando do Omarchy",
    "actions.mode.launch": "Abrir aplicativo",
    "actions.mode.sequence": "Sequência de ações",
    "actions.presets": "Presets para este botão",
    "actions.presetsHint": "Clique em um preset para preencher os campos abaixo. Revise e escolha Salvar atribuição para aplicar.",
    "actions.save": "Salvar atribuição",
    "actions.running": "Ações em execução",
    "actions.starts": "Começa ao salvar",
    "actions.edit": "Editar",
    "actions.remove": "Remover"
  },
  es: {
    "app.name": "LogiCenter",
    "app.tagline": "Un panel para cada dispositivo MX.",
    "devices.mice": "Ratones",
    "devices.keyboards": "Teclados",
    "devices.other": "Otros dispositivos",
    "devices.mouse": "Ratón",
    "devices.keyboard": "Teclado",
    "nav.device.mouse": "Puntero y desplazamiento",
    "nav.device.keyboard": "Teclado",
    "nav.device.mouse.detail": "Sensibilidad y comportamiento de la rueda",
    "nav.device.keyboard.detail": "Teclas de función e iluminación",
    "nav.buttons.mouse": "Botones y acciones",
    "nav.buttons.keyboard": "Teclas y acciones",
    "nav.buttons.detail": "Atajos para tu forma de trabajar",
    "nav.hosts": "Easy Switch",
    "nav.hosts.detail": "Equipos emparejados",
    "nav.profiles": "Perfiles",
    "nav.profiles.detail": "Guarda y restaura la configuración",
    "nav.advanced": "Avanzado",
    "nav.advanced.detail": "Controles adicionales del dispositivo",
    "common.refresh": "Actualizar",
    "common.close": "Salir",
    "common.language": "Idioma",
    "common.credits": "Basado en MX Control de Zach Wilke",
    "settings.eyebrow": "CONFIGURACIÓN DEL DISPOSITIVO",
    "settings.noDevice": "Tus dispositivos Logitech",
    "settings.noDeviceHint": "Conecta un ratón o teclado Logitech MX para empezar.",
    "settings.noResponse": "El helper aún no responde.",
    "settings.readonly": "Esperando acceso al dispositivo.",
    "actions.title": "Atajos y acciones",
    "actions.intro": "Asigna a un botón un atajo, cuatro gestos direccionales, una acción nativa de Omarchy o una secuencia mixta. Añade una excepción por aplicación después de guardar la acción para Todas las apps.",
    "actions.control": "Control",
    "actions.application": "Aplicación",
    "actions.allApps": "Todas las apps",
    "actions.chooseControl": "Elige un botón o tecla",
    "actions.mode.shortcut": "Atajo / secuencia",
    "actions.mode.gesture": "Gestos direccionales",
    "actions.mode.menu": "Menú de Omarchy",
    "actions.mode.command": "Comando de Omarchy",
    "actions.mode.launch": "Abrir aplicación",
    "actions.mode.sequence": "Secuencia de acciones",
    "actions.presets": "Presets para este botón",
    "actions.presetsHint": "Haz clic en un preset para rellenar los campos. Revisa y elige Guardar asignación para aplicarlo.",
    "actions.save": "Guardar asignación",
    "actions.running": "Acciones en ejecución",
    "actions.starts": "Empieza al guardar",
    "actions.edit": "Editar",
    "actions.remove": "Eliminar"
  }
}

function languages() {
  return LANGUAGES
}

function t(lang, key, fallback) {
  var code = String(lang || "en")
  var table = STRINGS[code] || STRINGS.en
  if (table && table[key] !== undefined) return table[key]
  if (STRINGS.en[key] !== undefined) return STRINGS.en[key]
  return fallback !== undefined ? fallback : String(key)
}

function languageLabel(code) {
  var wanted = String(code || "en")
  for (var i = 0; i < LANGUAGES.length; i++) {
    if (LANGUAGES[i].value === wanted) return LANGUAGES[i].label
  }
  return LANGUAGES[0].label
}

if (typeof module !== "undefined") {
  module.exports = { languages: languages, t: t, languageLabel: languageLabel }
}
