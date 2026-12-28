-- PirsonShare: tus personajes y los datos de los addons de Pirson, para llevarlos a wow.pirson.dev o a otro ordenador.
--
-- El MISMO fichero va en todos los addons (Core/Share.lua). No se edita ahi: se cambia en el repo handbook
-- (tools/share/), se sube VERSION y tools/share/build.py lo copia. Con varios addons puestos manda la copia mas nueva.
--
-- Cada addon, al cargar sus SavedVariables:
--   PirsonShare.Register({
--       global = "GatherRadarDB",      -- su tabla de SavedVariables (de cuenta)
--       title = "Gather Radar",
--       defaults = DEFAULTS,           -- los ajustes que viajan en el codigo: estas claves, si son del mismo tipo
--       apply = ns.ApplySettings,      -- opcional, tras importar
--       export = function() return { nodes = ... } end,   -- opcional, lo demas que viaja
--       import = function(data) ... end,                  -- opcional; viene de fuera: hay que comprobarlo todo
--   })
-- y, en su panel "Acerca de", PirsonShare.Button(panel).
--
-- La ficha de cada personaje se guarda en <global>.pirsonCharacters de todos los addons a la vez: quitar uno no pierde
-- nada, y la web la lee tanto del codigo como de la carpeta WTF. Son datos del propio jugador; ningun otro nombre.
--
--   PA1:<base64 de zlib de CBOR de { v = 1, characters = { ... }, addons = { [global] = { settings = ..., ... } } }>

local VERSION = 1
local S = PirsonShare
if S and S.version >= VERSION then return end
S = S or { addons = {}, characters = {}, muted = {} }
PirsonShare = S
S.version = VERSION

