/* ==========================================================================
 *  ReAPI Balloon
 *  ------------------------------------------------------------------------
 *  Летающий воздушный шар для CS 1.6 на ReAPI. (с реализмом)
 *
 *  Внимание:
 *       создано с помощью ИИ (50/50, под чутким контролем, долгим обучением, множественными тестами и перепроверкой и правками)
 *
 *       из-за большой модельки ШАРА, он может пропадать в процессе эксплуатации на маленьких картах (например где низкий потолок и тд.)
 *       было много танцов с бубном что-бы пофиксить (сам+ИИ)
 *       но из-за ограничений движка, к сожаления корректно работает только на больших картах. (т.е на маленьких картах может идти сбой)
 *       движок принимает решение не отсылать ентити, которая не помещается на разных участках карты. То появляется, то исчезает.
 *       это PVS (Potentially Visible Set): движок отправляет клиенту только те энтити, что находятся в видимостном наборе игрока-карты.
 *       например на открытой surf-карте всё видно отовсюду, а на dust2 с коридорами ШАР клиенту не отправляется и пропадает.
 *       еще похожая ситуация происходит чаще когда ставишь большую скорость передвижения ШАРА.
 *
 *  Использование:
 *      открыть меню установки шара используя одну из зарегистрированных команд.
 *      при установке, шар появляется около игрока.
 *      когда игрок подходит к шару (в настраивоемом радиусе) - открывается меню СЕСТЬ / ВЫХОД
 *      только тот игрок который создал ШАР, может с ним контактировать (использовать).
 *      если жмешь СЕСТЬ, игрок не сразу усаживается в ШАР, так как, ШАР еще нужно надуть!
 *      при многократном нажатии на СЕСТЬ, ШАР по-тихоньку надувается (это сопроваждается красивыми эффектами, спрайт огня и анимация ШАРА)
 *      а также, есть функция авто-надутия. (1 кнопка и шар надут)
 *      как только ШАР надулся, игрок усаживается в кабинку ШАРА, с определенной подменной модели-анимацией Аватара (доп. модель для этого дела)
 *      после этого игрок может летать по карте, используя инструменты передвижения: W/S/A/D -- полёт, SPACE -- вверх, CTRL -- вниз, E -- слезть
 *
 *  Функционал:
 *      если зажат CTRL, то огонь исчезает, и ШАР летит вниз. (когда ШАР касается земли, и зажат CTRL, через определенное время игрок авто-слезает)
 *      переключение камеры на правую кнпоку мыши (альтернативный огонь по прежнему работает, совместно с переключением)
 *      если игрок ничего не жмет, ШАР авто-спускается, а также когда жмет WASD, происходит авто-поднимание (настройка кваром)
 *      если Игрок летая на ШАРЕ упирается в потолок/пол/стены/объекты, то будет соответсвующее сообщение HUD (о границах карты, блокировки передвижения)
 *      ШАР может следовать за мышкой или же игнорировать мышку и стоять на месте (angles, следовать за вглядом игрока настройка кваром)
 *      Остальные функции технические, настройки значений и тд. (см.квары)
 *
 *  Требования:
 *      AMX Mod X 1.9.0+ (проверено на 1.9.0.5294 и 1.10.0.5476)
 *      ReAPI 5.26+ (ReHLDS + ReGameDLL_CS)
 *
 *  Поддержка плагина:
 *      telegram: @d1mon222
 *
 *  ------------------------------------------------------------------------
 *  История изменений
 *  ------------------------------------------------------------------------
 *
 *  1.0.0 (ADDED)
 *      - первая версия плагина;
 *      - команда say /шар (и /balloon) открывает меню установки шара;
 *      - шар появляется в 2 метрах перед игроком;
 *      - при касании шара всплывает меню СЕСТЬ / ВЫХОД;
 *      - после посадки шар парит над землёй, игрок в кабинке снизу;
 *      - полёт на W/A/S/D, высота SPACE/CTRL, слезть E;
 *      - автоматический расчёт границ любой карты по bbox worldspawn;
 *      - вид от третьего лица при посадке (set_view).
 *
 *  1.1.0 (ADDED)
 *      - очистка всех шаров с карты в начале нового раунда (HLTV);
 *      - ограничение "1 игрок = 1 шар";
 *      - новый пункт меню "Удалить шар";
 *      - все настройки #define вынесены в квары (create_cvar);
 *      - автосоздание конфига reapi_balloon.cfg (AutoExecConfig);
 *      - квар balloon_map_bounce реально работает (отскок от границы).
 *
 *  1.2.0 (CHANGED)
 *      - меню переписаны на классический API: show_menu +
 *        register_menuid + register_menucmd (без newmenus);
 *      - автор плагина изменён на ar222`;
 *      - версия приведена к формату SemVer (MAJOR.boundMinOR.PATCH).
 *
 *  1.2.1 (FIXED)
 *      - удалена неиспользуемая pragma unused balModel;
 *      - удалены устаревшие TODO-комментарии и закомментированный код;
 *      - выровнены отступы в plugin_precache.
 *
 *  1.3.0 (ADDED, CHANGED, FIXED)
 *      - границы карты теперь определяются трассировкой в реальном
 *        времени: шар упирается в реальные стены, пол и потолок, а не
 *        в bbox worldspawn (он на многих картах больше игровой зоны);
 *      - HUD "ГРАНИЦЫ КАРТЫ, ДАЛЬШЕ ПОЛЁТ ЗАПРЕЩЁН!" показывается в
 *        момент упора, когда игрок продолжает жать клавишу движения
 *        (кулдаун -- квар balloon_map_warn_cooldown);
 *      - проверка свободной точки учитывает верхнюю/нижнюю точку
 *        оболочки шара, а не только его центр;
 *      - убрано отладочное сообщение в чат и старый расчёт границ
 *        через GetEntityFloorDistance;
 *      - при полёте на WASD в горелке шара вспыхивает пламя: цепочка
 *        спрайтов от центра кабинки (узкое сопло) вверх к центру шара
 *        (пламя расширяется), при отпускании клавиш -- гаснет;
 *      - новые квары: balloon_fire_layers, balloon_fire_scale,
 *        balloon_fire_flicker;
 *      - звук горелки: sound/balloon/burner.wav (файл кладёт владелец
 *        сервера; без файла плагин работает без звука).
 *
 *  1.3.1 (FIXED, CHANGED)
 *      - исправлено: env_sprite с var_aiment привязывался к игроку и
 *        игнорировал var_origin (пламя висело в его теле) -- aiment
 *        и body убраны, координаты снова управляются плагином;
 *      - пламя горелки теперь фиксированная цепочка спрайтов от головы
 *        игрока вверх (шаг BAL_fireStep), не зависит от координат
 *        кабинки;
 *      - квар balloon_fire_coord_z удалён как больше не используемый.
 *
 *  1.4.0 (ADDED, CHANGED)
 *      - локализация плагина: register_dictionary("reapi_balloon.txt"),
 *        файл переводов addons/amxmodx/data/lang/reapi_balloon.txt
 *        (языки ru и en);
 *      - все сообщения в чат/центр экрана и HUD переведены на ключи
 *        из lang-файла (%l);
 *      - тексты меню вынесены в lang-файл (сборка через %L);
 *      - описания квар-ов берутся из lang-файла (cvarDesc, %L);
 *      - настройки пламени вынесены в квары balloon_fire_head_height
 *        и balloon_fire_step (вместо BAL_HEAD_HEIGHT / BAL_fireStep);
 *      - эффект надувания шара: при посадке (СЕСТЬ) шар надувается
 *        по кадрам (0 → 222), скорость надувания регулируется кваром
 *        balloon_anim_step; пока шар не надуется, сесть на него нельзя;
 *      - эффект сдутия шара: при слезании (E) шар сдувается обратной
 *        анимацией по кадрам (222 → 0) через периодическую задачу
 *        deflate_anim_frame;
 *      - горелка при надувании: пламя показывается только в конце
 *        надувания (когда осталось < 65 кадров), иначе у земли;
 *      - убран венгерский префикс у имён переменных: глобальные g_*
 *        переименованы в camelCase (g_BalEnt -> balloonEnt, g_Rider ->
 *        rider, g_BalFireHeadHeight -> fireHeadHeight и т.д.),
 *        CheckBallon -> isInflated, AnimEnt -> animEnt,
 *        AvtEnt -> avatarEnt, локальные Origin/Angels/PlayerModel/Color
 *        -> entOrigin/entAngles/playerModel/color; логика не изменена;
 *      - обращения к entvars переведены на ReAPI: set_pev -> set_entvar,
 *        pev_frame/pev_sequence/pev_framerate/pev_animtime ->
 *        var_frame/var_sequence/var_framerate/var_animtime,
 *        entity_set_float/entity_set_int (EV_FL_* и EV_INT_*) в
 *        play_animation -> set_entvar с var_*; логика не изменена.
 *
 *  1.5.0 (ADDED, CHANGED)
 *      - переделано авто-слезание: раньше игрок слезал через 5 секунд
 *        (set_task) при упоре в пол/границу карты, теперь на E (use) и
 *        когда зажат IN_DUCK, шар стоит на земле и горелка не горит;
 *      - время авто-слезания вынесено в квар balloon_auto_leave_delay
 *        (0.0 -- функция выключена);
 *      - при зажатом IN_DUCK горелка гаснет (kill_burner), чтобы
 *        условие "пламя не горит" выполнялось при спуске;
 *      - добавлен квар balloon_follow_angles (0/1, по умолчанию 0):
 *        1 -- шар поворачивается за игроком (var_angles шара
 *        синхронизируется с его углами), 0 -- шар остаётся
 *        неподвижным по ориентации;
 *
 *  1.6.0 (ADDED, CHANGED, FIXED)
 *      - добавлены квары balloon_fly_step_plus и balloon_fly_step_minus:
 *        шаг подъёма при полёте на WASD и шаг спуска, когда клавиши
 *        движения не нажаты (раньше значения были зашиты в коде);
 *      - авто-слезание переписано: "шар на земле" теперь определяется
 *        трассировкой коллизий (is_free_pos), а не арифметикой по
 *        floorZ/get_ground_z -- последняя на высоте парения всегда
 *        давала точку ниже origin и условие никогда не срабатывало;
 *      - добавлено сообщение balloonLeavyCtrlNotAir (центр экрана):
 *        подсказка про E и CTRL на земле, когда горелка горит и клавиши
 *        движения не нажаты;
 *      - задача авто-слезания создаётся один раз (playerDataBool[autoLeavePending][id])
 *        и снимается при отмене условия или слезании -- раньше set_task
 *        вызывался каждый кадр и копил очередь задач; отмена идёт по
 *        ключу id + taskIdAutoLeave, так как set_task не возвращает
 *        taskid (тот же приём, что у deflate_anim_frame);
 *      - удалены неиспользуемые autoLeaveTime[] и BAL_GROUND_EPSILON;
 *      - имена переменных кваров приведены к camelCase
 *        (BalloonStepPlus/Minus -> stepPlus/stepMinus,
 *        BalloonFollowAngles -> followAngles);
 *      - имена всех функций плагина приведены к единому стилю
 *        snake_case: Create_AnimationEnt/Create_AvatarEnt ->
 *        create_anim_ent/create_avatar_ent, Play_Animation ->
 *        play_animation, bal_alloc/bal_free -> balloon_slot_alloc/
 *        balloon_slot_free, func_balloon_free -> start_deflate_anim,
 *        func_next_anim_frame -> deflate_anim_frame,
 *        balloon_leave2 -> balloon_auto_leave, set_thirdperson ->
 *        set_third_person; хуки ReAPI переименованы в rg_hook_*
 *        (rg_hook_prethink, rg_hook_spawn, rg_hook_killed,
 *        rg_hook_reset_maxspeed -- last имя занято нативом ReAPI);
 *        логика не изменена.
 *      - многие переменные сделаны с помощью enum
 *      - добавлено переключение камеры при полете на правую кнопку мыши.
 *      - добавлен пункт в главное меню на всякий случай, справка, motd-окно (информация как использовать).
 *
 *  1.7.0 (ADDED, CHANGED)
 *      - новый квар balloon_avatar_offset: единое смещение по Z, на
 *        котором игрок и моделька-аватар располагаются внутри ШАРА
 *        относительно его центра (раньше три разных хардкода: 40.0 при
 *        посадке, 30.0 для модельки и 25.0 в полёте -- сведены к одному);
 *      - новый квар balloon_auto_inflate: при 1 в меню СЕСТЬ появляется
 *        пункт АВТО-НАДУТИЕ, который надувает ШАР без нажатий меню.
 *        Работает по тому же принципу, что и сдувание -- периодическая
 *        задача auto_inflate_frame двигает var_frame на balloon_anim_step
 *        за тик от 0 до balAnimMaxFrame; интервал тика производный
 *        (1.0 / animStep, предохранитель 0.05 с). Задача ставится на ключ
 *        id + taskIdAutoInflate и снимается по тому же ключу; отмена
 *        привязана к слезанию, смерти, спавну и отключению игрока;
 *      - меню СЕСТЬ стало динамическим: пункт АВТО-НАДУТИЕ показывается
 *        только при включённом кваре, пока ШАР не надулся и авто-надутие
 *        не запущено (show_sit_menu с флагом withAuto, два варианта
 *        текста balloonMenuSit / balloonMenuSitAuto);
 *      - новые квары balloon_need_flag и balloon_flag: доступ к
 *        использованию ШАРА можно ограничить(admin-флагом). Проверка
 *        мягкая -- если balloon_need_flag = 0, balloon_flag пустой или
 *        read_flags() не распознал строку, доступ открыт. Проверяется
 *        при открытии главного меню и при посадке;
 *      - новый квар balloon_map_warn: полное включение/выключение HUD
 *        сообщения о границах карты (раньше настраивался только интервал
 *        показа через balloon_map_warn_cooldown);
 *      - новый квар balloon_hud_color: цвет HUD сообщения в RGB формате
 *        ("R G B", разделители -- пробел или запятая, значения 0-255).
 *        Разбор через stock parse_hud_color; выполняется не чаще, чем
 *        раз в balloon_map_warn_cooldown;
 *      - новые квары balloon_hud_x и balloon_hud_y: координаты HUD
 *        сообщения (x = -1.0 по центру, y = 0.0 сверху);
 *      - новый квар balloon_controls_msg: включение/выключение
 *        принудительного удержания подсказки по управлению на экране
 *        после посадки (серия задач reload_controls_msg). При 0
 *        сообщение выводится один раз и не перерисовывается;
 *      - controlMsgValOff и reloadMsgBalControls получили проверку
 *        is_user_connected / is_user_alive -- отложенная задача больше
 *        не обращается к индексам отключившегося игрока;
 *      - lang-файл дополнен 13 ключами (сообщения и описания новых
 *        кваров) в секциях [en] и [ru];
 *      - имена приведены к единому стилю: camelCase-форварды задач
 *        controlMsgValOff / reloadMsgBalControls переименованы в
 *        controls_msg_off / reload_controls_msg; параметр value в
 *        update_burner заменён на bool:inflateMode (вместе с уходом
 *        магического числа 222 из вызова), параметр val в
 *        touch_and_find -- на pickSlot;
 *      - состояние авто-надувания игрока названо autoInflating, а не
 *        autoInflated: имена полей разных enum не могут совпадать,
 *        т.к. cvarDataStruct объявлен без префикса _:, и его поля --
 *        глобальные константы (иначе компилятор берёт не то поле и
 *        падает с error 032 array index out of bounds).
 *
 *  1.7.1 (CHANGED)
 *      - проверена и подтверждена совместимость с AMX Mod X 1.10.0
 *        (git5476): компиляция amxxpc 1.10.0.5476 проходит без ошибок
 *        и предупреждений; обратная совместимость с 1.9.0.5294
 *        сохранена;
 *      - раздел "Требования" в шапке дополнен проверенными версиями
 *        AMXX и ReAPI;
 *      - логика плагина не изменена.
 *      - добавлена новая анимация в модель, когда шар стоит на месте без дела, появляется анимация.(вверх-вниз) парит.
 *        добален к этой анимации новый квар, отвечающий за частоту кадров (скорость).
 *      - добавлен новый пункт меню, Подсказка [вкл/выкл], отвечающий за показ надоедливых сообщений о том как работает ШАР.
 *
 *  1.7.2 (FIXED)
 *      - в меню пункт "выход" не работал. Так как, висит на клавише 0 ( MENU_KEY_0 -> (1 << 9) )
 *        из-за неверного числа (5 и в другом меню 2) выход не отсекался: меню тут же перерисовывалось через cmd_balloon.
 *        исправлено в обоих случаях на: if(key == 9)
 *      - небольшие правки по коду (оформление комментариев)
 *
 *  1.8.0 (FIXED, ADDED)
 *      - исправлен момент с кривизной ШАРА при надувании (как надулся стоял криво), теперь всегда стоит прямо.
 *      - событие event_new_round заменен на reapi hook restart_round
 *      - в главное меню добавлен пункт 6 "Шар на раунд" [вкл/выкл] (по образцу пункта "Подсказки").
 *        Если пункт включён, то при появлении игрока (спавн/респавн) ему
 *        СРАЗУ выдаётся новый надутой шар и он в него садится (keep_sit_task).
 *        Старые шары при этом удаляются как обычно, в том числе после смерти.
 *        Флаг сбрасывается при отключении игрока.
 *      - исправлено: свободная анимация ШАРА (парение вверх-вниз) больше не
 *        ставится при авто-посадке -- она перебивала анимацию полёта.
 *      - исправлено: после респауна новый шар сдувался. Задачи падения
 *        (balloonLeaveDownSpeed) и сдутия (deflate_anim_frame) от прошлого
 *        раунда продолжали работать и находили УЖЕ НОВЫЙ шар по владельцу.
 *        Обе задачи теперь снимаются как устаревшие, если игрок сидит в шаре;
 *        в deflate_anim_frame добавлена проверка сущности на валидность.
 *      - добавлен квар balloon_lost_mode: что делать с ШАРОМ после смерти
 *        или отключения владельца -- сдувать с анимацией (1, по умолчанию)
 *        или удалять сразу (0). Логика вынесена в dispose_balloon();
 *      - lang-файл дополнен ключом balloonCvarLostMode (секции [en] и [ru]);
 *        исправлен текст пункта 6 в [ru]: "off" заменено на "выкл".
 * ========================================================================== */

