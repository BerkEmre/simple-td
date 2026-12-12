extends Node

signal locale_changed(new_locale: String)

const SETTINGS_PATH := "user://settings.cfg"
const SUPPORTED_LOCALES := ["tr", "en"]

var _current_locale := "en"

const TRANSLATIONS := {
	"tr": {
		"MENU_SUBTITLE": "KULE SAVUNMA",
		"MENU_NEW_GAME": "Yeni Oyun",
		"MENU_TOWERS": "Kuleler",
		"MENU_TUTORIAL": "Nasıl Oynanır",
		"MENU_LANGUAGE": "Dil: Türkçe",
		"LANG_SHORT": "TR",
		"HUD_LIVES": "Can: %d",
		"HUD_GOLD": "Altın: %d",
		"HUD_WAVE": "Dalga: %d",
		"HUD_AUTO_ON": "Oto: Açık",
		"HUD_AUTO_OFF": "Oto: Kapalı",
		"HUD_WAVE_ACTIVE": "Dalga Sürüyor...",
		"HUD_NEXT_WAVE": "Sonraki Dalga (%ds)",
		"HUD_START_WAVE": "Dalga Başlat",
		"GAME_OVER": "OYUN BİTTİ",
		"GAME_OVER_WAVE": "Ulaşılan Dalga: %d",
		"PLAY_AGAIN": "Tekrar Oyna",
		"CONTINUE_WATCH_AD": "Reklam İzle (+20 Can)",
		"STATUS_REVIVED": "20 can ile devam ediliyor!",
		"STATUS_CLEAR_CONFIRM": "Engeli kaldırmak için tekrar dokun (-%dg)",
		"STATUS_CLEAR_NEED_GOLD": "Engeli kaldırmak için %dg gerekli!",
		"STATUS_CLEARED": "Engel kaldırıldı! (-%dg)",
		"STATUS_NOT_ENOUGH_GOLD": "Yetersiz altın! (%dg gerekli)",
		"STATUS_PATH_BLOCKED": "Yol tamamen kapatılamaz!",
		"STATUS_UPGRADE_NEED_GOLD": "Geliştirme için %dg gerekli!",
		"STATUS_BOSS_INCOMING": "Dikkat! Dalga %d: BOSS geliyor!",
		"STATUS_BOMBER_INCOMING": "Dikkat! Dalga %d: Bombacı düşman geliyor!",
		"STATUS_TOWER_DESTROYED": "Patlama! Bombacı bir kuleyi yok etti!",
		"STATUS_WAVE_CLEARED_MINER": "Dalga %d temizlendi! +%dg bonus (+%dg Miner)",
		"STATUS_WAVE_CLEARED": "Dalga %d temizlendi! +%dg bonus",
		"BTN_UPGRADE": "Geliştir",
		"BTN_MAX": "Maks.",
		"BTN_SELL": "Sat",
		"BTN_TARGET": "Hedef",
		"TRASH_CANCEL": "İptal etmek için bırak",
		"TARGET_FIRST": "İlk",
		"TARGET_LAST": "Son",
		"TARGET_CLOSEST": "En Yakın",
		"TARGET_WEAKEST": "En Güçsüz",
		"LVL_SHORT": "Sv.%d",
		"STAT_WAVE_GOLD": "Tur: +%dg",
		"STAT_AUTO": "Otomatik",
		"STAT_GOLD": "Altın",
		"STAT_DAMAGE": "Hasar: %d",
		"STAT_SPLASH": "Alan: %d",
		"STAT_RANGE": "Menzil: %d",
		"STAT_SLOW": "Yavaş: %%%d",
		"STAT_RATE": "Hız: %.1f/s",
		"STAT_CHAIN": "Zincir: +%d",
		"STAT_PIERCE": "Delici Lazer",
		"STAT_SIZE_2X2": "Boyut: 2x2",
		"INFO_DAMAGE_SPLASH": "Hasar: %d | Alan: %d",
		"INFO_DAMAGE_CHAIN": "Hasar: %d | +%d Zincir",
		"INFO_SLOW_SPLASH": "Yavaş: %%%d | Alan: %d",
		"INFO_DAMAGE_PIERCE": "Hasar: %d | Delici",
		"INFO_DAMAGE_2X2": "Hasar: %d | 2x2",
		"DESC_PULSE": "Dengeli hız ve hasar",
		"DESC_SNIPER": "Uzun menzil, yüksek hasar",
		"DESC_FROST": "Düşmanları yavaşlatır",
		"DESC_MINER": "Her tur altın üretir",
		"DESC_SMASH": "Alan hasarı vurur",
		"DESC_VOLT": "En yakın 3 düşmana elektrik sıçratır",
		"DESC_CRYO": "Alan (splash) yavaşlatma uygular",
		"DESC_TITAN": "2x2 dev kule, dev menzil ve hasar",
		"DESC_LASER": "Düşmanları delen uzun menzilli lazer",
		"DESC_GATLING": "Kısa menzil, makineli tüfek gibi seri atış",
		"TUT_HEADER": "NASIL OYNANIR",
		"TUT_MENU": "Menü",
		"TUT_BACK": "Geri",
		"TUT_NEXT": "İleri",
		"TUT_START": "Oyuna Başla",
		"TUT_P1_TITLE": "Kule Yerleştirme",
		"TUT_P1_BODY": "• Alt bardan bir kule seç ve haritada boş bir kareye dokun.\n• 100g altınla başlarsın; düşmanlar ve dalgalar altın kazandırır.\n• Yerleşmiş bir kuleye dokunarak onu geliştirebilir (maks. Sv.5) veya %70 iade ile satabilirsin.",
		"TUT_P2_TITLE": "Yol Belirleme",
		"TUT_P2_BODY": "• Düşmanlar Başlangıç'tan (Spawn) Hedef'e (Goal) en kısa yolu izler.\n• Kuleleri stratejik koyarak düşman yolunu uzatabilir ve labirent kurabilirsin.\n• Yolu tamamen kapatamazsın — en az bir açık geçit kalmalıdır!",
		"TUT_P3_TITLE": "Engelleri Kaldırma",
		"TUT_P3_BODY": "• Haritadaki taş engeller kule koymanı ve yol açmanı engeller.\n• Bir engele ilk dokunuş onu seçer, ikinci dokunuş 30g karşılığında kaldırır.\n• Engelleri temizleyerek daha uzun ve etkili labirentler kurabilirsin.",
		"TUT_P4_TITLE": "Kule Özellikleri",
		"TUT_P4_BODY": "Her kulenin farklı bir rolü vardır:",
		"TUT_P5_TITLE": "Dalgalar ve İpuçları",
		"TUT_P5_BODY": "• Hazır olduğunda 'Dalga Başlat'a dokun veya 'Oto' modu aç.\n• Sağ üstteki 1x / 2x butonuyla oyun hızını değiştirebilirsin.\n• Her 10. dalgada güçlü bir BOSS gelir — Frost ile yavaşlatıp Rail ile vur!",
		"TUT_P6_TITLE": "Hedefleme, Zorluk ve Rekorlar",
		"TUT_P6_BODY": "• Bir kuleye dokunup 'Hedef' butonuyla İlk, Son, En Yakın veya En Güçsüz düşmanı seçebilirsin.\n• Sağ üstteki '||' butonuyla oyunu duraklatıp yeniden başlatabilir veya ana menüye dönebilirsin.\n• 4 zorluk seviyesi (1x, 1.5x, 2x, 2.5x) için en yüksek dalga rekorların ayrı ayrı kaydedilir.",
		"TUT_SPAWN": "BAŞLANGIÇ",
		"TUT_GOAL": "HEDEF",
		"TUT_TAP": "Dokun",
		"TUT_TAP_TWICE": "2x Dokun (-30g)",
		"TUT_CLEARED": "Açıldı!",
		"TUT_TOWER_PULSE": "Dengeli hız ve hasar • 25g",
		"TUT_TOWER_RAIL": "Çok uzun menzil, yüksek hasar • 50g",
		"TUT_TOWER_FROST": "Düşmanları %45 yavaşlatır • 40g",
		"TUT_TOWER_MINER": "Her dalga +15g altın üretir • 45g",
		"TUT_TOWER_SMASH": "Alan (splash) hasarı vurur • 60g",
		"TUT_TOWER_VOLT": "En yakın 3 düşmana elektrik sıçratır • 55g",
		"TUT_TOWER_CRYO": "Alan (splash) yavaşlatma uygular • 55g",
		"TUT_TOWER_TITAN": "2x2 yer kaplar, çok yüksek hasar • 110g",
		"TUT_TOWER_LASER": "Düşmanların içinden geçen lazer • 65g",
		"TUT_TOWER_GATLING": "Kısa menzil, çok seri atış • 45g",
		"DIFF_TITLE": "ZORLUK SEÇİMİ",
		"DIFF_SUBTITLE": "Düşman güçlenme katsayısını seç",
		"DIFF_EASY": "Kolay (1x)",
		"DIFF_EASY_DESC": "Standart düşman canı (1x)",
		"DIFF_NORMAL": "Normal (1.5x)",
		"DIFF_NORMAL_DESC": "Düşmanlar 1.5 kat güçlü (1.5x)",
		"DIFF_HARD": "Zor (2x)",
		"DIFF_HARD_DESC": "Düşmanlar 2 kat güçlü (2x)",
		"DIFF_IMPOSSIBLE": "İmkansız (2.5x)",
		"DIFF_IMPOSSIBLE_DESC": "Düşmanlar 2.5 kat güçlü (2.5x)",
		"DIFF_CANCEL": "İptal",
		"PAUSE_TITLE": "OYUN DURAKLATILDI",
		"PAUSE_HIGH_SCORE": "%s — En Yüksek: Dalga %d",
		"PAUSE_RESUME": "Devam Et",
		"PAUSE_RESTART": "Yeniden Başlat",
		"PAUSE_MAIN_MENU": "Ana Menü",
		"CONFIRM_YES": "Evet",
		"CONFIRM_CANCEL": "İptal",
		"CONFIRM_SELL_TITLE": "KULEYİ SAT",
		"CONFIRM_SELL_MSG": "Bu kuleyi +%dg karşılığında satmak istediğine emin misin?",
		"CONFIRM_RESTART_TITLE": "YENİDEN BAŞLAT",
		"CONFIRM_RESTART_MSG": "Mevcut Dalga: %d\nOyunu bırakıp yeniden başlatmak istediğine emin misin?",
		"CONFIRM_MENU_TITLE": "ANA MENÜYE DÖN",
		"CONFIRM_MENU_MSG": "Mevcut Dalga: %d\nOyunu bırakıp ana menüye dönmek istediğine emin misin?",
		"HIGH_SCORES_TITLE": "EN YÜKSEK DALGA",
		"HIGH_SCORE_ENTRY": "%s: %d",
		"TOWERS_TITLE": "KULELER",
		"TOWERS_SUBTITLE": "Oyuna gireceğin kuleleri seç (%d/%d)",
		"TOWERS_MIN_ONE": "En az 1 kule seçili olmalı!",
		"TOWERS_MAX_REACHED": "En fazla 5 kule seçebilirsin!",
		"TOWERS_DEFAULT": "Varsayılan",
		"TOWERS_DONE": "Tamam",
	},
	"en": {
		"MENU_SUBTITLE": "TOWER DEFENSE",
		"MENU_NEW_GAME": "New Game",
		"MENU_TOWERS": "Towers",
		"MENU_TUTORIAL": "How to Play",
		"MENU_LANGUAGE": "Language: English",
		"LANG_SHORT": "EN",
		"HUD_LIVES": "Lives: %d",
		"HUD_GOLD": "Gold: %d",
		"HUD_WAVE": "Wave: %d",
		"HUD_AUTO_ON": "Auto: On",
		"HUD_AUTO_OFF": "Auto: Off",
		"HUD_WAVE_ACTIVE": "Wave Active...",
		"HUD_NEXT_WAVE": "Next Wave (%ds)",
		"HUD_START_WAVE": "Start Wave",
		"GAME_OVER": "GAME OVER",
		"GAME_OVER_WAVE": "Wave Reached: %d",
		"PLAY_AGAIN": "Play Again",
		"CONTINUE_WATCH_AD": "Watch Ad (+20 Lives)",
		"STATUS_REVIVED": "Revived with 20 lives!",
		"STATUS_CLEAR_CONFIRM": "Tap again to clear obstacle (-%dg)",
		"STATUS_CLEAR_NEED_GOLD": "Need %dg to clear obstacle!",
		"STATUS_CLEARED": "Obstacle cleared! (-%dg)",
		"STATUS_NOT_ENOUGH_GOLD": "Not enough gold! (Need %dg)",
		"STATUS_PATH_BLOCKED": "Path cannot be completely blocked!",
		"STATUS_UPGRADE_NEED_GOLD": "Need %dg to upgrade!",
		"STATUS_BOSS_INCOMING": "Warning! Wave %d: BOSS incoming!",
		"STATUS_BOMBER_INCOMING": "Warning! Wave %d: Bomber enemy incoming!",
		"STATUS_TOWER_DESTROYED": "Explosion! A Bomber destroyed a tower!",
		"STATUS_WAVE_CLEARED_MINER": "Wave %d cleared! +%dg bonus (+%dg Miner)",
		"STATUS_WAVE_CLEARED": "Wave %d cleared! +%dg bonus",
		"BTN_UPGRADE": "Upgrade",
		"BTN_MAX": "Max",
		"BTN_SELL": "Sell",
		"BTN_TARGET": "Target",
		"TRASH_CANCEL": "Drop to cancel",
		"TARGET_FIRST": "First",
		"TARGET_LAST": "Last",
		"TARGET_CLOSEST": "Closest",
		"TARGET_WEAKEST": "Weakest",
		"LVL_SHORT": "Lv.%d",
		"STAT_WAVE_GOLD": "Wave: +%dg",
		"STAT_AUTO": "Passive",
		"STAT_GOLD": "Gold",
		"STAT_DAMAGE": "Dmg: %d",
		"STAT_SPLASH": "Splash: %d",
		"STAT_RANGE": "Range: %d",
		"STAT_SLOW": "Slow: %d%%",
		"STAT_RATE": "Rate: %.1f/s",
		"STAT_CHAIN": "Chain: +%d",
		"STAT_PIERCE": "Piercing",
		"STAT_SIZE_2X2": "Size: 2x2",
		"INFO_DAMAGE_SPLASH": "Dmg: %d | Splash: %d",
		"INFO_DAMAGE_CHAIN": "Dmg: %d | +%d Chain",
		"INFO_SLOW_SPLASH": "Slow: %d%% | Splash: %d",
		"INFO_DAMAGE_PIERCE": "Dmg: %d | Pierce",
		"INFO_DAMAGE_2X2": "Dmg: %d | 2x2",
		"DESC_PULSE": "Balanced speed and damage",
		"DESC_SNIPER": "Long range, high damage",
		"DESC_FROST": "Slows enemies down",
		"DESC_MINER": "Generates gold each wave",
		"DESC_SMASH": "Deals splash damage",
		"DESC_VOLT": "Chains lightning to 3 nearby enemies",
		"DESC_CRYO": "Applies area splash slow",
		"DESC_TITAN": "2x2 heavy tower, huge range & damage",
		"DESC_LASER": "Long-range piercing laser beam",
		"DESC_GATLING": "Short range, rapid machine-gun fire",
		"TUT_HEADER": "HOW TO PLAY",
		"TUT_MENU": "Menu",
		"TUT_BACK": "Back",
		"TUT_NEXT": "Next",
		"TUT_START": "Start Game",
		"TUT_P1_TITLE": "Placing Towers",
		"TUT_P1_BODY": "• Pick a tower from the bottom bar and tap an empty grid cell.\n• You start with 100g; defeated enemies and cleared waves grant gold.\n• Tap a placed tower to upgrade it (max Lv.5) or sell it for a 70% refund.",
		"TUT_P2_TITLE": "Shaping the Path",
		"TUT_P2_BODY": "• Enemies always take the shortest path from Spawn to Goal.\n• Place towers strategically to bend and lengthen their route into a maze.\n• You cannot completely block the path — at least one route must stay open!",
		"TUT_P3_TITLE": "Clearing Obstacles",
		"TUT_P3_BODY": "• Stone obstacles block both towers and enemy movement.\n• Tap an obstacle once to select it, then tap again to clear it for 30g.\n• Clearing obstacles opens up space for longer, smarter mazes.",
		"TUT_P4_TITLE": "Tower Properties",
		"TUT_P4_BODY": "Each tower has a unique tactical role:",
		"TUT_P5_TITLE": "Waves & Tips",
		"TUT_P5_BODY": "• Tap 'Start Wave' when ready, or toggle 'Auto' for continuous waves.\n• Use the 1x / 2x button at the top right to speed up the action.\n• A tough BOSS arrives every 10 waves — combine Frost slow with Rail damage!",
		"TUT_P6_TITLE": "Targeting, Difficulty & Records",
		"TUT_P6_BODY": "• Tap a tower and use the 'Target' button to switch between First, Last, Closest, or Weakest.\n• Tap '||' at the top right to pause, restart, or return to the main menu.\n• Your best wave is saved separately for all 4 difficulties (1x, 1.5x, 2x, 2.5x).",
		"TUT_SPAWN": "SPAWN",
		"TUT_GOAL": "GOAL",
		"TUT_TAP": "Tap",
		"TUT_TAP_TWICE": "Tap 2x (-30g)",
		"TUT_CLEARED": "Cleared!",
		"TUT_TOWER_PULSE": "Balanced speed & damage • 25g",
		"TUT_TOWER_RAIL": "Long range, high damage • 50g",
		"TUT_TOWER_FROST": "Slows enemies by 45% • 40g",
		"TUT_TOWER_MINER": "Generates +15g each wave • 45g",
		"TUT_TOWER_SMASH": "Deals area splash damage • 60g",
		"TUT_TOWER_VOLT": "Chains lightning to 3 nearby enemies • 55g",
		"TUT_TOWER_CRYO": "Applies area splash slow • 55g",
		"TUT_TOWER_TITAN": "2x2 footprint, massive range & damage • 110g",
		"TUT_TOWER_LASER": "Long-range piercing laser beam • 65g",
		"TUT_TOWER_GATLING": "Short range, rapid machine-gun fire • 45g",
		"DIFF_TITLE": "SELECT DIFFICULTY",
		"DIFF_SUBTITLE": "Choose enemy strength multiplier",
		"DIFF_EASY": "Easy (1x)",
		"DIFF_EASY_DESC": "Standard enemy health (1x)",
		"DIFF_NORMAL": "Normal (1.5x)",
		"DIFF_NORMAL_DESC": "Enemies are 1.5x stronger (1.5x)",
		"DIFF_HARD": "Hard (2x)",
		"DIFF_HARD_DESC": "Enemies are 2x stronger (2x)",
		"DIFF_IMPOSSIBLE": "Impossible (2.5x)",
		"DIFF_IMPOSSIBLE_DESC": "Enemies are 2.5x stronger (2.5x)",
		"DIFF_CANCEL": "Cancel",
		"PAUSE_TITLE": "GAME PAUSED",
		"PAUSE_HIGH_SCORE": "%s — Best: Wave %d",
		"PAUSE_RESUME": "Resume",
		"PAUSE_RESTART": "Restart",
		"PAUSE_MAIN_MENU": "Main Menu",
		"CONFIRM_YES": "Yes",
		"CONFIRM_CANCEL": "Cancel",
		"CONFIRM_SELL_TITLE": "SELL TOWER",
		"CONFIRM_SELL_MSG": "Are you sure you want to sell this tower for +%dg?",
		"CONFIRM_RESTART_TITLE": "RESTART GAME",
		"CONFIRM_RESTART_MSG": "Current Wave: %d\nAre you sure you want to leave and restart?",
		"CONFIRM_MENU_TITLE": "MAIN MENU",
		"CONFIRM_MENU_MSG": "Current Wave: %d\nAre you sure you want to leave to the main menu?",
		"HIGH_SCORES_TITLE": "HIGH SCORES (WAVE)",
		"HIGH_SCORE_ENTRY": "%s: %d",
		"TOWERS_TITLE": "TOWERS",
		"TOWERS_SUBTITLE": "Choose towers for your loadout (%d/%d)",
		"TOWERS_MIN_ONE": "At least 1 tower must be selected!",
		"TOWERS_MAX_REACHED": "You can select up to 5 towers!",
		"TOWERS_DEFAULT": "Default",
		"TOWERS_DONE": "Done",
	},
}