local TEXTS = {
    enUS = { TITLE = "Import and export", HELP = "Your code carries your characters, with their hours played, and what you have in %s. Take it to wow.pirson.dev/tools/import, or to another computer.", MAKE = "Make my code", COPY = "Press Ctrl+C to copy it, and paste it at wow.pirson.dev/tools/import", IMPORT = "Import a code", IMPORT_TOOLTIP = "Paste the code in the box first. Its data is added to yours, and its settings replace yours.", BAD = "That is not one of these codes. Copy it whole: it starts with PA1.", DONE = "Imported: %s", NOTHING = "Your characters are up to date. The code has nothing for the addons you have here.", OLD = "This version of the game cannot make codes. wow.pirson.dev/tools/import can also read the game's folder." },
    esES = { TITLE = "Importar y exportar", HELP = "Tu código lleva tus personajes, con sus horas jugadas, y lo que tienes en %s. Llévalo a wow.pirson.dev/tools/import o a otro ordenador.", MAKE = "Crear mi código", COPY = "Pulsa Ctrl+C para copiarlo y pégalo en wow.pirson.dev/tools/import", IMPORT = "Importar un código", IMPORT_TOOLTIP = "Pega antes el código en la caja. Sus datos se suman a los tuyos y sus ajustes sustituyen a los tuyos.", BAD = "Eso no es uno de estos códigos. Cópialo entero: empieza por PA1.", DONE = "Importado: %s", NOTHING = "Tus personajes están al día. El código no trae nada para los addons que tienes aquí.", OLD = "Esta versión del juego no puede crear códigos. wow.pirson.dev/tools/import también lee la carpeta del juego." },
    deDE = { TITLE = "Importieren und exportieren", HELP = "Dein Code enthält deine Charaktere mit ihrer Spielzeit und deine Daten aus %s. Nimm ihn mit zu wow.pirson.dev/tools/import oder auf einen anderen Computer.", MAKE = "Meinen Code erstellen", COPY = "Drücke Strg+C zum Kopieren und füge ihn auf wow.pirson.dev/tools/import ein", IMPORT = "Code importieren", IMPORT_TOOLTIP = "Füge den Code zuerst in das Feld ein. Seine Daten kommen zu deinen hinzu, seine Einstellungen ersetzen deine.", BAD = "Das ist keiner dieser Codes. Kopiere ihn ganz: Er beginnt mit PA1.", DONE = "Importiert: %s", NOTHING = "Deine Charaktere sind aktuell. Der Code enthält nichts für die Addons, die du hier hast.", OLD = "Diese Spielversion kann keine Codes erstellen. wow.pirson.dev/tools/import kann auch den Spielordner lesen." },
    frFR = { TITLE = "Importer et exporter", HELP = "Votre code contient vos personnages, avec leur temps de jeu, et vos données de %s. Emportez-le sur wow.pirson.dev/tools/import ou sur un autre ordinateur.", MAKE = "Créer mon code", COPY = "Appuyez sur Ctrl+C pour le copier et collez-le sur wow.pirson.dev/tools/import", IMPORT = "Importer un code", IMPORT_TOOLTIP = "Collez d'abord le code dans le champ. Ses données s'ajoutent aux vôtres et ses réglages remplacent les vôtres.", BAD = "Ce n'est pas un de ces codes. Copiez-le en entier : il commence par PA1.", DONE = "Importé : %s", NOTHING = "Vos personnages sont à jour. Le code ne contient rien pour les addons installés ici.", OLD = "Cette version du jeu ne peut pas créer de codes. wow.pirson.dev/tools/import peut aussi lire le dossier du jeu." },
    itIT = { TITLE = "Importa ed esporta", HELP = "Il tuo codice contiene i tuoi personaggi, con le ore giocate, e i tuoi dati di %s. Portalo su wow.pirson.dev/tools/import o su un altro computer.", MAKE = "Crea il mio codice", COPY = "Premi Ctrl+C per copiarlo e incollalo su wow.pirson.dev/tools/import", IMPORT = "Importa un codice", IMPORT_TOOLTIP = "Incolla prima il codice nella casella. I suoi dati si aggiungono ai tuoi e le sue impostazioni sostituiscono le tue.", BAD = "Questo non è uno di questi codici. Copialo per intero: inizia con PA1.", DONE = "Importato: %s", NOTHING = "I tuoi personaggi sono aggiornati. Il codice non ha nulla per gli addon che hai qui.", OLD = "Questa versione del gioco non può creare codici. wow.pirson.dev/tools/import può leggere anche la cartella del gioco." },
    ptBR = { TITLE = "Importar e exportar", HELP = "Seu código leva seus personagens, com as horas jogadas, e o que você tem em %s. Leve-o para wow.pirson.dev/tools/import ou para outro computador.", MAKE = "Criar meu código", COPY = "Pressione Ctrl+C para copiar e cole em wow.pirson.dev/tools/import", IMPORT = "Importar um código", IMPORT_TOOLTIP = "Cole antes o código na caixa. Os dados dele se somam aos seus e as configurações dele substituem as suas.", BAD = "Isso não é um destes códigos. Copie inteiro: ele começa com PA1.", DONE = "Importado: %s", NOTHING = "Seus personagens estão em dia. O código não tem nada para os addons que você tem aqui.", OLD = "Esta versão do jogo não consegue criar códigos. wow.pirson.dev/tools/import também lê a pasta do jogo." },
    ruRU = { TITLE = "Импорт и экспорт", HELP = "В коде ваши персонажи с временем в игре и ваши данные из %s. Перенесите его на wow.pirson.dev/tools/import или на другой компьютер.", MAKE = "Создать мой код", COPY = "Нажмите Ctrl+C, чтобы скопировать, и вставьте на wow.pirson.dev/tools/import", IMPORT = "Импортировать код", IMPORT_TOOLTIP = "Сначала вставьте код в поле. Данные из него добавятся к вашим, а настройки заменят ваши.", BAD = "Это не такой код. Скопируйте его целиком: он начинается с PA1.", DONE = "Импортировано: %s", NOTHING = "Ваши персонажи обновлены. Для установленных здесь модификаций в коде ничего нет.", OLD = "Эта версия игры не умеет создавать коды. wow.pirson.dev/tools/import может прочитать и папку игры." },
    koKR = { TITLE = "가져오기와 내보내기", HELP = "코드에는 플레이 시간이 포함된 내 캐릭터와 %s의 데이터가 담깁니다. wow.pirson.dev/tools/import 또는 다른 컴퓨터로 가져가세요.", MAKE = "내 코드 만들기", COPY = "Ctrl+C로 복사한 뒤 wow.pirson.dev/tools/import에 붙여넣으세요", IMPORT = "코드 가져오기", IMPORT_TOOLTIP = "먼저 입력란에 코드를 붙여넣으세요. 데이터는 내 것에 더해지고 설정은 내 설정을 대체합니다.", BAD = "해당 코드가 아닙니다. 전체를 복사하세요. PA1로 시작합니다.", DONE = "가져옴: %s", NOTHING = "캐릭터가 최신 상태입니다. 여기에 있는 애드온에 해당하는 내용이 코드에 없습니다.", OLD = "이 게임 버전에서는 코드를 만들 수 없습니다. wow.pirson.dev/tools/import에서는 게임 폴더도 읽을 수 있습니다." },
    zhCN = { TITLE = "导入和导出", HELP = "你的代码包含你的角色（含游戏时间）以及 %s 中的数据。把它带到 wow.pirson.dev/tools/import 或另一台电脑。", MAKE = "生成我的代码", COPY = "按 Ctrl+C 复制，然后粘贴到 wow.pirson.dev/tools/import", IMPORT = "导入代码", IMPORT_TOOLTIP = "请先把代码粘贴到输入框。其中的数据会加入你的数据，其中的设置会替换你的设置。", BAD = "这不是此类代码。请完整复制：以 PA1 开头。", DONE = "已导入：%s", NOTHING = "你的角色已是最新。代码中没有适用于此处插件的内容。", OLD = "此游戏版本无法生成代码。wow.pirson.dev/tools/import 也可以读取游戏文件夹。" },
    zhTW = { TITLE = "匯入和匯出", HELP = "你的代碼包含你的角色（含遊戲時間）以及 %s 中的資料。把它帶到 wow.pirson.dev/tools/import 或另一台電腦。", MAKE = "產生我的代碼", COPY = "按 Ctrl+C 複製，然後貼到 wow.pirson.dev/tools/import", IMPORT = "匯入代碼", IMPORT_TOOLTIP = "請先把代碼貼到輸入框。其中的資料會加入你的資料，其中的設定會取代你的設定。", BAD = "這不是此類代碼。請完整複製：以 PA1 開頭。", DONE = "已匯入：%s", NOTHING = "你的角色已是最新。代碼中沒有適用於此處插件的內容。", OLD = "此遊戲版本無法產生代碼。wow.pirson.dev/tools/import 也可以讀取遊戲資料夾。" },
    plPL = { TITLE = "Import i eksport", HELP = "Twój kod zawiera twoje postacie z czasem gry oraz dane z: %s. Przenieś go na wow.pirson.dev/tools/import lub na inny komputer.", MAKE = "Utwórz mój kod", COPY = "Naciśnij Ctrl+C, aby skopiować, i wklej na wow.pirson.dev/tools/import", IMPORT = "Importuj kod", IMPORT_TOOLTIP = "Najpierw wklej kod do pola. Jego dane zostaną dodane do twoich, a ustawienia zastąpią twoje.", BAD = "To nie jest taki kod. Skopiuj go w całości: zaczyna się od PA1.", DONE = "Zaimportowano: %s", NOTHING = "Twoje postacie są aktualne. Kod nie ma nic dla dodatków, które masz tutaj.", OLD = "Ta wersja gry nie potrafi tworzyć kodów. wow.pirson.dev/tools/import odczyta też folder gry." },
    svSE = { TITLE = "Importera och exportera", HELP = "Din kod innehåller dina karaktärer, med speltid, och det du har i %s. Ta med den till wow.pirson.dev/tools/import eller till en annan dator.", MAKE = "Skapa min kod", COPY = "Tryck Ctrl+C för att kopiera och klistra in på wow.pirson.dev/tools/import", IMPORT = "Importera en kod", IMPORT_TOOLTIP = "Klistra först in koden i rutan. Dess data läggs till dina och dess inställningar ersätter dina.", BAD = "Det är inte en av de här koderna. Kopiera hela: den börjar med PA1.", DONE = "Importerat: %s", NOTHING = "Dina karaktärer är uppdaterade. Koden har inget för de addons du har här.", OLD = "Den här versionen av spelet kan inte skapa koder. wow.pirson.dev/tools/import kan även läsa spelets mapp." },
    noNO = { TITLE = "Importer og eksporter", HELP = "Koden din inneholder karakterene dine, med spilletid, og det du har i %s. Ta den med til wow.pirson.dev/tools/import eller til en annen datamaskin.", MAKE = "Lag koden min", COPY = "Trykk Ctrl+C for å kopiere, og lim inn på wow.pirson.dev/tools/import", IMPORT = "Importer en kode", IMPORT_TOOLTIP = "Lim først inn koden i feltet. Dataene legges til dine, og innstillingene erstatter dine.", BAD = "Det er ikke en av disse kodene. Kopier hele: den begynner med PA1.", DONE = "Importert: %s", NOTHING = "Karakterene dine er oppdatert. Koden har ingenting for addonene du har her.", OLD = "Denne versjonen av spillet kan ikke lage koder. wow.pirson.dev/tools/import kan også lese spillets mappe." },
    trTR = { TITLE = "İçe ve dışa aktar", HELP = "Kodun, oynama süreleriyle karakterlerini ve şuradaki verilerini taşır: %s. Onu wow.pirson.dev/tools/import adresine veya başka bir bilgisayara götür.", MAKE = "Kodumu oluştur", COPY = "Kopyalamak için Ctrl+C'ye bas ve wow.pirson.dev/tools/import adresine yapıştır", IMPORT = "Kod içe aktar", IMPORT_TOOLTIP = "Önce kodu kutuya yapıştır. Verileri seninkilere eklenir, ayarları seninkilerin yerine geçer.", BAD = "Bu, o kodlardan biri değil. Tamamını kopyala: PA1 ile başlar.", DONE = "İçe aktarıldı: %s", NOTHING = "Karakterlerin güncel. Kodda buradaki eklentiler için bir şey yok.", OLD = "Oyunun bu sürümü kod oluşturamıyor. wow.pirson.dev/tools/import oyun klasörünü de okuyabilir." },
    jaJP = { TITLE = "インポートとエクスポート", HELP = "コードにはプレイ時間を含むあなたのキャラクターと、%s のデータが入ります。wow.pirson.dev/tools/import や別のパソコンに持っていけます。", MAKE = "コードを作成", COPY = "Ctrl+C でコピーして wow.pirson.dev/tools/import に貼り付けてください", IMPORT = "コードをインポート", IMPORT_TOOLTIP = "先に入力欄へコードを貼り付けてください。データはあなたのものに追加され、設定は置き換えられます。", BAD = "このアドオンのコードではありません。PA1 で始まる全体をコピーしてください。", DONE = "インポートしました：%s", NOTHING = "キャラクターは最新です。ここにあるアドオン向けの内容はコードにありません。", OLD = "このバージョンのゲームではコードを作れません。wow.pirson.dev/tools/import はゲームのフォルダーも読み込めます。" },
    arSA = { TITLE = "استيراد وتصدير", HELP = "يحمل رمزك شخصياتك مع ساعات لعبها وبياناتك من %s. انقله إلى wow.pirson.dev/tools/import أو إلى حاسوب آخر.", MAKE = "إنشاء رمزي", COPY = "اضغط Ctrl+C لنسخه، ثم الصقه في wow.pirson.dev/tools/import", IMPORT = "استيراد رمز", IMPORT_TOOLTIP = "الصق الرمز في الخانة أولًا. تُضاف بياناته إلى بياناتك وتحل إعداداته محل إعداداتك.", BAD = "هذا ليس من هذه الرموز. انسخه كاملًا: يبدأ بـ PA1.", DONE = "تم الاستيراد: %s", NOTHING = "شخصياتك محدّثة. لا يحتوي الرمز على شيء للإضافات الموجودة هنا.", OLD = "هذا الإصدار من اللعبة لا يستطيع إنشاء الرموز. يستطيع wow.pirson.dev/tools/import أيضًا قراءة مجلد اللعبة." },
    hiIN = { TITLE = "आयात और निर्यात", HELP = "आपके कोड में खेले गए घंटों सहित आपके पात्र और %s का आपका डेटा होता है। इसे wow.pirson.dev/tools/import या दूसरे कंप्यूटर पर ले जाएँ।", MAKE = "मेरा कोड बनाएँ", COPY = "कॉपी करने के लिए Ctrl+C दबाएँ और wow.pirson.dev/tools/import पर चिपकाएँ", IMPORT = "कोड आयात करें", IMPORT_TOOLTIP = "पहले कोड को बॉक्स में चिपकाएँ। उसका डेटा आपके डेटा में जुड़ता है और उसकी सेटिंग्स आपकी सेटिंग्स की जगह लेती हैं।", BAD = "यह ऐसा कोड नहीं है। पूरा कॉपी करें: वह PA1 से शुरू होता है।", DONE = "आयात हुआ: %s", NOTHING = "आपके पात्र अद्यतन हैं। यहाँ के ऐडऑन के लिए कोड में कुछ नहीं है।", OLD = "खेल का यह संस्करण कोड नहीं बना सकता। wow.pirson.dev/tools/import खेल का फ़ोल्डर भी पढ़ सकता है।" },
    thTH = { TITLE = "นำเข้าและส่งออก", HELP = "โค้ดของคุณมีตัวละครพร้อมชั่วโมงที่เล่น และข้อมูลของคุณใน %s นำไปที่ wow.pirson.dev/tools/import หรือคอมพิวเตอร์เครื่องอื่น", MAKE = "สร้างโค้ดของฉัน", COPY = "กด Ctrl+C เพื่อคัดลอก แล้ววางที่ wow.pirson.dev/tools/import", IMPORT = "นำเข้าโค้ด", IMPORT_TOOLTIP = "วางโค้ดในช่องก่อน ข้อมูลจะเพิ่มเข้ากับของคุณ และการตั้งค่าจะแทนที่ของคุณ", BAD = "นี่ไม่ใช่โค้ดดังกล่าว คัดลอกทั้งหมด: ขึ้นต้นด้วย PA1", DONE = "นำเข้าแล้ว: %s", NOTHING = "ตัวละครของคุณเป็นข้อมูลล่าสุดแล้ว ไม่มีอะไรในโค้ดสำหรับแอดออนที่คุณมีที่นี่", OLD = "เกมเวอร์ชันนี้สร้างโค้ดไม่ได้ wow.pirson.dev/tools/import อ่านโฟลเดอร์ของเกมได้เช่นกัน" },
    viVN = { TITLE = "Nhập và xuất", HELP = "Mã của bạn chứa các nhân vật cùng số giờ đã chơi và dữ liệu của bạn trong %s. Hãy mang nó đến wow.pirson.dev/tools/import hoặc máy tính khác.", MAKE = "Tạo mã của tôi", COPY = "Nhấn Ctrl+C để sao chép rồi dán vào wow.pirson.dev/tools/import", IMPORT = "Nhập mã", IMPORT_TOOLTIP = "Trước tiên hãy dán mã vào ô. Dữ liệu của mã được thêm vào của bạn, còn cài đặt sẽ thay thế của bạn.", BAD = "Đó không phải là loại mã này. Hãy sao chép toàn bộ: bắt đầu bằng PA1.", DONE = "Đã nhập: %s", NOTHING = "Các nhân vật của bạn đã cập nhật. Mã không có gì cho các addon bạn có ở đây.", OLD = "Phiên bản trò chơi này không thể tạo mã. wow.pirson.dev/tools/import cũng đọc được thư mục trò chơi." },
    csCZ = { TITLE = "Import a export", HELP = "Tvůj kód obsahuje tvé postavy s odehraným časem a tvá data z: %s. Přenes ho na wow.pirson.dev/tools/import nebo na jiný počítač.", MAKE = "Vytvořit můj kód", COPY = "Stiskni Ctrl+C pro zkopírování a vlož ho na wow.pirson.dev/tools/import", IMPORT = "Importovat kód", IMPORT_TOOLTIP = "Nejdřív vlož kód do pole. Jeho data se přidají k tvým a jeho nastavení nahradí tvá.", BAD = "Tohle není takový kód. Zkopíruj ho celý: začíná na PA1.", DONE = "Importováno: %s", NOTHING = "Tvé postavy jsou aktuální. Kód nemá nic pro addony, které tu máš.", OLD = "Tato verze hry neumí vytvářet kódy. wow.pirson.dev/tools/import umí přečíst i složku hry." },
}
TEXTS.esMX = TEXTS.esES
local T = TEXTS[GetLocale()] or TEXTS.enUS
TEXTS = nil

