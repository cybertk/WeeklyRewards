if GetLocale() ~= "ruRU" then
	return
end

local _, ns = ...
local L = ns.L

-- Binding
L["BINDING_NAME_WeeklyRewards"] = "Показать/скрыть окно WeeklyRewards"

-- Minimap tooltip
L["minimap_tooltip_left_click"] = "|cff00ff00ЛКМ|r — открыть WeeklyRewards."
L["minimap_tooltip_drag"] = "|cff00ff00Перетаскивание|r — переместить иконку."
L["minimap_tooltip_locked"] = " |cffff0000(заблокировано)|r"

-- Window titlebar buttons
L["settings_button_description"] = "Настройки окна"
L["characters_button_title"] = "Персонажи"
L["characters_button_description"] = "Вкл./откл. отслеживание персонажей."
L["characters_button_remove_hint"] = "<Ctrl+ЛКМ — удалить персонажа>"
L["columns_button_tooltip"] = "Столбцы"
L["columns_button_description"] = "Вкл./откл. отслеживание наград."

-- Settings menu
L["settings_show_minimap_button"] = "Показывать кнопку у миникарты"
L["settings_lock_minimap_button"] = "Заблокировать кнопку у миникарты"
L["settings_window_title"] = "Окно"
L["settings_column_layout"] = "Расположение столбцов"
L["settings_max_width"] = "Макс. ширина"
L["settings_max_width_percent"] = "% ширины экрана"
L["settings_max_rows"] = "Макс. строк"
L["settings_background_color"] = "Цвет фона"
L["settings_player_row_color"] = "Цвет строки текущего персонажа"
L["settings_show_border"] = "Показывать границу"
L["settings_show_row_numbers"] = "Показывать номера строк"
L["settings_tutorials_tooltip"] = "Показывать подсказки по работе с аддоном."
L["settings_auto_untrack_quests"] = "Не отслеживать задания"
L["settings_auto_untrack_quests_tooltip"] = "При входе в игру снимать с отслеживания все задания WeeklyRewards — журнал заданий станет чище."
L["settings_broadcast_rewards"] = "Оповещать о наградах"
L["settings_broadcast_rewards_tooltip"] = "После получения наград Отряда можно опубликовать сводку в чат. Канал с наибольшей аудиторией выбирается автоматически."

-- automation menu
L["automation_button_tooltip"] = "Автоматизация и инструменты"
L["automation_button_description"] = "Ускоряет фарм и уменьшает рутину на всех персонажах."
L["automation_disable_hint"] = "Удерживайте Ctrl/Shift/Alt, чтобы временно отключить автоматизацию."
L["automation_reset_hint"] = "Выбор с модификатором не заменяет сохранённую автоматизацию."
L["automation_auto_enter_title"] = "Автовход"
L["automation_auto_enter_tooltip"] = "Автоматически входить в Вал и Найтал на выбранной сложности."
L["automation_auto_flight_title"] = "Автополёт"
L["automation_auto_flight_tooltip"] = "Запоминает маршрут у распорядителя полётов и повторяет его на всех персонажах. Только изученные маршруты, плата списывается как обычно."
L["automation_auto_flight_saved"] = "Перелёт из %s в |cff71d5ff%s|r сохранён — все Ваши персонажи выберут его автоматически."
L["automation_fast_loot_title"] = "Быстрый сбор добычи"
L["automation_fast_loot_tooltip"] = "Мгновенный сбор добычи без задержки окна.|nТакже включает автосбор добычи для всех персонажей."

-- Table columns
L["column_realm"] = "Игровой мир"
L["column_covenant"] = "Ковенант"

-- Covenant tooltips
L["covenant_sanctum_unknown"] = "Статус обновления Обители неизвестен."
L["covenant_not_joined"] = "Персонаж не вступал в Ковенант."

-- Table tooltips
L["table_sort_hint"] = "<ЛКМ — сортировка>"
L["table_reset_progress_hint"] = "<Ctrl+ЛКМ — сброс прогресса>"
L["table_alts_collect_hint"] = "Войдите этим персонажем, чтобы обновить прогресс."

-- Tips
L["tips_scrollbar_vertical"] = "Тяните ползунок или крутите колесо мыши, чтобы увидеть больше строк."
L["tips_scrollbar_horizontal"] = "Тяните ползунок или крутите колесо мыши, чтобы увидеть больше столбцов.|n|nЕсли есть и вертикальная прокрутка, удерживайте |cffffff00модификатор|r при прокрутке."
L["tips_drag_to_reorder"] = "Перетащите заголовок награды, чтобы изменить порядок столбцов."