#include <amxmodx>
#include <reapi>
#include <engine>
#include <fakemeta>

#define pluginName    "reapi_balloon"
#define pluginVersion "1.8.0"
#define pluginAuthor  "ar222` + ai"

/* ------------------------------ настройки ------------------------------ */

#define cvarDesc(%0) fmt("%L", LANG_SERVER, %0)

#define menuMainKeys (MENU_KEY_1 | MENU_KEY_2 | MENU_KEY_3 | MENU_KEY_4 | MENU_KEY_5 | MENU_KEY_6 | MENU_KEY_0)

/*
 * Меню СЕСТЬ регистрируется сразу со всеми тремя пунктами, а какой
 * из них реально показывать -- решает show_sit_menu(): пункт 2
 * (авто-надутие) появляется только при включённом кваре
 * balloon_auto_inflate и пока шар ещё не надулся.
 */
#define menuSitKeys     (MENU_KEY_1 | MENU_KEY_2 | MENU_KEY_0)
#define menuSitBaseKeys (MENU_KEY_1 | MENU_KEY_0)

#define deg2rad           0.0174532925        // число дегТУрад -_* (это ии)
#define balTopPoint       0.95                // доля высоты шара для проверки верхней 


/*
 * количество кадров анимки для надувания (не трогать! но если трогать, понадобятся тесты -_-)
 * данное число кадров выверено многочисленными тестами, что-бы при надувании по итогу ШАР останавливался =
*/
#define balAnimMaxFrame   222.0


#define balAccessFlagLen  32            // длина буфера под букву флага доступа
#define balHudColorLen    16            // длина буфера под строку цвета HUD ("R G B")

//TODO: добавить жесткий предел и для других кваров где это необходимо

#define balMax            8             // ёмкость массивов шаров (жёсткий предел)
#define balFireLayers     8             // максимум слоёв пламени горелки (жёсткий предел)

#define animBalloonFree        2        //ШАР в бездействие (надутый)

enum
{
    taskIdDeflate = 222222,          // обратная анимация сдутия (по кадрам)
    taskIdAutoLeave = 333333,        // авто-слезание с зажатого CTRL
    taskIdAutoInflate = 444444,      // авто-надувание шара (по кадрам)
    taskIdLeaveDownSpeed = 555555    // быстрый спуск игрока и шара
};

enum
{
    animRiding = 0,
    animSpeedUp,
    animSpeedUpLoot
};

enum _:nameResources
{
    balAnim = 0,
    balModel,
    balFireSprite,
    balFireSound
};

enum any:cvarDataStruct
{
    maxBalloons,               // balloon_max              (int)
    Float:spawnDist,           // balloon_spawn_dist
    Float:touchDist,           // balloon_touch_dist
    Float:seatOffset,          // balloon_seat_offset
    Float:hoverHeight,         // balloon_hover_height
    Float:flySpeed,            // balloon_fly_speed
    Float:flyAccel,            // balloon_fly_accel
    Float:vertSpeed,           // balloon_vert_speed
    Float:heightLerp,          // balloon_height_lerp
    Float:useDelay,            // balloon_use_delay
    Float:playerSpeed,         // balloon_player_speed
    Float:mapMargin,           // balloon_map_margin
    Float:mapBounce,           // balloon_map_bounce
    Float:mapWarnCooldown,     // balloon_map_warn_cooldown
    Float:mapFallBack,         // balloon_map_fallback
    Float:mapSoftZone,         // balloon_map_soft_zone
    fireLayers,                // balloon_fire_layers      (int)
    Float:fireScale,           // balloon_fire_scale
    Float:fireFlicker,         // balloon_fire_flicker
    Float:fireHeadHeight,      // balloon_fire_head_height
    Float:fireStep,            // balloon_fire_step
    animStep,                  // balloon_anim_step        (int)
    Float:autoLeaveDelay,      // balloon_auto_leave_delay
    followAngles,              // balloon_follow_angles    (int)
    Float:flyStepPlus,         // balloon_fly_step_plus
    Float:flyStepMinus,        // balloon_fly_step_minus
    Float:avatarOffset,        // balloon_avatar_offset    (смещение посадочного места внутри шара)
    autoInflate,               // balloon_auto_inflate     (int, 0 = пункт меню скрыт)
    needAccessFlag,            // balloon_need_flag        (int, 0 = доступ без проверки)
    mapEdgeHud,                // balloon_map_warn         (int, 0 = HUD о границах выключен)
    Float:hudX,                // balloon_hud_x
    Float:hudY,                // balloon_hud_y
    controlsMsg,               // balloon_controls_msg     (int, 0 = без принудительного повтора)
    Float:speedDownBallon,     // balloon_speed_down
    Float:speedAnimBaloonFree, // balloon_speed_anim_free
    disposeMode                // balloon_lost_mode (1 = сдувается, 0 = удаляется)
};

new cvarData[cvarDataStruct];

enum _:playerDataIntOneStruct
{
    rider,                   // слот шара, на котором сидит игрок (0 = пешком)
    menuShown,               // меню уже показано в этой зоне
    cameraMode,              // текущий вид камеры (CAMERA_NONE..CAMERA_TOPDOWN)
    buttonsOld,              // кнопки предыдущего кадра (для ловли фронта нажатия)
    animEnt,                 // для модельки-фейка с анимкой когда игрок садится на ШАР 1
    avatarEnt,               // для модельки-фейка с анимкой когда игрок садится на ШАР 2
    autoInflating            // идёт авто-надувание шара (1 = задача запущена)
};

new playerDataIntOne[playerDataIntOneStruct][MAX_PLAYERS + 1];

enum _:playerDataIntTwoStruct
{
    balloonEnt,
    balloonOwner,
    balloonRider
};

new playerDataIntTwo[playerDataIntTwoStruct][balMax + 1];

enum _:playerDataFloatStruct
{
    Float:useTime,           // момент последнего использования (кулдаун E)
    Float:frameTime,         // момент предыдущего кадра (для delta-time)
    Float:frame,             // текущий кадр анимации
    Float:mapWarnTime        // момент последнего HUD о границе карты
};

new Float:playerDataFloat[playerDataFloatStruct][MAX_PLAYERS + 1];

enum _:mapBoundsStruct
{
    Float:boundMin[3],
    Float:boundMax[3]
};

new Float:mapBounds[mapBoundsStruct];