-- Fuera de las instancias no los hay, pero dentro el juego puede dar valores secretos: no se guardan
local function Plain(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return value
end

-- ==========================================
-- LA FICHA DEL PERSONAJE
-- ==========================================
-- { name, surname (Forever), realm, class, race, female, faction, level, xp, xpMax, rested, money (cobre), ilvl, zone,
--   quests (cuantas hechas), skills = { [id] = { puntos, maximo } }, played y playedLevel (segundos),
--   levels = { [nivel] = segundos jugados al llegar a el }, seen (cuando), region, build (16001 = Forever 1.60.1) }

local SKILLS = { 129, 164, 165, 171, 182, 185, 186, 197, 202, 333, 356, 393, 755, 773, 794 }

local function Skills()
    local out = {}
    if C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID then -- Forever
        for _, id in ipairs(SKILLS) do
            local info = Plain(C_SkillInfo.GetSkillLineInfoByID(id))
            local rank = info and Plain(info.rank)
            if rank and rank > 0 then out[id] = { rank, Plain(info.maxRank) or rank } end
        end
    elseif GetProfessions then -- Mists en adelante
        for _, index in pairs({ GetProfessions() }) do
            local _, _, rank, max, _, _, id = GetProfessionInfo(index)
            if id then out[id] = { rank, max } end
        end
    elseif GetNumSkillLines and C_TradeSkillUI and C_TradeSkillUI.GetTradeSkillDisplayName then -- Era y Burning Crusade: por nombre
        local ids = {}
        for _, id in ipairs(SKILLS) do ids[C_TradeSkillUI.GetTradeSkillDisplayName(id) or id] = id end
        for i = 1, GetNumSkillLines() do
            local name, header, _, rank, _, _, max = GetSkillLineInfo(i)
            if not header and ids[name] then out[ids[name]] = { rank, max } end
        end
    end
    return out
end

-- Segundos jugados, en total y en este nivel: lo que dijo el servidor y lo que ha pasado desde entonces
local function Played()
    if not S.playedAt then return nil end
    local since = GetTime() - S.playedAt
    return math.floor(S.playedTotal + since), math.floor(S.playedLevel + since)
end

-- Solo cambia lo que el juego sepa decir ahora
function S.Save()
    local name, surname = UnitName("player")
    name = Plain(name)
    if not name or name == "" or name == UNKNOWNOBJECT then return end
    surname = Plain(surname)
    if surname == "" then surname = nil end
    local realm = GetRealmName() or ""
    local key = (surname and name .. " " .. surname or name) .. " - " .. realm
    local c = S.characters[key] or { levels = {} }
    S.characters[key] = c
    local _, class = UnitClass("player")
    local _, race = UnitRace("player")
    local _, _, _, build = GetBuildInfo()
    local quests = C_QuestLog and C_QuestLog.GetAllCompletedQuestIDs and C_QuestLog.GetAllCompletedQuestIDs()
        or GetQuestsCompleted and GetQuestsCompleted()
    local count = 0
    for _ in pairs(quests or {}) do count = count + 1 end
    local _, ilvl = nil, nil
    if GetAverageItemLevel then _, ilvl = GetAverageItemLevel() end
    local played, playedLevel = Played()
    for field, value in pairs({
        name = name, surname = surname, realm = realm, class = class, race = race, female = UnitSex("player") == 3,
        faction = UnitFactionGroup("player"), level = UnitLevel("player"), xp = UnitXP("player"), xpMax = UnitXPMax("player"),
        money = GetMoney(), ilvl = ilvl and Plain(ilvl) and math.floor(ilvl * 10) / 10, quests = count > 0 and count or nil,
        played = played, playedLevel = playedLevel, build = build, region = GetCurrentRegion and GetCurrentRegion(),
    }) do
        value = Plain(value)
        if value ~= nil then c[field] = value end
    end
    c.rested = GetXPExhaustion() or 0
    local zone = GetRealZoneText()
    if zone and zone ~= "" then c.zone = zone end
    local skills = Skills()
    if next(skills) then c.skills = skills end
    c.seen = GetServerTime()
    return c
end

-- Las de otro addon, otra cuenta u otro ordenador: de cada personaje, la vista por ultima vez
function S.Join(characters)
    if type(characters) ~= "table" or characters == S.characters then return end
    for key, c in pairs(characters) do
        if type(key) == "string" and type(c) == "table" and type(c.name) == "string" and type(c.seen) == "number" then
            local here = S.characters[key]
            local levels = type(c.levels) == "table" and c.levels or {}
            if here then
                for level, at in pairs(levels) do here.levels[level] = here.levels[level] or at end
                levels = here.levels
            end
            if not here or here.seen < c.seen then S.characters[key] = c end
            S.characters[key].levels = levels
        end
    end
end

-- El tiempo jugado solo lo sabe el servidor, y al contestar lo escribe el chat: se le tapa mientras llega
local function Unmute()
    for _, frame in ipairs(S.muted) do frame:RegisterEvent("TIME_PLAYED_MSG") end
    wipe(S.muted)
end

local function AskPlayed()
    for i = 1, NUM_CHAT_WINDOWS or 10 do
        local frame = _G["ChatFrame" .. i]
        if frame and frame:IsEventRegistered("TIME_PLAYED_MSG") then
            frame:UnregisterEvent("TIME_PLAYED_MSG")
            table.insert(S.muted, frame)
        end
    end
    RequestTimePlayed()
    C_Timer.After(10, Unmute) -- por si no contesta
end

S.frame = S.frame or CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "TIME_PLAYED_MSG", "PLAYER_LEVEL_UP", "PLAYER_LOGOUT" }) do
    S.frame:RegisterEvent(event)