-- Progress tooltips
L["progress_rewards_received_at"] = "Награды получены:"
L["progress_started_at"] = "Начато:"
L["progress_rewards_received"] = "Награды получены"
L["progress_not_started"] = "<Не начато>"
L["progress_drops"] = "Дроп"

-- Reward tooltips
L["reward_objective_multi_quests_title"] = "Завершите %d из следующих заданий:"

-- Candidate tooltips
L["candidate_from"] = "Награды из |cffffffff%s|r "
L["candidate_from_following_1"] = "Один из списка, общий для отряда:"
L["candidate_from_following_n"] = "%d из списка, общих для отряда:"
L["candidate_from_following_all"] = "Все из списка:"
L["candidate_1_of_following_per_character"] = "Один из списка на персонажа:"
L["candidate_n_of_following_per_character"] = "До %d из списка на персонажа:"
L["candidate_x_of_following_per_character"] = "Любой из списка на персонажа:"
L["candidate_not_active"] = "На этой неделе награда недоступна."

-- Summary
L["summary_completed_count"] = "%s — выполнено за неделю: %d"
L["summary_progress"] = "Прогресс Отряда:"
L["summary_rewards_received"] = "Всего получено наград: "

-- Character tooltip
L["character_fully_rested"] = "Полностью отдохнувший"
L["character_time_to_fully_rested"] = "До полного отдыха: |cffffffff%s|r"
L["character_last_party"] = "Последняя группа:"

-- Reward descriptions. {map:%s} подставляется из id награды (brew:1978, lf:12).
L["reward:tww-chett"] = "Еженедельный список C.H.E.T.T."
L["reward:tww-incursion"] = "Ежедневные вторжения: {map:2215} или {map:2255}"
L["reward:tww-invasion"] = "Задания вторжения: {map:2369}|n|nВраги меняются каждую неделю:|n|cnYELLOW_FONT_COLOR:Врайкулы|r, |cnYELLOW_FONT_COLOR:Наги|r и |cnYELLOW_FONT_COLOR:Пираты|r."
L["reward:tww-lfd"] = "Еженедельное задание в подземелье"
L["reward:tww-pact"] = "Еженедельный выбор договора: {map:2255}"
L["reward:mn-pdrops"] = "Еженедельные знания профессий из сокровищ мира"
L["reward:mn-pquests"] = "Еженедельные задания профессий"
L["reward:mn-prey-n"] = "Еженедельные цели добычи на обычной сложности от {npc:245824}."
L["reward:mn-prey-h"] = "Еженедельные цели добычи на высокой сложности от {npc:245824}."
L["reward:mn-prey-m"] = "Еженедельные цели добычи на кошмарной сложности от {npc:245824}."
L["reward:brew"] = "Пожертвуйте тавернам в зоне {map:%s}, чтобы оплатить счёт!"
L["reward:df-artifacts"] = "Ярмарка Новолуния: артефакты"
L["reward:df-prof"] = "Ярмарка Новолуния: задания профессий"
L["reward:lf"] = "Навестить старейшин: |cnYELLOW_FONT_COLOR:{map:%s}|r"
L["reward:lf-capital"] = "Навестить старейшин: |cnYELLOW_FONT_COLOR:Столицы фракций|r"
L["reward:lf-dungeon"] = "Навестить старейшин: |cnYELLOW_FONT_COLOR:Подземелья|r"
L["reward:love-dono"] = "Пожертвуйте золото Консорциуму ремесленников на праздник «Любовь витает в воздухе».|n|nНаграда придёт по почте через несколько минут."
L["reward:msf-capital"] = "Кража пламени: столицы фракций"
L["reward:noble-boss"] = "Ежедневный праздничный босс: {npc:216295}.|n|nГнездо этого пернатого злодея — в зонах {map:37} и {map:1}."
L["reward:delve-abundance"] = "Если Вы впервые за неделю найдёте {npc:242704} в Вылазке, она получит {spell:1297887}, и в конце Вас ждут дополнительные сундуки:|n- 1 {item:228942:1}|n- 2 |cnRARE_BLUE_COLOR:Тяжёлый сундук щедрого изобилия|r"
L["reward:delve-fragment-m"] = "Награда за 6-недельное задание {storyline:6385}. {item:285065:0}"
L["reward:bonus"] = "Еженедельное бонусное событие даёт задание. Награда: снаряжение."
L["reward:vault"] = "Награды Великого хранилища: до 9 вариантов снаряжения, из которых можно выбрать один.|n|nУровень предмета зависит от лучших прохождений за неделю.|nВместо снаряжения можно взять {item:269862} (500|A:coin-gold:0:0|a за жетон)."