/*
 *  Флаги (bool) вынесены в отдельные enum'ы по одному на контейнер:
 *  тип поля задаётся префиксом bool:, а сам массив объявляется с
 *  тегом bool: -- так Pawn резервирует под каждое поле по ячейке.
 *  Смешивать bool с Float/int в одном enum нельзя: компилятор
 *  AMXX 1.9 на таком массиве падает.
 */
enum _:playerBoolStruct
{
    bool:playerAnimation,         // проигрывается анимация игрока
    bool:isInflated,              // шар надулся, на него можно сесть
    bool:fireActive,              // горелка горит
    bool:autoLeavePending,        // идёт отсчёт авто-слезания
    bool:saveMsgVal,              // стопер для мессаги 1
    bool:controlsMsgPause,        // стопер для мессаги 2
    bool:stopUseLeavePlayer,      // проверка что игрок в полете и запрет искать в радиусе
    bool:messagePrompts,          // игровые подсказки
    bool:keepBalloon              // шар остаётся за игроком после рестарта раунда
};

new bool:playerDataBool[playerBoolStruct][MAX_PLAYERS + 1];

new const balClassname[] = "r_balloon";
new const menuMainTitle[] = "BalloonMain";
new const menuSitTitle[]  = "BalloonSit";

/*
 *  Значения строковых кваров хранятся в собственных буферах и
 *  привязаны через bind_pcvar_string. read_flags() / разбор RGB
 *  дёшевы и вызываются только в момент проверки, поэтому кэш
 *  не нужен: смена квара на живой сервере подхватывается сразу.
 */
new accessFlagStr[balAccessFlagLen];
new hudColorStr[balHudColorLen];

//TODO: сделать отдельный конфиг. (что-бы не трогать исходник, при замене ресурсов)
new const pluginResources[nameResources + 1][MAX_RESOURCE_PATH_LENGTH]=
{
    "models/Anim_Riding.mdl",            // модель анимация игрока
    "models/balloon_v222_5_fix.mdl",     // модель воздушного шара
    "sprites/flame3.spr",                // спрайт огня
    "balloon/on-fire-new.wav",           // звук огня
    "models/rpgrocket.mdl"               // тех.модель для камеры от 3 лица (лежит в valve/models, не в cstrike)
};

/* -------------------------------- остаточные данные (разное) ------------------------------- */

new Float:balSizeMin[3] = { -2.0, -2.0, -2.0 };
new Float:balSizeMax[3] = { 30.0,  30.0,  100.0 };
new Float:flyVel[MAX_PLAYERS + 1][3];
new Float:zeroVec[3];
new burner[MAX_PLAYERS + 1][balFireLayers];
new bool:mapReady;

/* ============================ ИНИЦИАЛИЗАЦИЯ ============================ */

public plugin_init()
{
    register_plugin(pluginName, pluginVersion, pluginAuthor);

    register_dictionary("reapi_balloon.txt");

    //TODO: сделать ввод своих команд в конфиге
    register_clcmd("say /шар",          "cmd_balloon");
    register_clcmd("say_team /шар",     "cmd_balloon");
    register_clcmd("say /balloon",      "cmd_balloon");
    register_clcmd("say_team /balloon", "cmd_balloon");
    register_clcmd("shar",              "cmd_balloon");

    RegisterHookChain(RG_CBasePlayer_PreThink,      "rg_hook_prethink",      .post = true);
    RegisterHookChain(RG_CBasePlayer_ResetMaxSpeed, "rg_hook_reset_maxspeed", .post = true);
    RegisterHookChain(RG_CBasePlayer_Spawn,         "rg_hook_spawn",         .post = true);
    RegisterHookChain(RG_CBasePlayer_Killed,        "rg_hook_killed",        .post = true);
    RegisterHookChain(RG_CSGameRules_RestartRound,  "rg_hook_restart_round",   .post = false);

    register_menucmd(register_menuid(menuMainTitle), menuMainKeys, "menu_main_handler");
    register_menucmd(register_menuid(menuSitTitle),  menuSitKeys,  "menu_sit_handler");

    /* ------------------------- квары и конфиг ------------------------- */

    bind_pcvar_num(
        create_cvar("balloon_max", "8", FCVAR_NONE,
            cvarDesc("balloonCvarMax"),
            true, 1.0, true, float(balMax)),
        cvarData[maxBalloons]);

    bind_pcvar_float(
        create_cvar("balloon_spawn_dist", "80.0", FCVAR_NONE,
            cvarDesc("balloonCvarSpawnDist"),
            true, 0.0, true, 1000.0),
        cvarData[spawnDist]);

    bind_pcvar_float(
        create_cvar("balloon_touch_dist", "150.0", FCVAR_NONE,
            cvarDesc("balloonCvarTouchDist"),
            true, 0.0, true, 1000.0),
        cvarData[touchDist]);

    bind_pcvar_float(
        create_cvar("balloon_seat_offset", "48.0", FCVAR_NONE,
            cvarDesc("balloonCvarSeatOffset"),
            true, 0.0, true, 500.0),
        cvarData[seatOffset]);

    bind_pcvar_float(
        create_cvar("balloon_hover_height", "150.0", FCVAR_NONE,
            cvarDesc("balloonCvarHoverHeight"),
            true, 0.0, true, 2000.0),
        cvarData[hoverHeight]);

    bind_pcvar_float(
        create_cvar("balloon_fly_speed", "222.0", FCVAR_NONE,
            cvarDesc("balloonCvarFlySpeed"),
            true, 0.0, true, 2000.0),
        cvarData[flySpeed]);

    bind_pcvar_float(
        create_cvar("balloon_fly_accel", "77.0", FCVAR_NONE,
            cvarDesc("balloonCvarFlyAccel"),
            true, 0.0, true, 100.0),
        cvarData[flyAccel]);

    bind_pcvar_float(
        create_cvar("balloon_vert_speed", "66.0", FCVAR_NONE,
            cvarDesc("balloonCvarVertSpeed"),
            true, 0.0, true, 2000.0),
        cvarData[vertSpeed]);

    bind_pcvar_float(
        create_cvar("balloon_height_lerp", "22.0", FCVAR_NONE,
            cvarDesc("balloonCvarHeightLerp"),
            true, 0.0, true, 100.0),
        cvarData[heightLerp]);

    bind_pcvar_float(
        create_cvar("balloon_use_delay", "0.4", FCVAR_NONE,
            cvarDesc("balloonCvarUseDelay"),
            true, 0.0, true, 10.0),
        cvarData[useDelay]);

    bind_pcvar_float(
        create_cvar("balloon_player_speed", "250.0", FCVAR_NONE,
            cvarDesc("balloonCvarPlayerSpeed"),
            true, 0.0, true, 2000.0),
        cvarData[playerSpeed]);

    bind_pcvar_float(
        create_cvar("balloon_map_margin", "32.0", FCVAR_NONE,
            cvarDesc("balloonCvarMapMargin"),
            true, 0.0, true, 1000.0),
        cvarData[mapMargin]);

    bind_pcvar_float(
        create_cvar("balloon_map_bounce", "0.35", FCVAR_NONE,
            cvarDesc("balloonCvarMapBounce"),
            true, 0.0, true, 1.0),
        cvarData[mapBounce]);

    bind_pcvar_float(
        create_cvar("balloon_map_warn_cooldown", "3.5", FCVAR_NONE,
            cvarDesc("balloonCvarMapWarnCooldown"),
            true, 0.0, true, 60.0),
        cvarData[mapWarnCooldown]);

    bind_pcvar_float(
        create_cvar("balloon_map_fallback", "4096.0", FCVAR_NONE,
            cvarDesc("balloonCvarMapFallBack"),
            true, 0.0, true, 100000.0),
        cvarData[mapFallBack]);

    bind_pcvar_float(
        create_cvar("balloon_map_soft_zone", "7.0", FCVAR_NONE,
            cvarDesc("balloonCvarMapSoftZone"),
            true, 0.0, true, 5000.0),
        cvarData[mapSoftZone]);

    bind_pcvar_num(
        create_cvar("balloon_fire_layers", "8", FCVAR_NONE,
            cvarDesc("balloonCvarFireLayers"),
            true, 1.0, true, float(balFireLayers)),
        cvarData[fireLayers]);

    bind_pcvar_float(
        create_cvar("balloon_fire_scale", "0.5", FCVAR_NONE,
            cvarDesc("balloonCvarFireScale"),
            true, 0.1, true, 5.0),
        cvarData[fireScale]);

    bind_pcvar_float(
        create_cvar("balloon_fire_flicker", "0.03", FCVAR_NONE,
            cvarDesc("balloonCvarFireFlicker"),
            true, 0.0, true, 1.0),
        cvarData[fireFlicker]);

    bind_pcvar_float(
        create_cvar("balloon_fire_head_height", "85.0", FCVAR_NONE,
            cvarDesc("balloonCvarFireHeadHeight"),
            true, 0.0, true, 200.0),
        cvarData[fireHeadHeight]);

    bind_pcvar_float(
        create_cvar("balloon_fire_step", "22.0", FCVAR_NONE,
            cvarDesc("balloonCvarFireStep"),
            true, 1.0, true, 100.0),
        cvarData[fireStep]);

    bind_pcvar_num(
        create_cvar("balloon_anim_step", "8", FCVAR_NONE,
            cvarDesc("balloonCvarAnimStep"),
            true, 1.0, true, balAnimMaxFrame),
        cvarData[animStep]);

    bind_pcvar_float(
        create_cvar("balloon_auto_leave_delay", "3.0", FCVAR_NONE,
            cvarDesc("balloonCvarAutoLeaveDelay"),
            true, 0.0, true, 60.0),
        cvarData[autoLeaveDelay]);

    bind_pcvar_num(
        create_cvar("balloon_follow_angles", "0", FCVAR_NONE,
            cvarDesc("balloonCvarFollowAngles"),
            true, 0.0, true, 1.0),
        cvarData[followAngles]);

    bind_pcvar_float(
        create_cvar("balloon_fly_step_plus", "0.3", FCVAR_NONE,
            cvarDesc("balloonCvarFlyStepPlus"),
            true, 0.0, true, 2.0),
        cvarData[flyStepPlus]);

    bind_pcvar_float(
        create_cvar("balloon_fly_step_minus", "0.3", FCVAR_NONE,
            cvarDesc("balloonCvarFlyStepMinus"),
            true, 0.0, true, 2.0),
        cvarData[flyStepMinus]);

    bind_pcvar_float(
        create_cvar("balloon_avatar_offset", "30.0", FCVAR_NONE,
            cvarDesc("balloonCvarAvatarOffset"),
            true, -500.0, true, 500.0),
        cvarData[avatarOffset]);

    bind_pcvar_num(
        create_cvar("balloon_auto_inflate", "1", FCVAR_NONE,
            cvarDesc("balloonCvarAutoInflate"),
            true, 0.0, true, 1.0),
        cvarData[autoInflate]);

    bind_pcvar_num(
        create_cvar("balloon_need_flag", "0", FCVAR_NONE,
            cvarDesc("balloonCvarNeedFlag"),
            true, 0.0, true, 1.0),
        cvarData[needAccessFlag]);

    bind_pcvar_string(
        create_cvar("balloon_flag", "", FCVAR_NONE,
            cvarDesc("balloonCvarFlag")),
        accessFlagStr, charsmax(accessFlagStr));

    bind_pcvar_num(
        create_cvar("balloon_map_warn", "1", FCVAR_NONE,
            cvarDesc("balloonCvarMapWarn"),
            true, 0.0, true, 1.0),
        cvarData[mapEdgeHud]);

    bind_pcvar_string(
        create_cvar("balloon_hud_color", "255 40 40", FCVAR_NONE,
            cvarDesc("balloonCvarHudColor")),
        hudColorStr, charsmax(hudColorStr));

    bind_pcvar_float(
        create_cvar("balloon_hud_x", "-1.0", FCVAR_NONE,
            cvarDesc("balloonCvarHudX"),
            true, -1.0, true, 1.0),
        cvarData[hudX]);

    bind_pcvar_float(
        create_cvar("balloon_hud_y", "0.30", FCVAR_NONE,
            cvarDesc("balloonCvarHudY"),
            true, 0.0, true, 1.0),
        cvarData[hudY]);

    bind_pcvar_num(
        create_cvar("balloon_controls_msg", "1", FCVAR_NONE,
            cvarDesc("balloonCvarControlsMsg"),
            true, 0.0, true, 1.0),
        cvarData[controlsMsg]);

    bind_pcvar_float(
        create_cvar("balloon_speed_down", "15.0", FCVAR_NONE,
            cvarDesc("balloonCvarSpeedDown"),
            true, 0.0, true, 500.0),
        cvarData[speedDownBallon]);

    bind_pcvar_float(
        create_cvar("balloon_speed_anim_free", "0.2", FCVAR_NONE,
            cvarDesc("balloonCvarSpeedAnimFree"),
            true, 0.0, true, 1.0),
        cvarData[speedAnimBaloonFree]);

    bind_pcvar_num(
        create_cvar("balloon_lost_mode", "1", FCVAR_NONE,
            cvarDesc("balloonCvarLostMode"),
            true, 0.0, true, 1.0),
        cvarData[disposeMode]);

    /* автосоздание addons/amxmodx/configs/reapi_balloon.cfg  при первичном запуске.
     * если создается на английском языке, то нужно удалить конфиг при запущенном сервере, 
     * далее сменить карту, конфиг пересоздастся на русском языке. (проверьте что-бы был квар == amx_language "ru")
    */
    AutoExecConfig(true, "reapi_balloon");

    compute_map_bounds();
}