end
S.frame:SetScript("OnEvent", function(_, event, a, b)
    if event == "PLAYER_ENTERING_WORLD" then
        if S.asked then return end
        S.asked = true
        C_Timer.After(5, AskPlayed)
        C_Timer.NewTicker(300, function() S.Save() end)
    elseif event == "TIME_PLAYED_MSG" then
        S.playedTotal, S.playedLevel, S.playedAt = a, b, GetTime()
        C_Timer.After(0, Unmute)
        local c = S.Save()
        if c and c.level then c.levels[c.level] = a - b end
    elseif event == "PLAYER_LEVEL_UP" then
        local total = Played()
        if total then S.playedLevel = S.playedTotal - total end
        local c = S.Save()
        if c then
            c.level = a
            if total then c.levels[a] = total end
        end
    elseif event == "PLAYER_LOGOUT" then
        S.Save()
        -- Un addon que haya rehecho su tabla (valores por defecto) la guarda igual
        for global in pairs(S.addons) do
            if type(_G[global]) == "table" then _G[global].pirsonCharacters = S.characters end
        end
    end
end)

function S.Register(info)
    local db = _G[info.global]
    S.addons[info.global] = info
    S.Join(db.pirsonCharacters)
    db.pirsonCharacters = S.characters
end

-- ==========================================
-- EL CODIGO
-- ==========================================
-- De `from`, lo que tambien esta en `shape` y es del mismo tipo, dentro de `to`
local function Copy(to, from, shape)
    for key, like in pairs(shape or {}) do
        local value = from[key]
        if type(value) == type(like) then
            if type(value) == "table" then
                to[key] = type(to[key]) == "table" and to[key] or {}
                Copy(to[key], value, like)
            else
                to[key] = value
            end
        end
    end
    return to