func _ready() -> void:
	_register_translations()
	set_locale(_load_saved_locale(), false)


func _register_translations() -> void:
	for locale_code in SUPPORTED_LOCALES:
		var t := Translation.new()
		t.locale = locale_code
		var dict: Dictionary = TRANSLATIONS[locale_code]
		for key in dict:
			t.add_message(key, str(dict[key]))
		TranslationServer.add_translation(t)


func _load_saved_locale() -> String:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		var saved := str(cfg.get_value("general", "locale", ""))
		if saved in SUPPORTED_LOCALES:
			return saved
	return _get_system_locale()


func _get_system_locale() -> String:
	var lang := OS.get_locale_language().to_lower()
	var full := OS.get_locale().to_lower()
	if lang == "tr" or full.begins_with("tr"):
		return "tr"
	return "en"


func get_locale() -> String:
	return _current_locale


func set_locale(locale_code: String, persist: bool = true) -> void:
	var target := locale_code if locale_code in SUPPORTED_LOCALES else "en"
	_current_locale = target
	TranslationServer.set_locale(target)
	if persist:
		var cfg := ConfigFile.new()
		cfg.load(SETTINGS_PATH)
		cfg.set_value("general", "locale", target)
		cfg.save(SETTINGS_PATH)
	locale_changed.emit(target)


func toggle_locale() -> void:
	var idx := SUPPORTED_LOCALES.find(_current_locale)
	var next_locale: String = SUPPORTED_LOCALES[(idx + 1) % SUPPORTED_LOCALES.size()]
	set_locale(next_locale)