public plugin_precache()
{
    for (new i, path[MAX_RESOURCE_PATH_LENGTH], bool:check_value; i < sizeof pluginResources; i++)
    {
        path[0] = EOS;
        check_value = false;

        if(strfind(pluginResources[i], "rpgrocket") != -1)
        {
            precache_model(pluginResources[i])
            continue;
        }

        if(strfind(pluginResources[i], "wav") != -1 || strfind(pluginResources[i], "mp3") != -1)
        {
            formatex(path, charsmax(path), "sound/%s", pluginResources[i]);
            check_value=true;
        }

        if(!file_exists( !check_value ? pluginResources[i] : path ))
            set_fail_state("file is missing: %s", pluginResources[i]);

        !check_value ? precache_model(pluginResources[i]) : precache_sound(pluginResources[i]);
    }
}

/* =============================== КОМАНДЫ =============================== */

public cmd_balloon(id)
{
    if(!is_user_connected(id))
        return PLUGIN_HANDLED;

    if(!has_balloon_access(id))
    {
        client_print(id, print_center, "%l", "balloonNoAccess");
        return PLUGIN_HANDLED;
    }

    show_main_menu(id);
    return PLUGIN_HANDLED;
}

/* =============================== МЕНЮШКИ =============================== */

message_prompts(id)
    playerDataBool[messagePrompts][id] = !playerDataBool[messagePrompts][id];

/*
 *  Пункт "шар на раунд": переключатель сохраняется между раундами
 *  и сбрасывается только при отключении игрока.
 */
keep_balloon_toggle(id)
    playerDataBool[keepBalloon][id] = !playerDataBool[keepBalloon][id];

info_balloon(id)
{
    new data[MAX_USER_INFO_LENGTH], len;

    len += formatex(data[len],MAX_USER_INFO_LENGTH - len,"<meta charset=UTF-8><html><body><h4><b><br><br><br>%L<br><br>",id,"balloonInfoMsgTitle");
    len += formatex(data[len],MAX_USER_INFO_LENGTH - len,"%L<br>",id,"balloonLeavyCtrlNotAir");
    len += formatex(data[len],MAX_USER_INFO_LENGTH - len,"%L<b></h4></body></html>",id,"balloonControls");

    show_motd(id, data, "Balloon Info");
}

show_main_menu(id)
{
    new menuBody[MAX_MENU_LENGTH], len;

    len += formatex(menuBody[len],MAX_MENU_LENGTH - len, "%L", id, "balloonMenuMain");
    len += formatex(menuBody[len],MAX_MENU_LENGTH - len, "%L", id, (playerDataBool[messagePrompts][id] ? "balloonMenuHintsOn" : "balloonMenuHintsOff"));
    len += formatex(menuBody[len],MAX_MENU_LENGTH - len, "%L", id, (playerDataBool[keepBalloon][id] ? "balloonMenuKeepOn" : "balloonMenuKeepOff"));
    len += formatex(menuBody[len],MAX_MENU_LENGTH - len, "%L", id, "balloonMenuExit");

    show_menu(id, menuMainKeys, menuBody, -1, menuMainTitle);
}

/*
 *  Меню СЕСТЬ рисуется в двух вариантах: с пунктом "Авто-надутие"
 *  и без него. Пункт показывается, только если это разрешено кваром
 *  balloon_auto_inflate, шар ещё не надулся и авто-надутие не запущено.
 */
show_sit_menu(id, bool:withAuto = false)
{
    new menuBody[MAX_MENU_LENGTH];

    if(withAuto)
        formatex(menuBody, charsmax(menuBody), "%L", id, "balloonMenuSitAuto");
    else
        formatex(menuBody, charsmax(menuBody), "%L", id, "balloonMenuSit");

    show_menu(id, withAuto ? menuSitKeys : menuSitBaseKeys, menuBody, -1, menuSitTitle);
}

/*
 *  Доступность пункта "Авто-надутие" в меню СЕСТЬ.
 *  Проверка флага доступа сюда не входит: если шара нет или игрок
 *  в нём уже сидит, меню до этого пункта всё равно не доходит.
 */
stock bool:sit_menu_with_auto(id)
    return bool:cvarData[autoInflate] && !playerDataBool[isInflated][id] && !playerDataIntOne[autoInflating][id];

public menu_main_handler(id, key)
{
    if(key == 9)
        return PLUGIN_HANDLED;

    switch (key)
    {
        case 0: spawn_balloon(id);
        case 1: balloon_leave(id);
        case 2: remove_balloon(id);
        case 3: info_balloon(id);
        case 4: message_prompts(id);
        case 5: keep_balloon_toggle(id);
    }

    cmd_balloon(id);
    return PLUGIN_HANDLED;
}

public menu_sit_handler(id, key)
{
    if(key == 9)
        return PLUGIN_HANDLED;

    new slot_owner = find_balloon_by_owner(id);

    if(!slot_owner)
    {
        client_print(id, print_center, "%l", "balloonNoBalloon");
        return PLUGIN_HANDLED;
    }

    new ent = playerDataIntTwo[balloonEnt][slot_owner];

    //авто-надувание
    if(key == 1)
    {
        start_auto_inflate(id);
        return PLUGIN_HANDLED;
    }

    //ручное надувание
    if(key == 0)
    {
        if(!playerDataBool[isInflated][id])
        {
            if((playerDataFloat[frame][id]+cvarData[animStep]) >= balAnimMaxFrame || playerDataFloat[frame][id] >= balAnimMaxFrame)
            {
                play_animation(ent, animRiding);
                client_print(id, print_center, "%l", "balloonInflated");

                balloon_position_reset(id, ent);
                set_task(0.2, "time_task_ballon_free_anim", ent);

                playerDataBool[isInflated][id]=true;
            }
            else
            {
                if(playerDataBool[messagePrompts][id])
                    client_print(id, print_center, "%l", "balloonAnimHurry", floatround(balAnimMaxFrame-playerDataFloat[frame][id]));

                playerDataFloat[frame][id] += cvarData[animStep];
                set_entvar(ent, var_frame, playerDataFloat[frame][id]);

                new Float:origin[3];
                get_entvar(ent, var_origin, origin);

                update_burner(id, origin, true);
                show_sit_menu(id, sit_menu_with_auto(id));
            }

            return PLUGIN_HANDLED;
        }

        balloon_sit(id, slot_owner);
        return PLUGIN_HANDLED;
    }

    return PLUGIN_HANDLED;
}

/* ============================ СОЗДАНИЕ ШАРА ============================ */

spawn_balloon(id, bool:quiet = false)
{
    if(!is_user_alive(id))
    {
        if(!quiet)
            client_print(id, print_center, "%l", "balloonNeedAlive");
        return 0;
    }

    if(playerDataIntOne[rider][id])
    {
        if(!quiet)
            client_print(id, print_center, "%l", "balloonAlreadyRiding");
        return 0;
    }

    if(find_balloon_by_owner(id))
    {
        if(!quiet)
            client_print(id, print_center, "%l", "balloonAlreadyHave");
        return 0;
    }

    new slot = balloon_slot_alloc();

    if(!slot)
    {
        if(!quiet)
            client_print(id, print_center, "%l", "balloonTooMany");
        return 0;
    }

    new Float:origin[3], Float:angles[3];

    get_eye_origin(id, origin);
    get_entvar(id, var_angles, angles);

    new Float:yaw = angles[1] * deg2rad;

    origin[0] += floatcos(yaw) * cvarData[spawnDist];
    origin[1] += floatsin(yaw) * cvarData[spawnDist];

    clamp_point(origin);

    new ent = rg_create_entity("info_target", false);

    if(!ent)
    {
        if(!quiet)
            client_print(id, print_center, "%l", "balloonCreateFail");
        return 0;
    }

    engfunc(EngFunc_SetModel, ent, pluginResources[balModel]);

    set_entvar(ent, var_classname, balClassname);
    set_entvar(ent, var_solid,     SOLID_BBOX);
    set_entvar(ent, var_movetype,  MOVETYPE_FLY);
    set_entvar(ent, var_owner,     id);
    set_entvar(ent, var_velocity,  zeroVec);

    engfunc(EngFunc_SetSize, ent, balSizeMin, balSizeMax);

    set_entvar(ent, var_origin, origin);
    set_entvar(ent, var_angles, angles);

    drop_to_floor(ent);

    playerDataIntTwo[balloonEnt][slot]   = ent;
    playerDataIntTwo[balloonOwner][slot] = id;
    playerDataIntTwo[balloonRider][slot] = 0;

    set_entvar(ent, var_sequence, 1);

    playerDataBool[isInflated][id]=false;
    playerDataFloat[frame][id] = 0.0;

    if(!quiet)
    {
        client_print(id, print_center, "%l", "balloonSpawned");
        show_sit_menu(id, sit_menu_with_auto(id));
    }

    return slot;
}

/* ============================== КАМЕРА / ВИД =========================== */
/*
 * Режимы берутся из engine_const.inc:
 *      CAMERA_NONE       (0) -- обычный вид от первого лица;
 *      CAMERA_3RDPERSON  (1) -- камера из-за плеча;
 *      CAMERA_UPLEFT     (2) -- слева и сверху;
 *      CAMERA_TOPDOWN    (3) -- сверху вниз.
 * Текущий режим хранится в playerDataIntOne[cameraMode][id], чтобы
 * переключение шло по кругу 0 -> 1 -> 2 -> 3 -> 0.
 */

#define cameraModes 4

set_camera(id, mode)
{
    if(!is_user_connected(id))
        return;

    playerDataIntOne[cameraMode][id] = mode;
    set_view(id, mode);
}

reset_camera(id)
    set_camera(id, CAMERA_NONE);

/*
 * Переключение вида по альтернативному огню (правая кнопка мыши).
 * Реагируем только на фронт нажатия: при удержании кнопки view
 * не должен перещёлкиваться каждый кадр.
 */
/*
 * prevButtons -- имя намеренно не совпадает с полем enum buttonsOld:
 * в Pawn имя параметра не затеняет одноимённую константу enum, и
 * внутри функции она разобралась бы как константа, а не аргумент.
 *
 *
 * TODO: Сделать переключение камеры на выбор (что-бы не только перехват IN_ATTACK2, а были и другие кнопки, например перезарядка или еще чего)
 */
cycle_camera(id, buttons, prevButtons)
{
    if(buttons & IN_ATTACK2 == 0 || prevButtons & IN_ATTACK2 != 0)
        return;

    new mode = playerDataIntOne[cameraMode][id] + 1;

    if(mode >= cameraModes)
        mode = CAMERA_NONE;

    //Если вид от 1-го лица, аватар-моделька скрывается.
    if(mode == CAMERA_NONE)
    {
        set_entity_visibility(playerDataIntOne[avatarEnt][id], 0);
        set_entity_visibility(id, 1);
    }
    else
    {
        set_entity_visibility(playerDataIntOne[avatarEnt][id], 1);
        set_entity_visibility(id, 0);
    }

    set_camera(id, mode);
}

/* ============================ ПОСАДКА / ВЫХОД ========================== */