end

-- nil si este cliente no sabe comprimir (la web tambien lee la carpeta del juego)
function S.Code()
    local U = C_EncodingUtil
    if not (U and U.SerializeCBOR and U.CompressString and U.EncodeBase64) then return nil end
    S.Save()
    local out = { v = 1, characters = S.characters, addons = {} }
    for global, addon in pairs(S.addons) do
        local data = addon.export and addon.export() or {}
        data.settings = Copy({}, _G[global], addon.defaults)
        out.addons[global] = data
    end
    return "PA1:" .. U.EncodeBase64(U.CompressString(U.SerializeCBOR(out), Enum.CompressionMethod.Zlib))
end

-- Lo que dice un codigo, o nil si no lo es
function S.Read(text)
    local U = C_EncodingUtil
    local body = (text or ""):gsub("%s+", ""):match("^PA1:([%w+/]+=*)$")
    if not (body and U and U.DeserializeCBOR) then return nil end
    local ok, data = pcall(function()
        return U.DeserializeCBOR(U.DecompressString(U.DecodeBase64(body), Enum.CompressionMethod.Zlib))
    end)
    if ok and type(data) == "table" and data.v == 1 then return data end
end

-- Nombres de los addons que han cogido algo
function S.Import(data)
    S.Join(data.characters)
    local done = {}
    for global, addon in pairs(S.addons) do
        local theirs = type(data.addons) == "table" and data.addons[global]
        if type(theirs) == "table" then
            if type(theirs.settings) == "table" then Copy(_G[global], theirs.settings, addon.defaults) end
            if addon.import then addon.import(theirs) end
            if addon.apply then addon.apply() end
            table.insert(done, addon.title)
        end
    end
    table.sort(done)
    return done
