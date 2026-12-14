-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- The words of the key hints (bottom right), in the player's game language (GET_CURRENT_LANGUAGE), read without any
-- native so tests/run.lua can check them. Where the game has the same word in its own text files, the game's
-- translation is used (gameLabels); every other word comes from the table of its language below, English when the
-- language is unknown. MG.Config.texts and the `texts` option of a call still win over these.

MG = MG or {}
local HintTexts = {}
MG.HintTexts = HintTexts

-- Text keys shown by the game's own labels, already translated in every language of the game:
-- HUD_INPUT2 = « Select » and IB_QUIT = « Quit », the words of the game's menus and minigames.
HintTexts.gameLabels = {
    hintSelect = 'HUD_INPUT2',
    hintExit = 'IB_QUIT',
}

-- Language ids of GET_CURRENT_LANGUAGE (0-12) and their words. Every language has every key of `en`.
HintTexts.ids = { 'en', 'fr', 'de', 'it', 'es', 'pt', 'pl', 'ru', 'ko', 'zh_tw', 'ja', 'es_mx', 'zh_cn' }

HintTexts.languages = {
    en = {
        hintCancel = 'Cancel',
        hintSpeed = 'Speed',
        hintPush = 'Push',
        hintTurn = 'Turn the dial',
        hintSelect = 'Select',
        hintCheck = 'Check',
        hintMove = 'Move',
        hintChange = 'Change',
        hintUnplug = 'Unplug',
        hintExit = 'Quit',
    },
    fr = {
        hintCancel = 'Annuler',
        hintSpeed = 'Vitesse',
        hintPush = 'Pousser',
        hintTurn = 'Tourner le cadran',
        hintSelect = 'Sélectionner',
        hintCheck = 'Vérifier',
        hintMove = 'Déplacer',
        hintChange = 'Changer',
        hintUnplug = 'Débrancher',
        hintExit = 'Quitter',
    },
    de = {
        hintCancel = 'Abbrechen',
        hintSpeed = 'Geschwindigkeit',
        hintPush = 'Drücken',
        hintTurn = 'Wählscheibe drehen',
        hintSelect = 'Auswählen',
        hintCheck = 'Prüfen',
        hintMove = 'Bewegen',
        hintChange = 'Wechseln',
        hintUnplug = 'Ausstecken',
        hintExit = 'Beenden',
    },
    it = {
        hintCancel = 'Annulla',
        hintSpeed = 'Velocità',
        hintPush = 'Spingi',
        hintTurn = 'Gira la manopola',
        hintSelect = 'Seleziona',
        hintCheck = 'Verifica',
        hintMove = 'Sposta',
        hintChange = 'Cambia',
        hintUnplug = 'Scollega',
        hintExit = 'Esci',
    },
    es = {
        hintCancel = 'Cancelar',
        hintSpeed = 'Velocidad',
        hintPush = 'Empujar',
        hintTurn = 'Girar el dial',
        hintSelect = 'Seleccionar',
        hintCheck = 'Comprobar',
        hintMove = 'Mover',
        hintChange = 'Cambiar',
        hintUnplug = 'Desconectar',
        hintExit = 'Salir',
    },
    pt = {
        hintCancel = 'Cancelar',
        hintSpeed = 'Velocidade',
        hintPush = 'Empurrar',
        hintTurn = 'Girar o disco',
        hintSelect = 'Selecionar',
        hintCheck = 'Verificar',
        hintMove = 'Mover',
        hintChange = 'Trocar',
        hintUnplug = 'Desconectar',
        hintExit = 'Sair',
    },
    pl = {
        hintCancel = 'Anuluj',
        hintSpeed = 'Prędkość',
        hintPush = 'Pchnij',
        hintTurn = 'Obróć pokrętło',
        hintSelect = 'Wybierz',
        hintCheck = 'Sprawdź',
        hintMove = 'Przesuń',
        hintChange = 'Zmień',
        hintUnplug = 'Odłącz',
        hintExit = 'Wyjdź',
    },
    ru = {
        hintCancel = 'Отмена',
        hintSpeed = 'Скорость',
        hintPush = 'Давить',
        hintTurn = 'Повернуть диск',
        hintSelect = 'Выбрать',
        hintCheck = 'Проверить',
        hintMove = 'Двигать',
        hintChange = 'Изменить',
        hintUnplug = 'Отключить',
        hintExit = 'Выход',
    },
    ko = {
        hintCancel = '취소',
        hintSpeed = '속도',
        hintPush = '밀기',
        hintTurn = '다이얼 돌리기',
        hintSelect = '선택',
        hintCheck = '확인',
        hintMove = '이동',
        hintChange = '변경',
        hintUnplug = '분리',
        hintExit = '나가기',
    },
    zh_tw = {
        hintCancel = '取消',
        hintSpeed = '速度',
        hintPush = '推進',
        hintTurn = '轉動轉盤',
        hintSelect = '選擇',
        hintCheck = '檢查',
        hintMove = '移動',
        hintChange = '切換',
        hintUnplug = '拔除',
        hintExit = '離開',
    },
    ja = {
        hintCancel = 'キャンセル',
        hintSpeed = '速度',
        hintPush = '押す',
        hintTurn = 'ダイヤルを回す',
        hintSelect = '選択',
        hintCheck = '確認',
        hintMove = '移動',
        hintChange = '変更',
        hintUnplug = '抜く',
        hintExit = '終了',
    },
    es_mx = {
        hintCancel = 'Cancelar',
        hintSpeed = 'Velocidad',
        hintPush = 'Empujar',
        hintTurn = 'Girar la perilla',
        hintSelect = 'Seleccionar',
        hintCheck = 'Verificar',
        hintMove = 'Mover',
        hintChange = 'Cambiar',
        hintUnplug = 'Desconectar',
        hintExit = 'Salir',
    },
    zh_cn = {
        hintCancel = '取消',
        hintSpeed = '速度',
        hintPush = '推进',
        hintTurn = '转动转盘',
        hintSelect = '选择',
        hintCheck = '检查',
        hintMove = '移动',
        hintChange = '切换',
        hintUnplug = '拔除',
        hintExit = '退出',
    },
}

---The key hint words of a language.
---@param languageId integer? GET_CURRENT_LANGUAGE (0-12); anything else = English
---@param gameText (fun(label: string): string?)? the game's translation of a label, nil when the game has none
---@return table<string, string>
function HintTexts.resolve(languageId, gameText)
    local code = type(languageId) == 'number' and HintTexts.ids[languageId + 1] or nil
    local own = HintTexts.languages[code] or HintTexts.languages.en
    local out = {}
    for key, english in pairs(HintTexts.languages.en) do
        out[key] = own[key] or english
    end
    if gameText then
        for key, label in pairs(HintTexts.gameLabels) do
            local text = gameText(label)
            if type(text) == 'string' and text ~= '' then
                out[key] = text
            end
        end
    end
    return out
end