balloon_sit(id, slot)
{
    if(!has_balloon_access(id))
    {
        client_print(id, print_center, "%l", "balloonNoAccess");
        return;
    }

    if(id != playerDataIntTwo[balloonOwner][slot])
    {
        client_print(id, print_center, "%l", "balloonNotOwner");
        return;
    }

    if(!playerDataBool[isInflated][id])
    {
        client_print(id, print_center, "%l", "balloonNotInflated");
        return;
    }

    new ent = playerDataIntTwo[balloonEnt][slot];

    play_animation(ent, animRiding, 1.0)

    if(!ent || !is_entity(ent) || playerDataIntTwo[balloonRider][slot])
        return;

    if(!is_user_alive(id) || playerDataIntOne[rider][id])
        return;

    new Float:origin[3];
    get_entvar(ent, var_origin, origin);

    new Float:ground = get_ground_z(ent, origin);
    origin[2] = ground + cvarData[hoverHeight];

    clamp_point(origin);

    set_entvar(ent, var_origin, origin);

    playerDataIntOne[rider][id]      = slot;
    playerDataIntTwo[balloonRider][slot] = id;
    playerDataIntOne[menuShown][id]  = 1;
    playerDataIntOne[buttonsOld][id] = 0;
    playerDataFloat[useTime][id]    = 0.0;
    playerDataFloat[frameTime][id]  = get_gametime();
    flyVel[id][0]  = 0.0;
    flyVel[id][1]  = 0.0;
    flyVel[id][2]  = 0.0;

    set_entvar(id, var_movetype, MOVETYPE_NOCLIP);
    set_entvar(id, var_solid,    SOLID_NOT);
    set_entvar(id, var_maxspeed, 0.0);
    set_entvar(id, var_gravity,  0.0);
    set_entvar(id, var_velocity, zeroVec);

    new Float:p[3];

    p[0] = origin[0];
    p[1] = origin[1];
    p[2] = origin[2] + cvarData[avatarOffset];

    set_entvar(id, var_origin, p);

    set_entvar(id, var_solid, SOLID_NOT)
    set_entvar(id, var_movetype, MOVETYPE_NOCLIP)
    set_entity_visibility(id, 0)

    create_anim_ent(id)
    create_avatar_ent(id)

    new Float:entOrigin[3], Float:entAngles[3]

    get_entvar(id, var_origin, entOrigin)
    set_entvar(playerDataIntOne[animEnt][id], var_origin, entOrigin)

    get_entvar(ent, var_origin, entOrigin)
    entOrigin[2] += cvarData[avatarOffset]

    get_entvar(ent, var_angles, entAngles)

    set_entvar(playerDataIntOne[animEnt][id], var_origin, entOrigin)
    set_entvar(playerDataIntOne[animEnt][id], var_angles, entAngles)

    set_entvar(playerDataIntOne[avatarEnt][id], var_aiment, playerDataIntOne[animEnt][id])

    set_entity_visibility(playerDataIntOne[avatarEnt][id], 1)
    set_entity_visibility(ent, 1)

    set_entvar(ent, var_iuser1, id)

    get_entvar(ent, var_origin, entOrigin)
    get_entvar(ent, var_angles, entAngles)

    play_animation(playerDataIntOne[animEnt][id], animRiding, 1.0)
    set_task(1.0, "camera_changer", id);

    if(playerDataBool[messagePrompts][id])
    {
        client_print(id, print_center, "%l", "balloonControls");

        /*
         *  Принудительное удержание подсказки по управлению (квар
         *  balloon_controls_msg): серия задач reload_controls_msg
         *  перерисовывает сообщение, а на время её отработки подавляется
         *  подсказка про CTRL на земле (controlsMsgPause).
         *  При выключенном кваре сообщение просто выводится один раз.
         */
        if(cvarData[controlsMsg])
        {
            playerDataBool[controlsMsgPause][id] = true;

            set_task(5.2, "controls_msg_off", id);
            set_task(1.0, "reload_controls_msg", id, .flags = "a", .repeat = 5);
        }
    }
}

public controls_msg_off(id)
{
    if(is_user_connected(id))
        playerDataBool[controlsMsgPause][id] = false;
}

public reload_controls_msg(id)
{
    if(is_user_alive(id))
        client_print(id, print_center, "%l", "balloonControls");
}

public camera_changer(id)
    set_camera(id, CAMERA_3RDPERSON);

create_anim_ent(id)
{
    if(is_nullent(playerDataIntOne[avatarEnt][id]))
        playerDataIntOne[animEnt][id] = rg_create_entity("info_target", false)

    set_entvar(playerDataIntOne[animEnt][id], var_classname, "AnimeEnt")
    set_entvar(playerDataIntOne[animEnt][id], var_owner, id)
    set_entvar(playerDataIntOne[animEnt][id], var_movetype, MOVETYPE_NOCLIP)
    set_entvar(playerDataIntOne[animEnt][id], var_gravity, 1.0)

    engfunc(EngFunc_SetModel, playerDataIntOne[animEnt][id], pluginResources[balAnim])
    engfunc(EngFunc_SetSize, playerDataIntOne[animEnt][id], {-16.0, -16.0, 0.0}, {16.0, 16.0, 72.0})

    set_entvar(playerDataIntOne[animEnt][id], var_solid, SOLID_NOT)
    set_entvar(playerDataIntOne[animEnt][id], var_nextthink, get_gametime() + 0.1)
}

create_avatar_ent(id)
{
    if(is_nullent(playerDataIntOne[avatarEnt][id]))
        playerDataIntOne[avatarEnt][id] = rg_create_entity("info_target", false)

    set_entvar(playerDataIntOne[avatarEnt][id], var_classname, "AvatarEnt")
    set_entvar(playerDataIntOne[avatarEnt][id], var_owner, id)
    set_entvar(playerDataIntOne[avatarEnt][id], var_movetype, MOVETYPE_FOLLOW)
    set_entvar(playerDataIntOne[avatarEnt][id], var_solid, SOLID_NOT)

    new playerModel[MAX_RESOURCE_PATH_LENGTH]
    get_entvar(id, var_model, playerModel, charsmax(playerModel))

    engfunc(EngFunc_SetModel, playerDataIntOne[avatarEnt][id], playerModel)

    set_entvar(playerDataIntOne[avatarEnt][id], var_body, get_entvar(id, var_body))
    set_entvar(playerDataIntOne[avatarEnt][id], var_skin, get_entvar(id, var_skin))

    set_entvar(playerDataIntOne[avatarEnt][id], var_renderamt, get_entvar(id, var_renderamt))

    new Float:color[3]
    get_entvar(id, var_rendercolor, color)

    set_entvar(playerDataIntOne[avatarEnt][id], var_rendercolor, color)
    set_entvar(playerDataIntOne[avatarEnt][id], var_renderfx, get_entvar(id, var_renderfx))
    set_entvar(playerDataIntOne[avatarEnt][id], var_rendermode, get_entvar(id, var_rendermode))

    set_entity_visibility(playerDataIntOne[avatarEnt][id], 0)
}

public balloon_auto_leave(taskId)
{
    taskId -= taskIdAutoLeave;

    playerDataBool[autoLeavePending][taskId] = false;

    if(playerDataBool[fireActive][taskId])
        return;

    playerDataFloat[frame][taskId]=balAnimMaxFrame;
    balloon_leave(taskId);
}

public balloon_leave(id)
{
    if(playerDataBool[autoLeavePending][id])
    {
        remove_task(id + taskIdAutoLeave);
        playerDataBool[autoLeavePending][id] = false;
    }

    stop_auto_inflate(id);
    kill_burner(id);

    new slot = playerDataIntOne[rider][id];

    if(!slot)
        return;

    playerDataIntOne[rider][id]      = 0;
    playerDataIntTwo[balloonRider][slot] = 0;
    playerDataIntOne[menuShown][id]  = 0;
    flyVel[id][0]  = 0.0;
    flyVel[id][1]  = 0.0;
    flyVel[id][2]  = 0.0;
    playerDataBool[isInflated][id]=false;

    set_entity_visibility(id, 1)
    set_entity_visibility(playerDataIntOne[avatarEnt][id], 0)
    reset_camera(id);

    if(is_user_alive(id))
    {
        set_entvar(id, var_movetype, MOVETYPE_WALK);
        set_entvar(id, var_solid,    SOLID_SLIDEBOX);
        set_entvar(id, var_maxspeed, cvarData[playerSpeed]);
        set_entvar(id, var_gravity,  1.0);
        set_entvar(id, var_velocity, zeroVec);

        drop_to_floor(id);

        new Float:origin[3];
        get_entvar(id, var_origin, origin);

        origin[2] += cvarData[seatOffset];
        set_entvar(id, var_origin, origin);

        playerDataBool[stopUseLeavePlayer][id] = true;
    }

    new ids[3];
    ids[0]=id;

    new ent = playerDataIntTwo[balloonEnt][slot];
    set_task(0.1, "balloonLeaveDownSpeed", ent + taskIdLeaveDownSpeed, ids, sizeof ids, .flags="b");
}

/* ================================= ОТВЯЗКА ШАРА ОТ ИГРОКА И АНИМАЦИЯ СДУВАНИЯ В РУЧНУЮ ПО ФРЕЙМАМ ================================ */

public balloonLeaveDownSpeed(ids[], ent)
{
    new id = ids[0];
    ent -= taskIdLeaveDownSpeed;

    /*
     *  Задача привязана к СТАРОМУ шару. Если игрок уже сидит в новом
     *  (пункт "шар на раунд" выдаёт новый шар на респауне) -- задача
     *  устарела: иначе она уронила бы игрока и запустила сдутие уже
     *  нового шара.
     */
    if(playerDataIntOne[rider][id])
    {
        remove_task(ent + taskIdLeaveDownSpeed);
        return;
    }

    new bool:onGround=false;
    new Float:origin[3], Float:end[3];

    if(ent && is_entity(ent))
    {
        if(!is_user_alive(id))
        {
            get_entvar(ent, var_origin, origin);

            end[0] = origin[0];
            end[1] = origin[1];
            end[2] = origin[2] - cvarData[speedDownBallon];

            onGround = !is_free_pos(ent, origin, end);

            if(!onGround)
                set_entvar(ent, var_origin, end);
            else
            {
                set_entvar(ent, var_origin, origin);

                remove_task(ent+taskIdLeaveDownSpeed);
                start_deflate_anim(id, ent);
            }
        }
        else
        {
            get_entvar(id, var_origin, origin);

            end[0] = origin[0];
            end[1] = origin[1];
            end[2] = origin[2] - cvarData[speedDownBallon];

            onGround = !is_free_pos(id, origin, end);

            if(onGround)
            {
                set_entvar(ent, var_origin, origin);
                start_deflate_anim(id, ent);

                remove_task(ent+taskIdLeaveDownSpeed);
            }
            else
            {
                get_entvar(ent, var_origin, origin);

                end[0] = origin[0];
                end[1] = origin[1];
                end[2] = origin[2] - cvarData[speedDownBallon];

                onGround = !is_free_pos(ent, origin, end);

                if(onGround)
                {
                    set_entvar(ent, var_origin, origin);
                    start_deflate_anim(id, ent);

                    remove_task(ent+taskIdLeaveDownSpeed);
                }
                else
                    set_entvar(ent, var_origin, end);
            }
        }
    }
}

/*
 *  Утилизация шара после потери игрока (смерть / отключение):
 *      disposeMode = 1 -- шар сдувается с анимацией обратных кадров;
 *      disposeMode = 0 -- шар исчезает сразу вместе со слотом.
 *  В режиме удаления обязательно гасятся обе задачи, привязанные к шару
 *  и игроку: иначе отложенное падение/сдутие достанет следующий шар.
 */
dispose_balloon(id, slot)
{
    new ent = playerDataIntTwo[balloonEnt][slot];

    if(!ent || !is_entity(ent))
        return;

    if(cvarData[disposeMode])
    {
        start_deflate_anim(id, ent);
        return;
    }

    remove_task(ent + taskIdLeaveDownSpeed);
    remove_task(id + taskIdDeflate);

    kill_burner(id);
    balloon_slot_free(slot);
}

start_deflate_anim(id, ent)
{
    /* игрок уже в шаре -- сдувать нечего, иначе сдуется новый шар */
    if(playerDataIntOne[rider][id])
        return;

    set_entvar(ent, var_movetype, MOVETYPE_NOCLIP);
    set_entvar(ent, var_aiment,   0);
    set_entvar(ent, var_velocity, zeroVec);

    set_entvar(ent, var_sequence, 1);
    set_entvar(ent, var_frame, balAnimMaxFrame);
    set_entvar(ent, var_framerate, 0.0);

    playerDataFloat[frame][id]=balAnimMaxFrame;
    set_task(0.1, "deflate_anim_frame", id+taskIdDeflate, .flags="b");
}