end

-- ==========================================
-- LA VENTANA: /pirson
-- ==========================================
local WIDTH, SHOWN = 440, 10
local GOLD = "|cffffd100"

local function NewButton(parent, text, onClick, tooltip)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetText(text)
    b:SetSize(math.max(120, b:GetFontString():GetStringWidth() + 24), 22)
    b:SetScript("OnClick", onClick)
    if tooltip then
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(tooltip, nil, nil, nil, nil, true)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    return b
end

-- Tus personajes, el mas jugado primero
function S.Lines()
    local all = {}
    for _, c in pairs(S.characters) do table.insert(all, c) end
    table.sort(all, function(a, b) return (tonumber(a.played) or 0) > (tonumber(b.played) or 0) end)
    local lines = {}
    for i = 1, math.min(SHOWN, #all) do
        local c = all[i]
        local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[c.class]
        local name = c.name .. (type(c.surname) == "string" and " " .. c.surname or "")
        lines[i] = ("|c%s%s|r  %s %d%s"):format(color and color.colorStr or "ffffffff", name:gsub("|", "||"), LEVEL, tonumber(c.level) or 0,
            tonumber(c.played) and "  ·  " .. SecondsToTime(c.played, true) or "")
    end
    if #all > SHOWN then table.insert(lines, "+" .. #all - SHOWN) end
    return lines
end

local function CreateWindow()
    local w = CreateFrame("Frame", "PirsonShareWindow", UIParent, "BackdropTemplate")
    S.window = w
    w:SetSize(WIDTH, 360)
    w:SetPoint("CENTER")
    w:SetFrameStrata("DIALOG")
    w:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    w:SetBackdropColor(0.05, 0.02, 0.1, 0.95)
    w:SetBackdropBorderColor(0.77, 0.5, 0.95)
    w:SetClampedToScreen(true)
    w:SetMovable(true)
    w:EnableMouse(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    table.insert(UISpecialFrames, "PirsonShareWindow") -- Escape la cierra

    local function Text(font, point, ...)
        local fs = w:CreateFontString(nil, "OVERLAY", font)
        fs:SetPoint(point, ...)
        fs:SetWidth(WIDTH - 24)
        fs:SetJustifyH("LEFT")
        return fs
    end
    Text("GameFontNormal", "TOPLEFT", 12, -12):SetText("|cffd597ffPirson's Addons|r · " .. T.TITLE)
    local close = CreateFrame("Button", nil, w, "UIPanelCloseButton")
    close:SetSize(24, 24)
    close:SetPoint("TOPRIGHT", -3, -3)
    w.help = Text("GameFontHighlightSmall", "TOPLEFT", 12, -36)
    w.box = CreateFrame("EditBox", nil, w, "InputBoxTemplate")
    w.box:SetPoint("TOPLEFT", 18, -86)
    w.box:SetPoint("RIGHT", -12, 0)
    w.box:SetHeight(22)
    w.box:SetAutoFocus(false)
    w.box:SetScript("OnEscapePressed", w.box.ClearFocus)
    w.status = Text("GameFontNormalSmall", "TOPLEFT", 12, -142)
    w.list = Text("GameFontHighlight", "TOPLEFT", 12, -176)
    w.list:SetSpacing(3)

    -- Un codigo de decenas de miles de letras pegado en la caja congela el juego mientras lo dibuja: se juntan
    -- aparte segun llegan (todas en el mismo instante) y a la caja solo va el principio
    local letters, pastedAt = {}, nil
    w.box:SetMaxBytes(2500)
    w.box:SetScript("OnChar", function(self, letter)
        if pastedAt ~= GetTime() then
            letters, pastedAt = {}, GetTime()
            self:SetScript("OnUpdate", function()
                self:SetScript("OnUpdate", nil)
                if #letters < 2 then return end
                w.pasted = table.concat(letters)
                self:SetText(w.pasted:sub(1, 2000))
            end)
        end
        letters[#letters + 1] = letter
    end)

    local make = NewButton(w, T.MAKE, function()
        local code = S.Code()
        if not code then return w.status:SetText(T.OLD) end
        w.pasted = nil
        w.box:SetMaxBytes(0)
        w.box:SetText(code)
        w.box:SetFocus()
        w.box:HighlightText()
        w.status:SetText(T.COPY)
        w.list:SetText(table.concat(S.Lines(), "\n"))
    end)
    make:SetPoint("TOPLEFT", 12, -114)
    local import = NewButton(w, T.IMPORT, function()
        local typed = w.box:GetText()
        -- La caja solo tiene el principio de lo pegado, si no se ha cambiado
        if w.pasted and w.pasted:sub(1, 2000) == typed then typed = w.pasted end
        local data = S.Read(typed)
        if not data then return w.status:SetText(T.BAD) end
        local done = S.Import(data)
        w.pasted = nil
        w.box:SetMaxBytes(2500)
        w.box:SetText("")
        w.box:ClearFocus()
        w.status:SetText(#done > 0 and T.DONE:format(table.concat(done, ", ")) or T.NOTHING)
        w.list:SetText(table.concat(S.Lines(), "\n"))
    end, T.IMPORT_TOOLTIP)
    import:SetPoint("LEFT", make, "RIGHT", 6, 0)
    w:SetScript("OnShow", function()
        S.Save()
        local titles = {}
        for _, addon in pairs(S.addons) do table.insert(titles, addon.title) end
        table.sort(titles)
        w.help:SetText(T.HELP:format(GOLD .. table.concat(titles, ", ") .. "|r"))
        w.status:SetText("")
        w.list:SetText(table.concat(S.Lines(), "\n"))
    end)
    w:Hide()
end

function S.Open()
    if not S.window then CreateWindow() end
    S.window:SetShown(not S.window:IsShown())
end

-- Para el panel "Acerca de" de cada addon
function S.Button(panel)
    local b = NewButton(panel, T.TITLE, function() S.Open() end)
    b:SetPoint("TOPRIGHT", -16, -16)
    return b
end

S.TITLE = T.TITLE
SLASH_PIRSONSHARE1 = "/pirson"
SlashCmdList.PIRSONSHARE = function() S.Open() end