public deflate_anim_frame(id)
{
    id -= taskIdDeflate;

    /*
     *  Сдутие ищет шар по владельцу, а не по своей сущности: если игрок
     *  уже сел в новый шар, эта задача устарела и должна быть снята.
     */
    if(playerDataIntOne[rider][id])
    {
        remove_task(id + taskIdDeflate);
        return;
    }

    new slot2 = find_balloon_by_owner(id);

    if(!slot2)
    {
        remove_task(id + taskIdDeflate);
        return;
    }

    new ent = playerDataIntTwo[balloonEnt][slot2];

    if(!ent || !is_entity(ent))
    {
        remove_task(id + taskIdDeflate);
        return;
    }

    if((playerDataFloat[frame][id]-cvarData[animStep]) < 0.0)
    {
        set_entvar(ent, var_frame, 0.0);
        playerDataFloat[frame][id] = 0.0;
        play_animation(ent, animSpeedUp, 0.0);
        playerDataBool[stopUseLeavePlayer][id]=false;
        remove_task(taskIdDeflate+id);
        return;
    }
    else
        playerDataFloat[frame][id] -= cvarData[animStep];

    set_entvar(ent, var_frame, playerDataFloat[frame][id]);

}

/* ========================= АВТО-НАДУВАНИЕ ШАРА ПО КАДРАМ ========================= */
/*
 *  Работает по тому же принципу, что и сдувание (deflate_anim_frame):
 *  периодическая задача двигает var_frame шара на balloon_anim_step
 *  за тик, от 0 до balAnimMaxFrame. Отличие от ручного надувания
 *  только в источнике шагов -- не нажатия меню, а таймер.
 *  Задача ставится на ключ id + taskIdAutoInflate (set_task не
 *  возвращает taskid), поэтому снимается по тому же ключу.
 */

start_auto_inflate(id)
{
    if(!cvarData[autoInflate])
        return;

    if(!find_balloon_by_owner(id))
    {
        client_print(id, print_center, "%l", "balloonNoBalloon");
        return;
    }

    if(playerDataBool[isInflated][id] || playerDataIntOne[autoInflating][id])
        return;

    playerDataIntOne[autoInflating][id] = 1;
    playerDataFloat[frame][id]=0.0;

    client_print(id, print_center, "%l", "balloonAutoInflateStart");
    set_task(0.1, "auto_inflate_frame", id + taskIdAutoInflate, .flags = "b");
}

stop_auto_inflate(id)
{
    if(!playerDataIntOne[autoInflating][id])
        return;

    remove_task(id + taskIdAutoInflate);
    playerDataIntOne[autoInflating][id] = 0;
}

public auto_inflate_frame(taskId)
{
    taskId -= taskIdAutoInflate;

    new id = taskId;

    if(!is_user_alive(id) || !playerDataIntOne[autoInflating][id])
    {
        stop_auto_inflate(id);
        return;
    }

    new slot = find_balloon_by_owner(id);

    if(!slot)
    {
        stop_auto_inflate(id);
        return;
    }

    new ent = playerDataIntTwo[balloonEnt][slot];

    if(!ent || !is_entity(ent))
    {
        stop_auto_inflate(id);
        return;
    }

    /* кадр дошёл до конца -- шар надулся, дальше делать нечего */
    if((playerDataFloat[frame][id]+cvarData[animStep]) >= balAnimMaxFrame || playerDataFloat[frame][id] >= balAnimMaxFrame)
    {
        play_animation(ent, animRiding);

        playerDataBool[isInflated][id] = true;
        stop_auto_inflate(id);

        client_print(id, print_center, "%l", "balloonInflated");
        show_sit_menu(id, sit_menu_with_auto(id));

        playerDataFloat[frame][id]=0.0;

        balloon_position_reset(id, ent);
        set_task(0.2, "time_task_ballon_free_anim", ent);

        return;
    }

    playerDataFloat[frame][id] += cvarData[animStep];

    if(playerDataFloat[frame][id] > balAnimMaxFrame || (playerDataFloat[frame][id]+cvarData[animStep]) >= balAnimMaxFrame)
        playerDataFloat[frame][id] = balAnimMaxFrame;

    set_entvar(ent, var_frame, playerDataFloat[frame][id]);

    new Float:origin[3];
    get_entvar(ent, var_origin, origin);

    update_burner(id, origin, true);
}

balloon_position_reset(id, ent)
{
    new Float:angles[3];

    get_entvar(id, var_angles, angles);
    set_entvar(ent, var_angles, angles);
}

public time_task_ballon_free_anim(ent)
    play_animation(ent, animBalloonFree, cvarData[speedAnimBaloonFree]); //СВОБОДНАЯ АНИМАЦИЯ ШАРА (КОГДА ШАР БЕЗДЕЙСТВУЕТ)

/* ================================= ХУКИ ================================ */

public rg_hook_restart_round()
{
    for (new id = 1; id <= MaxClients; id++)
    {
        if(playerDataIntOne[rider][id])
            balloon_leave(id);
    }

    for (new i = 1; i <= balMax; i++)
    {
        if(!playerDataIntTwo[balloonEnt][i])
            continue;

        balloon_slot_free(i);
    }
}

/*
 *  Пункт "шар на раунд": выдаёт игроку НОВЫЙ надутой шар и сразу
 *  сажает в него. Вызывается отложенно из rg_hook_spawn -- к этому
 *  моменту игрок заспавнен и жив.
 */
public keep_sit_task(id)
{
    if(!is_user_alive(id) || playerDataIntOne[rider][id])
        return;

    if(!playerDataBool[keepBalloon][id])
        return;

    new slot = find_balloon_by_owner(id);

    if(!slot)
        slot = spawn_balloon(id, true);

    if(!slot)
        return;

    new ent = playerDataIntTwo[balloonEnt][slot];

    if(!ent || !is_entity(ent))
        return;

    /* надутое состояние сразу: кадр в конец надутия */
    set_entvar(ent, var_movetype,  MOVETYPE_NOCLIP);
    set_entvar(ent, var_sequence,  1);
    set_entvar(ent, var_framerate, 0.0);
    set_entvar(ent, var_frame,     balAnimMaxFrame);

    playerDataFloat[frame][id]     = balAnimMaxFrame;
    playerDataBool[isInflated][id] = true;

    /*
     *  Свободную анимацию (парение вверх-вниз) здесь ставить НЕЛЬЗЯ:
     *  игрок садится сразу же, и парение перебило бы анимацию полёта.
     */
    balloon_sit(id, slot);
}

public rg_hook_prethink(id)
{
    if(!is_user_connected(id))
        return;

    new buttons = get_entvar(id, var_button);
    new slot = playerDataIntOne[rider][id];

    if(!is_user_alive(id))
    {
        if(slot)
            balloon_leave(id);
        return;
    }

    if(slot)
    {
        if(buttons & IN_USE)
        {
            new Float:now = get_gametime();

            if(now - playerDataFloat[useTime][id] >= cvarData[useDelay])
            {
                playerDataFloat[useTime][id] = now;
                balloon_leave(id);
                return;
            }
        }

        handle_flight(id, slot, buttons);
    }
    else
        if(!playerDataBool[stopUseLeavePlayer][id])
            touch_ent(id);
}

public rg_hook_reset_maxspeed(id)
{
    if(playerDataIntOne[rider][id])
        set_entvar(id, var_maxspeed, 0.0);
}

public rg_hook_spawn(id)
{
    if(!mapReady)
        compute_map_bounds();

    reset_camera(id);
    kill_burner(id);

    playerDataIntOne[rider][id]     = 0;
    playerDataIntOne[menuShown][id] = 0;
    playerDataIntOne[buttonsOld][id] = 0;
    playerDataFloat[useTime][id]   = 0.0;
    playerDataFloat[frameTime][id] = 0.0;
    playerDataFloat[mapWarnTime][id] = 0.0;
    flyVel[id][0] = 0.0;
    flyVel[id][1] = 0.0;
    flyVel[id][2] = 0.0;
    playerDataBool[isInflated][id]=false;
    playerDataBool[stopUseLeavePlayer][id]=false;

    stop_auto_inflate(id);
    set_entity_visibility(playerDataIntOne[avatarEnt][id], 0)

    /*
     *  Пункт "шар на раунд": откладываем выдачу шара и посадку в него,
     *  чтобы всё прошло уже после завершения спавна игрока.
     */
    if(playerDataBool[keepBalloon][id])
        set_task(1.0, "keep_sit_task", id);
}

public rg_hook_killed(id)
{
    stop_auto_inflate(id);

    if(!playerDataIntOne[rider][id])
        return;

    new slot = playerDataIntOne[rider][id];

    playerDataIntOne[rider][id]      = 0;
    playerDataIntTwo[balloonRider][slot] = 0;
    flyVel[id][0]  = 0.0;
    flyVel[id][1]  = 0.0;
    flyVel[id][2]  = 0.0;
    playerDataBool[isInflated][id]=false;
    kill_burner(id);

    reset_camera(id);
    set_entity_visibility(playerDataIntOne[avatarEnt][id], 0)

    dispose_balloon(id, slot);
}

/* ================================= ПОЛЁТ =============================== */

handle_flight(id, slot, buttons)
{
    new ent = playerDataIntTwo[balloonEnt][slot];

    if(!ent || !is_entity(ent))
    {
        playerDataIntOne[rider][id] = 0;
        kill_burner(id);
        return;
    }

    cycle_camera(id, buttons, playerDataIntOne[buttonsOld][id]);
    playerDataIntOne[buttonsOld][id] = buttons;

    new Float:now = get_gametime();
    new Float:dt  = now - playerDataFloat[frameTime][id];

    if(dt <= 0.0 || dt > 0.2)
        dt = 0.05;

    playerDataFloat[frameTime][id] = now;

    new Float:angles[3];
    get_entvar(id, var_angles, angles);

    new Float:yaw = angles[1] * deg2rad;
    new Float:sy  = floatsin(yaw);
    new Float:cy  = floatcos(yaw);

    new Float:dirX = 0.0;
    new Float:dirY = 0.0;

    if(buttons & IN_FORWARD)
    {
        dirX += cy;
        dirY += sy;
    }

    if(buttons & IN_BACK)
    {
        dirX -= cy;
        dirY -= sy;
    }

    if(buttons & IN_MOVERIGHT)
    {
        dirX += sy;
        dirY -= cy;
    }

    if(buttons & IN_MOVELEFT)
    {
        dirX -= sy;
        dirY += cy;
    }

    new Float:origin[3];
    get_entvar(ent, var_origin, origin);

    if( buttons & (IN_JUMP | IN_DUCK) != 0 )
    {
        if(playerDataBool[playerAnimation][id])
        {
            play_animation(playerDataIntOne[animEnt][id], animSpeedUpLoot, 0.2);
            playerDataBool[playerAnimation][id]=false;
        }
    }

    if( buttons & (IN_FORWARD | IN_BACK | IN_MOVELEFT | IN_MOVERIGHT ) != 0 && buttons & (IN_JUMP | IN_DUCK) == 0 )
    {
        origin[2] += cvarData[flyStepPlus];

        if(!playerDataBool[playerAnimation][id])
        {
            playerDataBool[playerAnimation][id] = true;
            play_animation(playerDataIntOne[animEnt][id], animRiding, 1.0);
        }
    }

    /* нормализация, чтобы по диагонали не было быстрее */
    new Float:len = floatsqroot(dirX * dirX + dirY * dirY);

    if(len > 0.0)
    {
        dirX = dirX / len * cvarData[flySpeed];
        dirY = dirY / len * cvarData[flySpeed];
    }

    /* плавный разгон / торможение */
    new Float:k = cvarData[flyAccel] * dt;

    if(k > 1.0)
        k = 1.0;

    flyVel[id][0] += (dirX - flyVel[id][0]) * k;
    flyVel[id][1] += (dirY - flyVel[id][1]) * k;

    /* мягкое торможение у стен карты: чем ближе к краю, тем медленнее */
    new Float:edge = map_edge_factor(origin);

    if(edge < 1.0)
    {
        flyVel[id][0] *= edge;
        flyVel[id][1] *= edge;
    }

    /* движение по осям; blocked* -- упёрлись ли в геометрию */
    new Float:next[3];
    new bool:blockedX = false;
    new bool:blockedY = false;

    next[0] = origin[0] + flyVel[id][0] * dt;
    next[1] = origin[1];
    next[2] = origin[2];

    if(is_free_pos(ent, origin, next))
        origin[0] = next[0];
    else
    {
        flyVel[id][0] = 0.0;
        blockedX = true;
    }

    next[0] = origin[0];
    next[1] = origin[1] + flyVel[id][1] * dt;
    next[2] = origin[2];

    if(is_free_pos(ent, origin, next))
        origin[1] = next[1];
    else
    {
        flyVel[id][1] = 0.0;
        blockedY = true;
    }

    /* вертикаль */
    new Float:dz = 0.0;
    new bool:blockedZ = false;

    if(buttons & IN_JUMP)
        dz = cvarData[vertSpeed] * dt;
    else if(buttons & IN_DUCK)
        dz = -cvarData[vertSpeed] * dt;
    else
    {
        new Float:ground   = get_ground_z(ent, origin);
        new Float:targetZ  = ground + cvarData[hoverHeight];
        new Float:maxStep  = cvarData[vertSpeed] * dt;

        dz = (targetZ - origin[2]) * cvarData[heightLerp] * dt;

        if(dz >  maxStep)
            dz =  maxStep;
        if(dz < -maxStep)
            dz = -maxStep;
    }

    next[0] = origin[0];
    next[1] = origin[1];
    next[2] = origin[2] + dz;

    new bool:check=false;

    if( buttons & (IN_FORWARD | IN_BACK | IN_MOVELEFT | IN_MOVERIGHT | IN_JUMP | IN_DUCK) == 0 )
        next[2] -= cvarData[flyStepMinus];
    if(is_free_pos(ent, origin, next))
    {
        origin[2] = next[2];

        if( buttons & (IN_FORWARD | IN_BACK | IN_MOVELEFT | IN_MOVERIGHT | IN_JUMP | IN_DUCK) == 0 )
        {
            kill_burner(id);
            check=true;
        }
    }
    else if(buttons & (IN_JUMP | IN_DUCK))
        blockedZ = true;

    /* --- кабинка не должна уходить под землю --- */
    new Float:floorZ = get_ground_z(ent, origin) + cvarData[seatOffset] + 16.0;

    if(origin[2] < floorZ)
    {
        origin[2] = floorZ;

        if(buttons & IN_DUCK)
            blockedZ = true;
    }

    /* --- жёсткий предохранитель по bbox карты --- */
    new clampMask = apply_map_bounds(id, origin);

    if(clampMask & (1 << 0)) flyVel[id][0] = -flyVel[id][0] * cvarData[mapBounce];
    if(clampMask & (1 << 1)) flyVel[id][1] = -flyVel[id][1] * cvarData[mapBounce];

    /*
     * HUD о границе карты: показываем, когда игрок пытается лететь,
     * но все оси его движения заблокированы (упёрся в пол/потолок/стену).
     */
    if( ((dirX == 0.0) || blockedX) && ((dirY == 0.0) || blockedY) && (dirX != 0.0 || dirY != 0.0 || blockedZ) )
        notify_map_edge(id);

    /*
     * "на земле" определяем трассировкой коллизий вниз, а не арифметикой
     * по floorZ: get_ground_z трассирует от центра шара и на высоте
     * парения вернёт точку ниже origin, из-за чего проверка пола лжёт.
     */
    new onGround = !is_free_pos(ent, origin, next);

    if( buttons & (IN_FORWARD | IN_BACK | IN_MOVELEFT | IN_MOVERIGHT | IN_JUMP | IN_DUCK) == 0 && playerDataBool[fireActive][id] && onGround )
    {
        if(!playerDataBool[controlsMsgPause][id] && playerDataBool[messagePrompts][id])
        {
            if(playerDataBool[saveMsgVal][id])
            {
                client_print(id, print_center, "%l", "balloonLeavyCtrlNotAir");
                playerDataBool[saveMsgVal][id]=false;
            }
        }
    }

    new onlyDuck = ( buttons & IN_DUCK != 0 && buttons & (IN_FORWARD | IN_BACK | IN_MOVELEFT | IN_MOVERIGHT | IN_JUMP) == 0 );
    new buttonsNotNull = ( buttons & (IN_FORWARD | IN_BACK | IN_MOVELEFT | IN_MOVERIGHT | IN_JUMP | IN_DUCK) != 0 );

    if( onlyDuck )
        kill_burner(id);
    else if( !check )
    {
        update_burner(id, origin);

        if(buttonsNotNull)
            playerDataBool[saveMsgVal][id]=true;
    }

    /*
     * Авто-слезание: зажат только CTRL, горелка не горит и шар стоит
     * на земле. Задача создаётся один раз (autoLeavePending), при отмене
     * условия снимается -- иначе она копировалась бы каждый кадр.
     * set_task не возвращает taskid, поэтому задача ставится на id с
     * offset-ом taskIdAutoLeave и снимается по этому же ключу.
     */
    if( onlyDuck && !playerDataBool[fireActive][id] && onGround )
    {
        if(!playerDataBool[autoLeavePending][id])
        {
            playerDataBool[autoLeavePending][id] = true;
            set_task(cvarData[autoLeaveDelay], "balloon_auto_leave", id + taskIdAutoLeave);

            return;
        }
    }
    else if(playerDataBool[autoLeavePending][id])
    {
        remove_task(id + taskIdAutoLeave);
        playerDataBool[autoLeavePending][id] = false;
    }

    set_entvar(ent, var_origin, origin);

    if( cvarData[followAngles] )
        set_entvar(ent, var_angles, angles);

    set_entvar(ent, var_velocity, zeroVec);

    new Float:p[3];

    p[0] = origin[0];
    p[1] = origin[1];
    p[2] = origin[2] + cvarData[avatarOffset];

    set_entvar(id, var_origin, p);
    set_entvar(id, var_velocity, zeroVec);
    set_entvar(id, var_maxspeed, 0.0);

    set_entvar(playerDataIntOne[animEnt][id], var_origin, p);
    set_entvar(playerDataIntOne[animEnt][id], var_angles, angles);
    set_entvar(playerDataIntOne[animEnt][id], var_velocity, zeroVec);
    set_entvar(playerDataIntOne[animEnt][id], var_maxspeed, 0.0);
}

/* ============================== КАСАНИЕ ================================ */

touch_ent(id)
{
    new Float:p[3];
    get_entvar(id, var_origin, p);

    for (new i = 1; i <= balMax; i++)
    {
        new ent = playerDataIntTwo[balloonEnt][i];

        if(!ent)
            continue;

        if(!is_entity(ent))
        {
            balloon_slot_free(i);
            continue;
        }

        if(playerDataIntTwo[balloonRider][i])
            continue;

        new Float:b[3];
        get_entvar(ent, var_origin, b);

        new Float:dx = p[0] - b[0];
        new Float:dy = p[1] - b[1];
        new Float:dz = p[2] - b[2];
        new Float:dist = floatsqroot(dx * dx + dy * dy + dz * dz);

        if(dist <= cvarData[touchDist] && !playerDataBool[stopUseLeavePlayer][id])
        {
            if(!playerDataIntOne[menuShown][id])
            {
                playerDataIntOne[menuShown][id] = 1;
                show_sit_menu(id, sit_menu_with_auto(id));
            }

            return;
        }
    }

    playerDataIntOne[menuShown][id] = 0;
}

/* ============================== HUD о границе карты (с кулдауном) ============================== */

notify_map_edge(id)
{
    /* balloon_map_warn = 0 полностью выключает предупреждение о границе */
    if(!cvarData[mapEdgeHud] || !is_user_connected(id))
        return;

    new Float:now = get_gametime();

    if(now - playerDataFloat[mapWarnTime][id] < cvarData[mapWarnCooldown])
        return;

    playerDataFloat[mapWarnTime][id] = now;

    /* разбор цвета выполняется не чаще, чем раз в mapWarnCooldown */
    new red = 255, green = 40, blue = 40;
    parse_hud_color(hudColorStr, red, green, blue);

    set_hudmessage(.red = red, .green = green, .blue = blue,
        .x = cvarData[hudX], .y = cvarData[hudY], .holdtime = 1.5);

    show_hudmessage(id, "%l", "balloonMapEdge");
}

/* ============================== СЛУЖЕБНОЕ ============================== */

/*
 *  Доступ к шару. Логика намеренно мягкая:
 *      balloon_need_flag = 0        -- проверяем всем, доступ открыт;
 *      balloon_flag пустой          -- проверять нечем, доступ открыт;
 *      read_flags() вернул 0        -- в кваре мусор, доступ открыт.
 *  То есть блокировка включается только осознанной настройкой.
 */
stock bool:has_balloon_access(id)
{
    if(!cvarData[needAccessFlag] || !accessFlagStr[0])
        return true;

    new userFlags = get_user_flags(id) & read_flags(accessFlagStr);

    return userFlags != 0;
}

/*
 *  Разбор строки цвета HUD формата "R G B" (допустимы пробелы и
 *  запятые как разделители). Каждое значение ограничивается 255.
 *  Если строка не разобралась, вызывающий код остаётся с дефолтом.
 *  Возвращает число успешно разобранных компонентов (0..3).
 */
stock parse_hud_color(const str[], &red, &green, &blue)
{
    new pos = 0;
    new parsed = 0;

    for (new i = 0; i < 3; i++)
    {
        while(str[pos] == ' ' || str[pos] == ',')
            pos++;

        if(!str[pos])
            break;

        new val = 0;
        new digits = 0;

        while('0' <= str[pos] <= '9')
        {
            val = val * 10 + (str[pos] - '0');
            pos++;
            digits++;
        }

        /* не цифра -- строка мусорная, дальше разбирать нечего */
        if(!digits)
            break;

        if(val > 255)
            val = 255;

        switch (i)
        {
            case 0: red   = val;
            case 1: green = val;
            case 2: blue  = val;
        }

        parsed++;
    }

    return parsed;
}

balloon_slot_alloc()
{
    new count    = 0;
    new freeSlot = 0;

    for (new i = 1; i <= balMax; i++)
    {
        if(playerDataIntTwo[balloonEnt][i] && !is_entity(playerDataIntTwo[balloonEnt][i]))
            balloon_slot_free(i);

        if(playerDataIntTwo[balloonEnt][i])
        {
            count++;
        }
        else if(!freeSlot)
        {
            freeSlot = i;
        }
    }

    /* лимит шаров на карте задаётся кваром balloon_max */
    if(count >= cvarData[maxBalloons])
        return 0;

    return freeSlot;
}

balloon_slot_free(slot)
{
    /* если на шаре кто-то сидит -- сначала высаживаем, чтобы вернуть ему вид и движение */
    new riderId = playerDataIntTwo[balloonRider][slot];

    if(riderId && playerDataIntOne[rider][riderId] == slot)
        balloon_leave(riderId);

    new ent = playerDataIntTwo[balloonEnt][slot];

    if(ent && is_entity(ent))
        rg_remove_entity(ent);

    playerDataIntTwo[balloonEnt][slot]   = 0;
    playerDataIntTwo[balloonOwner][slot] = 0;
    playerDataIntTwo[balloonRider][slot] = 0;
}

public client_disconnected(id)
{
    stop_auto_inflate(id);
    kill_burner(id);

    new slot = playerDataIntOne[rider][id];

    if(slot)
    {
        playerDataIntTwo[balloonRider][slot] = 0;
        dispose_balloon(id, slot);
    }

    playerDataIntOne[rider][id]     = 0;
    playerDataIntOne[menuShown][id] = 0;
    playerDataIntOne[buttonsOld][id] = 0;
    playerDataFloat[useTime][id]   = 0.0;
    playerDataFloat[frameTime][id] = 0.0;
    playerDataFloat[mapWarnTime][id] = 0.0;
    flyVel[id][0] = 0.0;
    flyVel[id][1] = 0.0;
    flyVel[id][2] = 0.0;
    playerDataBool[isInflated][id]=false;
    playerDataBool[stopUseLeavePlayer][id]=false;
    playerDataBool[keepBalloon][id]=false;

    set_entity_visibility(playerDataIntOne[avatarEnt][id], 0);

    for (new i = 1; i <= balMax; i++)
    {
        if(playerDataIntTwo[balloonOwner][i] == id)
            balloon_slot_free(i);
    }
}

/* ============================ УДАЛЕНИЕ ШАРА ============================ */

find_balloon_by_owner(id)
{
    for (new i = 1; i <= balMax; i++)
    {
        if(playerDataIntTwo[balloonEnt][i] && is_entity(playerDataIntTwo[balloonEnt][i]) && playerDataIntTwo[balloonOwner][i] == id)
            return i;
    }

    return 0;
}

remove_balloon(id)
{
    new slot = playerDataIntOne[rider][id];

    if(!slot)
        slot = find_balloon_by_owner(id);

    if(!slot)
    {
        client_print(id, print_center, "%l", "balloonNoBalloon");
        return;
    }

    if(playerDataIntOne[rider][id] == slot)
        balloon_leave(id);

    balloon_slot_free(slot);
    kill_burner(id);

    client_print(id, print_center, "%l", "balloonRemoved");

    playerDataBool[isInflated][id]=false;
    playerDataBool[stopUseLeavePlayer][id]=false;
}

/* ============================== ГОРЕЛКА ================================ */

/*
 * Огонь горелки: цепочка env_sprite вдоль вертикали от центра кабинки
 * (низ) к центру шара (верх) -- сопло узкое, пламя расширяется кверху.
 * Работает, пока игрок держит WASD+SPACE; при отпускании гаснет.
 * По образцу CreateMuzzleFlash из reapi_molotov.
*/
update_burner(id, Float:origin[3], bool:inflateMode = false)
{
    new layers = cvarData[fireLayers];

    if(layers > balFireLayers)
        layers = balFireLayers;

    new bool:firstLayer = true;

    for (new i = 0; i < layers; i++)
    {
        new spr = burner[id][i];

        /*
         *  Пламя -- цепочка спрайтов над viewpoint игрока:
         *  первый слой на BAL_HEAD_HEIGHT, каждый следующий выше
         *  на BAL_fireStep.
         *  var_origin задаётся ДО dllfunc(DLLFunc_Spawn) и каждый
         *  кадр: шар летит, игрок вместе с ним, но origin спрайта
         *  (MOVETYPE_NONE) сам не обновляется -- без перестановки
         *  слои остались бы в точке первого спавна.
        */
        new Float:p[3];

        p[0] = origin[0];
        p[1] = origin[1];
        if(!inflateMode)
            p[2] = origin[2] + cvarData[fireHeadHeight] + float(i) * cvarData[fireStep];
        else
            p[2] = ((balAnimMaxFrame-playerDataFloat[frame][id]) < 65.0 ? (origin[2] + cvarData[fireHeadHeight] + float(i) * cvarData[fireStep]) : (origin[2]+20.0));
            //пояснение: когда ШАР надувается, изначально огонь поддается маленький, как только ШАР надулся достаточно, появляется более сильное пламя вверх.

        if(!spr || !is_entity(spr))
        {
            spr = rg_create_entity("env_sprite", false);

            if(!spr)
                continue;

            set_entvar(spr, var_model,      pluginResources[balFireSprite]);
            set_entvar(spr, var_spawnflags, SF_SPRITE_STARTON);
            set_entvar(spr, var_rendermode, kRenderTransAdd);
            set_entvar(spr, var_renderamt,  200.0);
            set_entvar(spr, var_framerate,  25.0);
            set_entvar(spr, var_movetype,   MOVETYPE_NONE);
            set_entvar(spr, var_solid,      SOLID_NOT);
            set_entvar(spr, var_owner,      id);
            set_entvar(spr, var_origin,     p);

            /*
             *  scale задаём до Spawn, но учти: Spawn env_sprite
             *  пересчитывает хитбокс от scale и может сбросить
             *  var_scale -- поэтому ниже каждый кадр масштаб всё
             *  равно выставляется заново (мерцание).
             */
            set_entvar(spr, var_scale, cvarData[fireScale] * (0.5 + 0.5 * float(i) / float(layers)));

            dllfunc(DLLFunc_Spawn, spr);

            burner[id][i] = spr;

            //TODO: сделать квар отвечающий за отключение музыкального сопровождения.
            if(firstLayer)
            {
                rh_emit_sound2(spr, 0, CHAN_STATIC, pluginResources[balFireSound], VOL_NORM, ATTN_NORM, 0, PITCH_NORM);
                firstLayer = false;
            }
        }
        else
        {
            set_entvar(spr, var_origin, p);
        }

        /* мерцание: небольшой разброс масштаба и яркости каждый кадр */
        new Float:layerScale = cvarData[fireScale] * (0.5 + 0.5 * float(i) / float(layers));

        set_entvar(spr, var_scale,     layerScale + random_float(-cvarData[fireFlicker], cvarData[fireFlicker]) * layerScale);
        set_entvar(spr, var_renderamt, 150.0 + random_float(0.0, 105.0));
    }

    playerDataBool[fireActive][id]=true;
}

kill_burner(id)
{
    new bool:hadSound = false;

    for (new i = 0; i < balFireLayers; i++)
    {
        new spr = burner[id][i];

        burner[id][i] = 0;

        if(!spr)
            continue;

        if(is_entity(spr))
        {
            if(!hadSound)
            {
                rh_emit_sound2(spr, 0, CHAN_STATIC, pluginResources[balFireSound], VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM);
                hadSound = true;
            }

            rg_remove_entity(spr);
        }
    }

    playerDataBool[fireActive][id]=false;
}

/* ========================= ГРАНИЦЫ КАРТЫ (АВТО) ======================== */
/*
 *  Формула (для каждой оси i = x, y, z):
 *
 *      low[i]  = worldMin[i] + EDGE_MARGIN - balSizeMin[i]
 *      high[i] = worldMax[i] - EDGE_MARGIN - balSizeMax[i]
 *
 *  где worldMin / worldMax -- bbox энтити 0 (worldspawn). Движок
 *  заполняет его из геометрии карты (*0 model), поэтому формула
 *  работает на ЛЮБОЙ карте без хардкода конкретных координат.
 *
 *  Логика: bbox шара занимает [origin + balSizeMin, origin + balSizeMax].
 *  Чтобы он целиком лежал внутри карты с отступом EDGE_MARGIN, origin
 *  обязан попадать в [low, high].
 *
 *  Для низа дополнительно учитывается кабинка: игрок висит на
 *  cvarData[seatOffset] ниже центра шара, поэтому low[z] поднимается на эту
 *  величину -- иначе при полёте у пола игрок оказался бы под геометрией.
 */

stock compute_map_bounds()
{
    new Float:wMin[3], Float:wMax[3];

    get_entvar(0, var_mins, wMin);
    get_entvar(0, var_maxs, wMax);

    /* страховка: worldspawn не отдал валидный bbox -- берём дефолт */
    if(wMax[0] <= wMin[0] || wMax[1] <= wMin[1] || wMax[2] <= wMin[2])
    {
        wMin[0] = -cvarData[mapFallBack]; wMin[1] = -cvarData[mapFallBack]; wMin[2] = -cvarData[mapFallBack];
        wMax[0] =  cvarData[mapFallBack]; wMax[1] =  cvarData[mapFallBack]; wMax[2] =  cvarData[mapFallBack];
    }

    for (new i = 0; i < 3; i++)
    {
        mapBounds[boundMin][i] = wMin[i] + cvarData[mapMargin] - balSizeMin[i];
        mapBounds[boundMax][i] = wMax[i] - cvarData[mapMargin] - balSizeMax[i];
    }

    /* кабинка: поднимаем нижнюю границу, чтобы игрок не ушёл под пол */
    new Float:seatMin = wMin[2] + cvarData[mapMargin] + cvarData[seatOffset];

    if(mapBounds[boundMin][2] < seatMin)
        mapBounds[boundMin][2] = seatMin;

    /* вырожденный bbox (бывает на кривых картах) -- раздвигаем */
    for (new i = 0; i < 3; i++)
    {
        if(mapBounds[boundMin][i] > mapBounds[boundMax][i])
        {
            new Float:mid = (mapBounds[boundMin][i] + mapBounds[boundMax][i]) * 0.5;
            mapBounds[boundMin][i] = mid - 64.0;
            mapBounds[boundMax][i] = mid + 64.0;
        }
    }

    mapReady = true;
}

/*
 *  Коэффициент торможения у стен карты (только X/Y, чтобы не мешать
 *  вертикали). Возвращает 1.0 в центре карты и стремится к 0.0 у края:
 *
 *      d = min(origin - low, high - origin)
 *      factor = clamp(d / cvarData[mapSoftZone], 0.0, 1.0)
 */
stock Float:map_edge_factor(Float:origin[3])
{
    if(!mapReady)
        return 1.0;

    new Float:factor = 1.0;

    for (new i = 0; i < 2; i++)
    {
        new Float:dMin = origin[i] - mapBounds[boundMin][i];
        new Float:dMax = mapBounds[boundMax][i] - origin[i];
        new Float:d    = (dMin < dMax) ? dMin : dMax;

        if(d < cvarData[mapSoftZone])
        {
            new Float:f = d / cvarData[mapSoftZone];

            if(f < 0.0) f = 0.0;
            if(f < factor) factor = f;
        }
    }

    return factor;
}

/*
 *  Мягко зажимает точку в вычисленных границах (без отскока).
 *  Используется при спавне шара и при его подъёме на высоту парения.
 */
stock clamp_point(Float:origin[3])
{
    if(!mapReady)
        return;

    for (new i = 0; i < 3; i++)
    {
        if(origin[i] < mapBounds[boundMin][i])
            origin[i] = mapBounds[boundMin][i];
        else if(origin[i] > mapBounds[boundMax][i])
            origin[i] = mapBounds[boundMax][i];
    }
}

/*
 *  Ограничитель полёта: возвращает битовую маску осей, по которым
 *  сработало ограничение (бит 0 = X, бит 1 = Y, бит 2 = Z).
 *  Вызывающий код гасит скорость по этим осям -- получается
 *  мягкий "упор в стену" вместо вылета за карту.
 */
stock apply_map_bounds(id, Float:origin[3])
{
    if(!mapReady)
        return 0;

    new mask = 0;

    for (new i = 0; i < 3; i++)
    {
        if(origin[i] < mapBounds[boundMin][i])
        {
            origin[i] = mapBounds[boundMin][i];
            mask |= (1 << i);
        }
        else if(origin[i] > mapBounds[boundMax][i])
        {
            origin[i] = mapBounds[boundMax][i];
            mask |= (1 << i);
        }
    }

    if(mask)
        notify_map_edge(id);

    return mask;
}

stock play_animation(index, sequence, Float:framerate = 1.0, Float:frame_seq = 0.0)
{
    //set_entvar(index, var_animtime, get_gametime());
    set_entvar(index, var_frame, frame_seq);
    set_entvar(index, var_framerate, framerate);
    set_entvar(index, var_sequence, sequence);
}

stock get_eye_origin(id, Float:origin[3])
{
    new Float:viewOfs[3];

    get_entvar(id, var_origin,   origin);
    get_entvar(id, var_view_ofs, viewOfs);

    origin[2] += viewOfs[2];
}

/*
 * Проверка свободна ли точка назначения.
 * Центр + дополнительная точка оболочки: при движении вверх проверяем
 * верх (чтобы оболочка не проходила сквозь потолок), при движении вниз --
 * низ (чтобы луч не задевал игрока, сидящего выше центра шара).
 */
stock bool:is_free_pos(ent, Float:from[3], Float:to[3])
{
    if(engfunc(EngFunc_PointContents, to) != CONTENTS_EMPTY)
        return false;

    new Float:tr[3];

    if(trace_line(ent, from, to, tr))
        return false;

    new Float:extraFrom[3], Float:extraTo[3];

    extraFrom[0] = from[0];
    extraFrom[1] = from[1];
    extraTo[0]   = to[0];
    extraTo[1]   = to[1];

    if(to[2] >= from[2])
    {
        extraFrom[2] = from[2] + balSizeMax[2] * balTopPoint;
        extraTo[2]   = to[2]   + balSizeMax[2] * balTopPoint;
    }
    else
    {
        extraFrom[2] = from[2] + balSizeMin[2];
        extraTo[2]   = to[2]   + balSizeMin[2];
    }

    if(trace_line(ent, extraFrom, extraTo, tr))
        return false;

    return true;
}

/* Z земли под шаром (если земли нет -- держим текущую высоту) */
stock Float:get_ground_z(ent, Float:origin[3])
{
    new Float:start[3], Float:end[3], Float:tr[3];

    start[0] = origin[0];
    start[1] = origin[1];
    start[2] = origin[2];

    end[0] = origin[0];
    end[1] = origin[1];
    end[2] = origin[2] - 1000.0;

    if(trace_line(ent, start, end, tr))
        return tr[2];

    return origin[2] - cvarData[hoverHeight];
}