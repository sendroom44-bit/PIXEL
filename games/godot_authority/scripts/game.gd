extends Node2D

const VIEW := Vector2(960, 540)
const FLOOR_Y := 430.0
const PLAYER_SPEED := 235.0
const SAVE_PATH := "user://authority_godot_save.json"

var part := 1
var chapter := 0
var scene_id := "street"
var player_x := 130.0
var player_y := FLOOR_Y
var velocity_y := 0.0
var on_ground := true
var facing := 1.0
var touch_left := false
var touch_right := false
var touch_jump := false
var camera_x := 0.0
var dialogue_open := false
var completed: Dictionary = {}
var history: Array[String] = ["1996 год. Зареченск."]
var toast_text := ""
var toast_left := 0.0
var ui_layer: CanvasLayer
var hud_label: Label
var objective_label: Label
var details_label: Label
var log_label: RichTextLabel
var dialogue_panel: PanelContainer
var dialogue_title: Label
var dialogue_text: Label
var dialogue_buttons: VBoxContainer
var part_button: Button
var cinematic: CanvasItem
var splash_screen: Control
var ending_after_cutscene := false

const LOCATIONS := {
	"street": {"name":"Улица Горького", "width":3900.0, "kind":"city", "doors":[
		{"x":260.0,"label":"Контора авторитета","to":"office","exit":280.0},
		{"x":2050.0,"label":"Ресторан «Метрополь»","to":"banquet","exit":2050.0},
		{"x":2440.0,"label":"Городская больница","to":"hospital","exit":2440.0},
		{"x":2780.0,"label":"Отдел милиции","to":"police","exit":2780.0},
		{"x":3130.0,"label":"ГрузЛохТранс","to":"company","exit":3130.0},
		{"x":3420.0,"label":"Старый склад","to":"warehouse","exit":3420.0},
		{"x":3700.0,"label":"Особняк","to":"mansion","exit":3700.0}]},
	"avenue": {"name":"Улица Горького", "width":3700.0, "kind":"city", "doors":[
		{"x":260.0,"label":"Контора первого авторитета","to":"office","exit":300.0},
		{"x":850.0,"label":"Ресторан «Метрополь»","to":"restaurant","exit":900.0},
		{"x":1430.0,"label":"Отдел милиции","to":"police","exit":1500.0},
		{"x":1650.0,"label":"Городская больница","to":"hospital","exit":1700.0},
		{"x":1960.0,"label":"Городская площадь","to":"square","exit":100.0},
		{"x":2180.0,"label":"Старый склад","to":"warehouse","exit":100.0},
		{"x":2450.0,"label":"Переговорная","to":"conference","exit":100.0},
		{"x":2700.0,"label":"Юридическая контора","to":"law_office","exit":100.0},
		{"x":2950.0,"label":"Частная клиника","to":"clinic","exit":100.0},
		{"x":3200.0,"label":"Кабинет Виктора Жукова","to":"zhukov_office","exit":100.0},
		{"x":3450.0,"label":"Промышленный ангар","to":"hangar","exit":100.0}]},
	"office":{"name":"Контора авторитета","width":1100.0,"kind":"inside","doors":[{"x":65.0,"label":"На улицу","to":"street","exit":280.0}]},
	"banquet":{"name":"Ресторан «Метрополь»","width":1250.0,"kind":"inside","doors":[{"x":65.0,"label":"На улицу","to":"street","exit":2050.0}]},
	"hospital":{"name":"Городская больница","width":1100.0,"kind":"inside","doors":[{"x":65.0,"label":"На улицу","to":"street","exit":2440.0}]},
	"police":{"name":"Отдел милиции","width":1250.0,"kind":"inside","doors":[{"x":65.0,"label":"На улицу","to":"street","exit":2780.0}]},
	"company":{"name":"ГрузЛохТранс","width":1250.0,"kind":"inside","doors":[{"x":65.0,"label":"На улицу","to":"street","exit":3130.0}]},
	"warehouse":{"name":"Старый склад","width":1500.0,"kind":"inside","doors":[{"x":65.0,"label":"На улицу","to":"street","exit":3420.0}]},
	"mansion":{"name":"Особняк","width":1300.0,"kind":"inside","doors":[{"x":65.0,"label":"На улицу","to":"street","exit":3700.0}]},
	"restaurant":{"name":"Ресторан «Метрополь»","width":1300.0,"kind":"inside","doors":[{"x":80.0,"label":"На улицу","to":"avenue","exit":900.0}]},
	"square":{"name":"Городская площадь","width":2100.0,"kind":"city","doors":[
		{"x":100.0,"label":"На улицу Горького","to":"avenue","exit":1900.0},
		{"x":900.0,"label":"Архив администрации","to":"archive","exit":90.0},
		{"x":1550.0,"label":"Старый вокзал","to":"station","exit":90.0}]},
	"archive":{"name":"Архив администрации","width":1100.0,"kind":"inside","doors":[{"x":80.0,"label":"На площадь","to":"square","exit":1000.0}]},
	"station":{"name":"Старый вокзал","width":1400.0,"kind":"inside","doors":[{"x":80.0,"label":"На площадь","to":"square","exit":1600.0}]},
	"conference":{"name":"Переговорная","width":1200.0,"kind":"inside","doors":[{"x":65.0,"label":"На улицу","to":"avenue","exit":300.0}]},
	"law_office":{"name":"Юридическая контора","width":1200.0,"kind":"inside","doors":[{"x":65.0,"label":"На улицу","to":"avenue","exit":700.0}]},
	"clinic":{"name":"Частная клиника","width":1200.0,"kind":"inside","doors":[{"x":65.0,"label":"На улицу","to":"avenue","exit":1700.0}]},
	"zhukov_office":{"name":"Кабинет Виктора Жукова","width":1200.0,"kind":"inside","doors":[{"x":65.0,"label":"На улицу","to":"avenue","exit":1500.0}]},
	"hangar":{"name":"Промышленный ангар","width":1500.0,"kind":"inside","doors":[{"x":65.0,"label":"На улицу","to":"avenue","exit":2180.0}]}
}

const PEOPLE := {
	"street":[
		{"id":"watchman","x":1120.0,"name":"Дворник","role":"Работает у арки","text":"В ту ночь я видел человека в маске. Он выскочил из арки и бросил что-то у мусорных баков."},
		{"id":"vendor","x":1570.0,"name":"Продавщица","role":"Киоск у остановки","text":"Незнакомец несколько дней спрашивал, когда хозяин конторы бывает один. Я запомнила его пальто."}],
	"office":[
		{"id":"boss","x":740.0,"name":"Первый авторитет","role":"Хозяин конторы","text":"Мне нужен человек, который умеет задавать вопросы. После покушения я никому не доверяю."},
		{"id":"accountant","x":430.0,"name":"Бухгалтер","role":"Правая рука","text":"В документах появились странные переводы через фирмы-прокладки."},
		{"id":"oldboss","x":760.0,"name":"Первый авторитет","role":"Старый хозяин города","text":"Город снова неспокоен. Мне нужны сведения о том, кто поддерживает вторую сторону."}],
	"banquet":[
		{"id":"boss_banquet","x":350.0,"name":"Первый авторитет","role":"Твой наниматель","text":"Сегодня здесь люди, с которыми мне приходится договариваться. Будь рядом."},
		{"id":"second_boss","x":830.0,"name":"Второй авторитет","role":"Гость банкета","text":"Зареченск тесный город. Все рано или поздно встречаются."}],
	"hospital":[{"id":"doctor","x":760.0,"name":"Дежурный врач","role":"Лечащий врач","text":"Вы пришли в себя. После банкета вы неделю были без сознания. Анализы показали признаки отравления."}],
	"police":[
		{"id":"zhukov","x":840.0,"name":"Виктор Жуков","role":"Майор милиции","text":"Маратин? Впервые слышу. Я занимаюсь совсем другими делами."},
		{"id":"investigator","x":790.0,"name":"Следователь","role":"Ведёт дело о беспорядках","text":"Нам нужны документы, а не слухи. Если найдёшь подтверждения, передай их официально."}],
	"company":[{"id":"maratin","x":850.0,"name":"Сергей Георгиевич Маратин","role":"Владелец «ГрузЛохТранс»","text":"У меня транспортная фирма, а не криминальная контора."}],
	"warehouse":[
		{"id":"maratin_final","x":830.0,"name":"Маратин","role":"На заброшенном складе","text":"Вы слишком далеко зашли. Думаете, одна старая запись объясняет всё, что происходило в городе?"},
		{"id":"secondboss","x":950.0,"name":"Второй авторитет","role":"Соперник первого","text":"Ты не знаешь всей истории. За происходящим стоят люди, которых ты пока не видел."}],
	"mansion":[{"id":"final_boss","x":900.0,"name":"Второй авторитет","role":"Хозяин особняка","text":"Тебя наняли искать исполнителя, а ты раскопал куда больше. Теперь решай, на чьей ты стороне."}],
	"restaurant":[
		{"id":"waiter","x":470.0,"name":"Официант","role":"Работает здесь","text":"Сегодня в ресторане необычно много важных гостей."},
		{"id":"contact","x":900.0,"name":"Посредник","role":"Знакомый второго авторитета","text":"Второй авторитет уверен, что за ним есть серьёзная защита."}],
	"square":[{"id":"journalist","x":650.0,"name":"Журналист","role":"Городская газета","text":"Я готовлю материал о закрытом заседании. Имя Жукова там звучало не один раз."}],
	"archive":[{"id":"clerk","x":720.0,"name":"Архивариус","role":"Служащий","text":"Старые договоры лежат в папке у окна. Часть бумаг недавно перекладывали."}],
	"station":[{"id":"informant","x":850.0,"name":"Знакомый","role":"Человек с новостями","text":"Второй авторитет давно не действует самостоятельно. Кто-то прикрывает его от неприятностей."}],
	"conference":[
		{"id":"boss_meeting","x":330.0,"name":"Первый авторитет","role":"Закрытые переговоры","text":"Люди Жукова начали отправлять моих людей за решётку. Теперь он пытается выбить меня через суд. Разберись с ним, но сначала подготовь юридический ответ."},
		{"id":"zhukov_meeting","x":790.0,"name":"Андрей Жуков","role":"Сторона переговоров","text":"Ваши люди больше не смогут прикрываться старыми договорённостями. В этот раз всё решат документы."}
	],
	"law_office":[
		{"id":"lawyer_team","x":390.0,"name":"Старший юрист","role":"Твоя юридическая команда","text":"Мы собрали сильную команду адвокатов. Теперь можно переходить к сбору доказательств."},
		{"id":"lawyer","x":790.0,"name":"Адвокат Жукова","role":"Ключевой свидетель","text":"В компании Жукова прошёл перевод одного миллиона долларов без согласования с акционерами. Есть и другие нарушения, но этот документ пока не удалось убрать."}
	],
	"clinic":[{"id":"third_authority","x":720.0,"name":"Третий авторитет","role":"Неожиданный союзник","text":"Жуков предал и меня. Я помогу тебе: врачи, деньги, юристы и люди будут в твоём распоряжении."}],
	"zhukov_office":[{"id":"viktor","x":760.0,"name":"Виктор Жуков","role":"Кабинет руководителя","text":"Вы пришли не по адресу. Я не собираюсь обсуждать с вами дела компании."}],
	"hangar":[
		{"id":"second_authority","x":470.0,"name":"Второй авторитет","role":"Нежданный гость","text":"Ты ожидал Андрея? За Виктором приехал я. Жуков снова использовал всех вокруг."},
		{"id":"andrey_zhukov","x":890.0,"name":"Андрей Жуков","role":"Главный противник","text":"Ты хотел увидеть меня. Тогда выслушай правду: я твой биологический отец."}
	]
}

const PART1 := [
	{"title":"1. Заказ","objective":"Найди кабинет авторитета","desc":"Войди в контору на улице Горького и поговори с человеком, который тебя нанимает.","notes":"После покушения на его жизнь авторитет ищет частного сыщика.","tasks":[{"id":"boss","scene":"office","x":740.0,"type":"person"}]},
	{"title":"2. Следы","objective":"Опросить свидетелей и найти улику","desc":"Поговори с дворником и продавщицей, затем осмотри арку возле мусорных баков.","notes":"Свидетели видели человека в маске. Собери сведения и улику.","tasks":[{"id":"watchman","scene":"street","x":1120.0,"type":"person"},{"id":"vendor","scene":"street","x":1570.0,"type":"person"},{"id":"mask_clue","scene":"street","x":930.0,"type":"item","name":"Обрывок ткани","text":"У мусорных баков лежит кусок тёмной ткани. Возможно, он зацепился за ограду во время бегства."}]},
	{"title":"3. Банкет","objective":"Войди в ресторан и поговори с обоими авторитетами","desc":"На банкете присутствует второй авторитет. Сначала поговори с нанимателем, затем подойди к его сопернику.","notes":"Встреча обрывается внезапным происшествием. Ты заслоняешь нанимателя и оказываешься в больнице.","tasks":[{"id":"boss_banquet","scene":"banquet","x":350.0,"type":"person"},{"id":"second_boss","scene":"banquet","x":830.0,"type":"person"}]},
	{"title":"4. Больница","objective":"Поговори с дежурным врачом","desc":"Ты очнулся спустя неделю. Врач хочет сообщить тебе кое-что без свидетелей.","notes":"Врач сообщает о признаках отравления. Теперь расследование касается не только покушения.","tasks":[{"id":"doctor","scene":"hospital","x":760.0,"type":"person"}]},
	{"title":"5. Запись","objective":"Найди запись в кабинете майора Жукова","desc":"В отделе милиции поговори с Жуковым и осмотри цветочный горшок.","notes":"Запись из кабинета указывает на Сергея Георгиевича Маратина.","tasks":[{"id":"zhukov","scene":"police","x":840.0,"type":"person"},{"id":"flowerpot","scene":"police","x":510.0,"type":"item","name":"Диктофон","text":"В цветочном горшке спрятан диктофон. На записи упоминается Маратин."}]},
	{"title":"6. ГрузЛохТранс","objective":"Найди документы и поговори с Маратиным","desc":"В офисе транспортной фирмы осмотри бухгалтерскую книгу, затем поговори с владельцем.","notes":"Документы связывают Маратина со вторым авторитетом.","tasks":[{"id":"ledger","scene":"company","x":470.0,"type":"item","name":"Бухгалтерская книга","text":"В документах повторяются платежи, связанные с людьми второго авторитета."},{"id":"maratin","scene":"company","x":850.0,"type":"person"}]},
	{"title":"7. Последний разговор","objective":"Встреться с Маратиным и забери папку","desc":"Маратин ждёт тебя на старом складе. После разговора осмотри оставленные документы.","notes":"На складе происходит трагическая схватка. Маратин погибает, а папка раскрывает имя заказчика. Сцена без графических подробностей.","tasks":[{"id":"maratin_final","scene":"warehouse","x":830.0,"type":"person"},{"id":"papers","scene":"warehouse","x":500.0,"type":"item","name":"Папка Маратина","text":"В папке лежит подтверждение связи Маратина со вторым авторитетом."}]},
	{"title":"8. Выбор стороны","objective":"Войди в особняк и поговори со вторым авторитетом","desc":"Второй авторитет предлагает выбрать сторону. Ты пока не готов дать ответ.","notes":"«Подумаю», — отвечаешь ты и уходишь, не принимая решения.","tasks":[{"id":"final_boss","scene":"mansion","x":900.0,"type":"person"}]}
]

const PART2 := [
	{"title":"Пролог · Вчера","objective":"Начни новую историю","desc":"Зареченск, 1997 год. Старые решения привели город к новой войне.","notes":"Вторая часть продолжает историю после событий 1996 года.","tasks":[{"id":"start_part2","scene":"avenue","x":100.0,"type":"start"}]},
	{"title":"1 · Сторона","objective":"Встреться со старым авторитетом","desc":"Доберись до конторы и поговори с первым авторитетом.","notes":"Ты решаешь остаться со старым первым авторитетом. Это решение меняет весь город.","tasks":[{"id":"oldboss","scene":"office","x":760.0,"type":"person"}]},
	{"title":"2 · Последствия","objective":"Поговори с бухгалтером и курьером","desc":"Собери первые сведения о расколе и возвращайся к нанимателю.","notes":"Деньги, документы и старые связи становятся не менее важными, чем события на улицах.","tasks":[{"id":"accountant","scene":"office","x":430.0,"type":"person"},{"id":"courier","scene":"avenue","x":590.0,"type":"person","name":"Курьер","text":"Говорят, второй авторитет собирает вокруг себя половину города."}]},
	{"title":"3 · Город делится","objective":"Проверь ресторан и поговори с посредником","desc":"В ресторане назначена встреча. Узнай, кто поддерживает второго авторитета.","notes":"Заведения и знакомые начинают выбирать стороны.","tasks":[{"id":"contact","scene":"restaurant","x":900.0,"type":"person"}]},
	{"title":"4 · Дело милиции","objective":"Посети отдел милиции","desc":"Следователь хочет задать вопросы о последних событиях.","notes":"Милиция начинает официальное расследование.","tasks":[{"id":"investigator","scene":"police","x":790.0,"type":"person"}]},
	{"title":"5 · Бумажный след","objective":"Найди запись в городском архиве","desc":"На площади найди архивариуса и осмотри папку с договором.","notes":"Следы ведут к решениям администрации и фирмам, связанным с конфликтом.","tasks":[{"id":"clerk","scene":"archive","x":720.0,"type":"person"},{"id":"archive_doc","scene":"archive","x":450.0,"type":"item","name":"Папка с договором","text":"В старом договоре обнаруживается подпись Андрея Жукова."}]},
	{"title":"6 · Старые связи","objective":"Поговори с журналистом и знакомым на вокзале","desc":"Собери две части одной истории.","notes":"Два независимых источника подтверждают существование покровителя второй стороны.","tasks":[{"id":"journalist","scene":"square","x":650.0,"type":"person"},{"id":"informant","scene":"station","x":850.0,"type":"person"}]},
	{"title":"7 · Давление","objective":"Вернись к первому авторитету","desc":"Обсуди документы и новые проблемы города.","notes":"На фоне конфликта усиливается давление на обе стороны.","tasks":[{"id":"oldboss_return","scene":"office","x":760.0,"type":"person"}]},
	{"title":"8 · Последняя цель","objective":"Найди второго авторитета на старом складе","desc":"Финальная встреча с соперником первого авторитета.","notes":"Кажется, что война подходит к концу. Но у второго авторитета есть покровитель.","tasks":[{"id":"secondboss","scene":"warehouse","x":950.0,"type":"person"}]},
	{"title":"Финал · Жуков","objective":"Выслушай Андрея Жукова","desc":"Начальник милиции сам выходит на разговор.","notes":"Андрей Жуков раскрывает, что стоял за поддержкой второго авторитета и является отцом Виктора Жукова.","tasks":[{"id":"andrey_zhukov","scene":"police","x":1000.0,"type":"final"}]}
]

const PART3 := [
	{"title":"Пролог · Переговоры","objective":"Выслушай Первого авторитета","desc":"После неудачных переговоров с Андреем Жуковым конфликт выходит на новый уровень.","notes":"Видеокат-сцена воссоздаёт события прошлой части: переговоры, нападение и разговор в кабинете Первого авторитета.","tasks":[{"id":"boss_meeting","scene":"conference","x":330.0,"type":"person"}]},
	{"title":"1 · Юридическая защита","objective":"Собери команду адвокатов","desc":"Первый авторитет хочет ответить Жукову через документы и суды. Найди старшего юриста.","notes":"Ты нанимаешь дорогих адвокатов и юристов. Это начало юридического противостояния.","tasks":[{"id":"lawyer_team","scene":"law_office","x":390.0,"type":"person"}]},
	{"title":"2 · Чужой адвокат","objective":"Получи сведения о компании Жукова","desc":"Ключевой адвокат Жукова становится источником компромата. Найди его и изучи переданные документы.","notes":"В материалах обнаруживается перевод одного миллиона долларов без согласования с акционерами. Мелкие нарушения начинают устранять, но этот эпизод остаётся в деле.","tasks":[{"id":"lawyer","scene":"law_office","x":790.0,"type":"person"},{"id":"million_file","scene":"law_office","x":500.0,"type":"item","name":"Документы на миллион","text":"Документы подтверждают перевод одного миллиона долларов без согласования с акционерами. Это главный оставшийся компромат."}]},
	{"title":"3 · Покушение","objective":"Встреться с Третьим авторитетом","desc":"После покушения ты приходишь в себя в частной клинике. Неожиданный союзник предлагает помощь.","notes":"Тебя спасает Третий авторитет, которого Жуков тоже предал. Он предоставляет врачей, деньги, юристов и поддержку.","tasks":[{"id":"third_authority","scene":"clinic","x":720.0,"type":"person"}]},
	{"title":"4 · Виктор Жуков","objective":"Найди Виктора","desc":"Третий авторитет помогает добраться до кабинета Виктора Жукова. Теперь у тебя есть возможность потребовать встречу с Андреем.","notes":"Виктор оказывается в центре конфликта. Его доставляют в ангар; сцена показана постановочно, без подробностей насилия.","tasks":[{"id":"viktor","scene":"zhukov_office","x":760.0,"type":"person"}]},
	{"title":"5 · Ангар","objective":"Встреться с Андреем Жуковым","desc":"За Виктором приезжает Второй авторитет, а затем появляется Андрей. Встреча заканчивается раскрытием семейной тайны.","notes":"Андрей Жуков оказывается твоим биологическим отцом. Виктор узнаёт правду слишком поздно.","tasks":[{"id":"second_authority","scene":"hangar","x":470.0,"type":"person"},{"id":"andrey_zhukov","scene":"hangar","x":890.0,"type":"person"}]},
	{"title":"Финал · Предательство","objective":"Вернись к Первому авторитету","desc":"Компромат исчезает. Теперь Первый авторитет пытается избавиться и от тебя.","notes":"Первый авторитет уничтожает компромат и раскрывает своё истинное отношение к тебе. Финал оставляет вопрос о продолжении.","tasks":[{"id":"first_authority_final","scene":"office","x":940.0,"type":"person"}]}
]

var redraw_accumulator := 0.0
var redraw_pending := false

var active_tasks: Array = []

func _ready() -> void:
	_build_ui()
	var has_save := FileAccess.file_exists(SAVE_PATH)
	_load_game()
	if not has_save:
		part = 3
		chapter = 0
		scene_id = "conference"
		player_x = 130.0
		player_y = FLOOR_Y
		completed = {}
		history = ["1998 год. Зареченск. Начало новой истории."]
	_refresh_hud()
	queue_redraw()
	_show_splash()

func _process(delta: float) -> void:
	var needs_redraw := false
	if toast_left > 0.0:
		toast_left = maxf(0.0, toast_left - delta)
		needs_redraw = true
	if splash_screen != null and splash_screen.visible:
		return
	if dialogue_open or (cinematic != null and cinematic.visible):
		return
	var direction := Input.get_axis("ui_left", "ui_right")
	if Input.is_key_pressed(KEY_A) or touch_left:
		direction -= 1.0
	if Input.is_key_pressed(KEY_D) or touch_right:
		direction += 1.0
	if touch_jump and on_ground:
		velocity_y = -440.0
		on_ground = false
		touch_jump = false
	direction = clampf(direction, -1.0, 1.0)
	if direction != 0.0:
		facing = signf(direction)
		player_x += direction * PLAYER_SPEED * delta
		needs_redraw = true
	player_x = clampf(player_x, 20.0, float(LOCATIONS[scene_id]["width"]) - 20.0)
	if not on_ground:
		velocity_y += 1100.0 * delta
		player_y += velocity_y * delta
		needs_redraw = true
		if player_y >= FLOOR_Y:
			player_y = FLOOR_Y
			velocity_y = 0.0
			on_ground = true
	camera_x = clampf(player_x - VIEW.x * 0.5, 0.0, float(LOCATIONS[scene_id]["width"]) - VIEW.x)
	if needs_redraw:
		redraw_pending = true
	redraw_accumulator += delta
	if redraw_pending and redraw_accumulator >= 1.0 / 30.0:
		queue_redraw()
		redraw_pending = false
		redraw_accumulator = 0.0

func _unhandled_input(event: InputEvent) -> void:
	if (splash_screen != null and splash_screen.visible) or dialogue_open or (cinematic != null and cinematic.visible):
		return
	if event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and event.keycode == KEY_E):
		_interact()
	if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE and on_ground:
		velocity_y = -440.0
		on_ground = false
	if event is InputEventKey and event.pressed and event.keycode == KEY_F5:
		_save_game()
		_toast("Сохранение записано.")

func _draw() -> void:
	_draw_background()
	_draw_world_objects()
	_draw_people()
	_draw_player()
	_draw_world_hint()
	if toast_left > 0.0:
		draw_rect(Rect2(270, 485, 420, 38), Color(0.08,0.07,0.09,0.94), true)
		draw_string(ThemeDB.fallback_font, Vector2(290, 510), toast_text, HORIZONTAL_ALIGNMENT_CENTER, 380, 16, Color(0.96,0.85,0.65))

func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(root)
	var top := PanelContainer.new()
	top.position = Vector2(12, 10)
	top.size = Vector2(936, 80)
	root.add_child(top)
	var top_box := VBoxContainer.new()
	top.add_child(top_box)
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 18)
	top_box.add_child(hud_label)
	objective_label = Label.new()
	objective_label.add_theme_color_override("font_color", Color(0.95,0.83,0.62))
	objective_label.add_theme_font_size_override("font_size", 15)
	top_box.add_child(objective_label)
	details_label = Label.new()
	details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top_box.add_child(details_label)
	var controls := HBoxContainer.new()
	controls.position = Vector2(12, 98)
	root.add_child(controls)
	var interact_button := Button.new()
	interact_button.text = "E · Действие"
	interact_button.custom_minimum_size = Vector2(145, 42)
	interact_button.pressed.connect(_interact)
	controls.add_child(interact_button)
	var journal_button := Button.new()
	journal_button.text = "Дневник"
	journal_button.custom_minimum_size = Vector2(110, 42)
	journal_button.pressed.connect(_show_journal)
	controls.add_child(journal_button)
	var save_button := Button.new()
	save_button.text = "Сохранить"
	save_button.custom_minimum_size = Vector2(110, 42)
	save_button.pressed.connect(func(): _save_game(); _toast("Сохранение записано."))
	controls.add_child(save_button)
	part_button = Button.new()
	part_button.text = "Часть 2 →"
	part_button.custom_minimum_size = Vector2(120, 42)
	part_button.pressed.connect(_switch_part)
	controls.add_child(part_button)
	var help := Label.new()
	help.text = "A/D или ← → — идти   ПРОБЕЛ — прыгать   E — говорить/осмотреть   F5 — сохранить"
	help.position = Vector2(14, 150)
	help.add_theme_color_override("font_color", Color(0.88,0.84,0.78))
	root.add_child(help)
	var touch_row := HBoxContainer.new()
	touch_row.position = Vector2(610, 390)
	touch_row.add_theme_constant_override("separation", 6)
	root.add_child(touch_row)
	var left_button := Button.new()
	left_button.text = "←"
	left_button.custom_minimum_size = Vector2(58, 48)
	left_button.button_down.connect(func(): touch_left = true)
	left_button.button_up.connect(func(): touch_left = false)
	touch_row.add_child(left_button)
	var right_button := Button.new()
	right_button.text = "→"
	right_button.custom_minimum_size = Vector2(58, 48)
	right_button.button_down.connect(func(): touch_right = true)
	right_button.button_up.connect(func(): touch_right = false)
	touch_row.add_child(right_button)
	var jump_button := Button.new()
	jump_button.text = "↑"
	jump_button.custom_minimum_size = Vector2(58, 48)
	jump_button.button_down.connect(func(): touch_jump = true)
	touch_row.add_child(jump_button)
	var action_touch := Button.new()
	action_touch.text = "E"
	action_touch.custom_minimum_size = Vector2(58, 48)
	action_touch.pressed.connect(_interact)
	touch_row.add_child(action_touch)
	var log_panel := PanelContainer.new()
	log_panel.position = Vector2(12, 455)
	log_panel.size = Vector2(936, 72)
	root.add_child(log_panel)
	log_label = RichTextLabel.new()
	log_label.bbcode_enabled = true
	log_label.fit_content = false
	log_label.scroll_active = true
	log_panel.add_child(log_label)
	dialogue_panel = PanelContainer.new()
	dialogue_panel.position = Vector2(170, 160)
	dialogue_panel.size = Vector2(620, 300)
	dialogue_panel.visible = false
	root.add_child(dialogue_panel)
	var dialog_box := VBoxContainer.new()
	dialog_box.add_theme_constant_override("separation", 10)
	dialogue_panel.add_child(dialog_box)
	dialogue_title = Label.new()
	dialogue_title.add_theme_font_size_override("font_size", 23)
	dialog_box.add_child(dialogue_title)
	dialogue_text = Label.new()
	dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_text.custom_minimum_size = Vector2(0, 120)
	dialog_box.add_child(dialogue_text)
	dialogue_buttons = VBoxContainer.new()
	dialog_box.add_child(dialogue_buttons)
	var close_button := Button.new()
	close_button.text = "Закрыть"
	close_button.pressed.connect(_close_dialogue)
	dialog_box.add_child(close_button)
	cinematic = preload("res://scripts/cinematic.gd").new()
	root.add_child(cinematic)
	cinematic.connect("finished", Callable(self, "_on_cinematic_finished"))
	_build_splash(root)


func _build_splash(root: Control) -> void:
	splash_screen = Control.new()
	splash_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	splash_screen.z_index = 100
	root.add_child(splash_screen)

	var title_atlas := AtlasTexture.new()
	title_atlas.atlas = preload("res://art/cinematic_backdrops.svg")
	title_atlas.region = Rect2(0, 0, 960, 540)
	var backdrop_image := TextureRect.new()
	backdrop_image.texture = title_atlas
	backdrop_image.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	splash_screen.add_child(backdrop_image)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.015, 0.02, 0.035, 0.76)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	splash_screen.add_child(backdrop)

	var top_line := ColorRect.new()
	top_line.color = Color("#9b7548")
	top_line.position = Vector2(0, 7)
	top_line.size = Vector2(960, 2)
	splash_screen.add_child(top_line)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	splash_screen.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(600, 390)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#15151b")
	panel_style.border_color = Color("#59452f")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 38)
	margin.add_theme_constant_override("margin_right", 38)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	panel.add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 13)
	margin.add_child(column)

	var eyebrow := Label.new()
	eyebrow.text = "PIXEL представляет"
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_font_size_override("font_size", 14)
	eyebrow.add_theme_color_override("font_color", Color("#c5a779"))
	column.add_child(eyebrow)

	var title := Label.new()
	title.text = "КРИМИНАЛЬНЫЙ\nАВТОРИТЕТ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", Color("#f0e5d2"))
	column.add_child(title)

	var part_title := Label.new()
	part_title.text = "ЧАСТЬ III  ·  ЗАРЕЧЕНСК, 1998"
	part_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	part_title.add_theme_font_size_override("font_size", 16)
	part_title.add_theme_color_override("font_color", Color("#c79b61"))
	column.add_child(part_title)

	var separator := ColorRect.new()
	separator.color = Color("#51402e")
	separator.custom_minimum_size = Vector2(0, 1)
	column.add_child(separator)

	var description := Label.new()
	description.text = "Предательство. Семейная тайна. Последняя война за город."
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 15)
	description.add_theme_color_override("font_color", Color("#c8c0b4"))
	column.add_child(description)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	column.add_child(spacer)

	var start_button := Button.new()
	start_button.text = "НОВАЯ ИСТОРИЯ · ЧАСТЬ III"
	start_button.custom_minimum_size = Vector2(0, 48)
	start_button.pressed.connect(_start_part_three)
	column.add_child(start_button)

	var continue_button := Button.new()
	continue_button.text = "Продолжить сохранение"
	continue_button.custom_minimum_size = Vector2(0, 42)
	continue_button.pressed.connect(_continue_from_splash)
	column.add_child(continue_button)

	var hint := Label.new()
	hint.text = "A / D — движение     E — действие     ПРОБЕЛ — прыжок"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color("#82796d"))
	column.add_child(hint)


func _show_splash() -> void:
	if splash_screen != null:
		splash_screen.visible = true


func _continue_from_splash() -> void:
	splash_screen.visible = false
	if part == 3 and chapter == 0 and not _is_task_done("boss_meeting"):
		_play_cutscene("intro")


func _start_part_three() -> void:
	part = 3
	chapter = 0
	scene_id = "conference"
	player_x = 130.0
	player_y = FLOOR_Y
	velocity_y = 0.0
	on_ground = true
	completed = {}
	history = ["1998 год. Зареченск.", "Начата третья часть истории."]
	_refresh_hud()
	_save_game()
	queue_redraw()
	splash_screen.visible = false
	_play_cutscene("intro")

func _draw_background() -> void:
	var loc: Dictionary = LOCATIONS[scene_id]
	if loc["kind"] == "city":
		draw_rect(Rect2(0,0,960,430), Color("#a5a0a0"))
		draw_rect(Rect2(0,100,960,285), Color("#77747a"))
		for x in range(-1, 8):
			var bx := float(x) * 330.0 - fmod(camera_x * 0.65, 330.0)
			draw_rect(Rect2(bx+12,125,285,260), Color("#625d64"))
			draw_rect(Rect2(bx+4,118,300,17), Color("#48434b"))
			for wx in range(4):
				for wy in range(3):
					var p := Vector2(bx+34+wx*63, 150+wy*67)
					draw_rect(Rect2(p,Vector2(34,40)), Color("#b9c2bd"))
					draw_line(p+Vector2(17,0),p+Vector2(17,40),Color("#59555a"),2)
					draw_line(p+Vector2(0,20),p+Vector2(34,20),Color("#59555a"),2)
		draw_rect(Rect2(0,385,960,45), Color("#b5aaa0"))
		draw_rect(Rect2(0,430,960,110), Color("#3d3d43"))
		for x in range(0, 1100, 150):
			draw_rect(Rect2(float(x)-fmod(camera_x,150.0),481,65,5), Color("#c8bca7"))
		draw_string(ThemeDB.fallback_font, Vector2(22,35), "ЗАРЕЧЕНСК", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#eee0c9"))
	else:
		draw_rect(Rect2(0,0,960,390), Color("#aaa19b"))
		draw_rect(Rect2(0,390,960,150), Color("#514941"))
		for x in range(50, 1000, 210):
			draw_rect(Rect2(x,70,130,4), Color("#81766e"))
			draw_rect(Rect2(x,70,4,170), Color("#81766e"))
			draw_rect(Rect2(x+126,70,4,170), Color("#81766e"))
			draw_rect(Rect2(x+14,86,102,80), Color("#d0c9be"))
		if scene_id == "office":
			draw_rect(Rect2(100,290,270,100),Color("#60483a"))
			draw_rect(Rect2(100,285,270,12),Color("#b08b5d"))
		elif scene_id in ["banquet","restaurant"]:
			draw_rect(Rect2(170,310,630,26),Color("#8d704e"))
			draw_rect(Rect2(210,336,18,65),Color("#8d704e"))
			draw_rect(Rect2(740,336,18,65),Color("#8d704e"))
		elif scene_id == "hospital":
			draw_rect(Rect2(150,280,340,95),Color("#e0dfd7"))
			draw_rect(Rect2(170,265,300,20),Color("#8da3a2"))
		elif scene_id == "warehouse":
			for x in range(100, 920, 180):
				draw_rect(Rect2(x,140,10,250),Color("#38383b"))
			draw_rect(Rect2(180,270,180,120),Color("#806b50"))
		elif scene_id == "mansion":
			draw_rect(Rect2(620,100,260,290),Color("#594c48"))
			draw_rect(Rect2(650,130,200,5),Color("#c7aa78"))

func _draw_world_objects() -> void:
	var doors: Array = LOCATIONS[scene_id]["doors"]
	for door in doors:
		var x := float(door["x"]) - camera_x
		if x < -100 or x > 1060: continue
		draw_rect(Rect2(x-38,320,76,110),Color("#39343a"))
		draw_rect(Rect2(x-32,327,64,103),Color("#a78b66"))
		draw_rect(Rect2(x-23,344,46,86),Color("#28252a"))
		draw_string(ThemeDB.fallback_font,Vector2(x-75,310),str(door["label"]),HORIZONTAL_ALIGNMENT_CENTER,150,11,Color("#f2e1c2"))
	var tasks := _current_tasks()
	for task in tasks:
		if _is_task_done(str(task["id"])): continue
		if str(task["scene"]) != scene_id or task["type"] != "item": continue
		var x := float(task["x"]) - camera_x
		draw_rect(Rect2(x-12,FLOOR_Y-16,24,16),Color("#d6b86d"))
		draw_rect(Rect2(x-5,FLOOR_Y-23,10,8),Color("#f5e2a7"))
		draw_string(ThemeDB.fallback_font,Vector2(x-35,FLOOR_Y-32),str(task.get("name","УЛИКА")),HORIZONTAL_ALIGNMENT_CENTER,70,10,Color("#f5e2a7"))

func _draw_people() -> void:
	for person in _people_here():
		var x := float(person["x"]) - camera_x
		if x < -80 or x > 1040: continue
		draw_rect(Rect2(x-11,FLOOR_Y-49,22,43),Color("#29242a"))
		draw_rect(Rect2(x-8,FLOOR_Y-66,16,17),Color("#cda783"))
		draw_rect(Rect2(x-10,FLOOR_Y-69,20,7),Color("#4c3d36"))
		draw_string(ThemeDB.fallback_font,Vector2(x-70,FLOOR_Y-82),str(person["name"]),HORIZONTAL_ALIGNMENT_CENTER,140,11,Color("#17141a"))

func _draw_player() -> void:
	var x := player_x - camera_x
	draw_rect(Rect2(x-12,player_y-54,24,48),Color("#24212a"))
	draw_rect(Rect2(x-9,player_y-72,18,18),Color("#d2aa83"))
	draw_rect(Rect2(x-10,player_y-75,20,8),Color("#302b30"))
	draw_rect(Rect2(x-14,player_y-6,12,7),Color("#d0d0d0"))
	draw_rect(Rect2(x+2,player_y-6,12,7),Color("#d0d0d0"))

func _draw_world_hint() -> void:
	var target := _nearest_interaction()
	if not target.is_empty():
		draw_rect(Rect2(340,115,280,34),Color(0.06,0.05,0.07,0.88))
		draw_string(ThemeDB.fallback_font,Vector2(355,138),"E — "+str(target["label"]),HORIZONTAL_ALIGNMENT_LEFT,250,14,Color("#f0d49a"))

func _people_here() -> Array:
	var result: Array = PEOPLE.get(scene_id, []).duplicate(true)
	# В конторе показываем нужного хозяина города для текущей части.
	# Иначе два персонажа на одной точке перекрывают взаимодействие.
	if scene_id == "office":
		if part == 1:
			result = result.filter(func(person): return str(person.get("id", "")) != "oldboss")
		else:
			result = result.filter(func(person): return str(person.get("id", "")) != "boss")
	if part == 2 and scene_id == "avenue":
		result.append({"id":"courier","x":590.0,"name":"Курьер","role":"Местный житель","text":"Говорят, второй авторитет собирает вокруг себя половину города."})
	if part == 2 and scene_id == "police":
		result.append({"id":"andrey_zhukov","x":1000.0,"name":"Андрей Жуков","role":"Начальник милиции","text":"Я поддерживал второго авторитета. Виктор Жуков — мой сын. Ты наконец добрался до настоящей причины происходящего."})
	if part == 3 and scene_id == "office":
		result.append({"id":"first_authority_final","x":940.0,"name":"Первый авторитет","role":"Последняя встреча","text":"Ты слишком много узнал. Компромат больше никому не поможет."})
	return result

func _current_tasks() -> Array:
	var chapters: Array = _chapters_for_part()
	if chapter >= chapters.size(): return []
	return chapters[chapter]["tasks"]

func _active_task() -> Dictionary:
	for task in _current_tasks():
		if not _is_task_done(str(task["id"])):
			return task
	return {}

func _is_task_done(id: String) -> bool:
	return bool(completed.get(str(part)+"_"+id,false))

func _nearest_interaction() -> Dictionary:
	var best: Dictionary = {}
	var best_dist := 84.0
	for person in _people_here():
		var d := absf(float(person["x"])-player_x)
		if d < best_dist:
			best_dist = d
			best = {"type":"person","id":str(person["id"]),"label":str(person["name"]),"data":person}
	for task in _current_tasks():
		if task["type"] == "start" and str(task["scene"]) == scene_id and not _is_task_done(str(task["id"])):
			var start_dist := absf(float(task["x"])-player_x)
			if start_dist < best_dist:
				best_dist = start_dist
				best = {"type":"start","id":str(task["id"]),"label":"Начать историю","data":task}
		if task["type"] == "item" and str(task["scene"]) == scene_id and not _is_task_done(str(task["id"])):
			var d := absf(float(task["x"])-player_x)
			if d < best_dist:
				best_dist = d
				best = {"type":"item","id":str(task["id"]),"label":str(task.get("name","Осмотреть")),"data":task}
	for door in LOCATIONS[scene_id]["doors"]:
		var d := absf(float(door["x"])-player_x)
		if d < best_dist:
			best_dist = d
			best = {"type":"door","id":str(door["to"]),"label":str(door["label"]),"data":door}
	return best

func _interact() -> void:
	var target := _nearest_interaction()
	if target.is_empty():
		_toast("Подойди ближе к человеку, предмету или двери.")
		return
	if target["type"] == "door":
		_enter_location(target["data"])
	elif target["type"] == "start":
		_complete_task(str(target["id"]))
	elif target["type"] == "person":
		var p: Dictionary = target["data"]
		_open_task_dialog(str(p["id"]),str(p["name"]),str(p["role"]),str(p["text"]))
	elif target["type"] == "item":
		var it: Dictionary = target["data"]
		_open_task_dialog(str(it["id"]),str(it.get("name","Улика")),"УЛИКА",str(it.get("text","Ты внимательно осматриваешь предмет.")))

func _open_task_dialog(id: String, title: String, role: String, text_value: String) -> void:
	var task := _active_task()
	var expected := str(task.get("id",""))
	var accepted := id == expected or (id == "oldboss" and expected == "oldboss_return")
	var final_text := text_value
	if part == 2 and id == "andrey_zhukov":
		final_text = "— Я поддерживал второго авторитета. Виктор Жуков — мой сын. Ты наконец добрался до настоящей причины происходящего."
	if part == 2 and id == "oldboss" and expected == "oldboss_return":
		final_text = "— Город меняется. Теперь ты знаешь, кто стоит за второй стороной. Но эта история ещё не закончена."
	if part == 3 and id == "lawyer":
		final_text = "— В компании Жукова провели перевод одного миллиона долларов без согласования с акционерами. Мелкие нарушения сейчас подчищают, но этот перевод остаётся в документах."
	if part == 3 and id == "third_authority":
		final_text = "— Жуков предал и меня. Я помогу тебе врачами, деньгами, юристами и людьми. Теперь у тебя есть союзник."
	if part == 3 and id == "second_authority":
		final_text = "— Ты ждал Андрея? За Виктором приехал я. Он снова всех использовал. Уезжай, пока ещё можешь."
	if part == 3 and id == "andrey_zhukov":
		final_text = "— Ты хотел увидеть меня. Тогда выслушай правду: я твой биологический отец."
	if part == 3 and id == "first_authority_final":
		final_text = "— Ты выполнил свою работу. Но теперь компромат уничтожен, а ты знаешь слишком много. На этом наша история заканчивается."
	_show_dialogue(title,role,final_text, "Продолжить", func():
		if accepted:
			_complete_task(id)
		elif id == "start_part2" and part == 2:
			_complete_task(id)
		else:
			_toast("Это интересно, но сейчас цель другая.")
	)

func _complete_task(id: String) -> void:
	completed[str(part)+"_"+id] = true
	_add_history("Выполнено: "+id.replace("_"," "))
	if part == 3 and id == "lawyer":
		_play_cutscene("lawyer")
	elif part == 3 and id == "viktor":
		_play_cutscene("victor")
	var tasks := _current_tasks()
	var all_done := true
	for task in tasks:
		if not _is_task_done(str(task["id"])):
			all_done = false
			break
	if all_done:
		chapter += 1
		var chapters: Array = _chapters_for_part()
		if part == 3 and chapter == 3:
			_play_cutscene("attack")
		elif part == 3 and chapter == 6:
			_play_cutscene("reveal")
		if chapter >= chapters.size():
			_show_ending()
		else:
			var ch: Dictionary = chapters[chapter]
			_add_history("Новая глава: "+str(ch["title"]))
			_toast("Глава завершена. Новая цель обновлена.")
	_refresh_hud()
	_save_game()
	queue_redraw()

func _enter_location(door: Dictionary) -> void:
	var destination := str(door["to"])
	if destination == "street" or destination == "avenue" or destination == "square":
		scene_id = destination
		player_x = float(door.get("exit",120.0))
	else:
		scene_id = destination
		player_x = 110.0
	player_y = FLOOR_Y
	velocity_y = 0.0
	on_ground = true
	_add_history("Место: "+str(LOCATIONS[scene_id]["name"]))
	_refresh_hud()
	_save_game()
	queue_redraw()

func _show_dialogue(title: String, role: String, body: String, action_text: String, action: Callable) -> void:
	dialogue_open = true
	dialogue_panel.visible = true
	dialogue_title.text = role+" · "+title
	dialogue_text.text = body
	for child in dialogue_buttons.get_children():
		child.queue_free()
	var button := Button.new()
	button.text = action_text
	button.custom_minimum_size = Vector2(0,44)
	button.pressed.connect(func(): _close_dialogue(); action.call())
	dialogue_buttons.add_child(button)

func _close_dialogue() -> void:
	dialogue_open = false
	dialogue_panel.visible = false

func _show_journal() -> void:
	var chapters: Array = _chapters_for_part()
	var notes := "История завершена."
	if chapter < chapters.size():
		notes = str(chapters[chapter]["notes"])
	_show_dialogue("Дневник дела","ЗАПИСИ",notes+"\n\nПоследние события:\n"+ "\n".join(history.slice(maxi(0,history.size()-6),history.size())), "Закрыть", func(): pass)

func _show_ending() -> void:
	if part == 3:
		ending_after_cutscene = true
		_play_cutscene("ending")
		_add_history("Третья часть завершена")
		return
	var title := "Первая часть завершена" if part == 1 else "Вторая часть завершена"
	_show_dialogue(title,"PIXEL · КРИМИНАЛЬНЫЙ АВТОРИТЕТ","История этой части закончена. Прогресс сохранён. Можно перейти к другой части игры.", "Продолжить", func(): pass)
	_add_history(title)

func _chapters_for_part() -> Array:
	if part == 1:
		return PART1
	if part == 2:
		return PART2
	return PART3

func _play_cutscene(kind: String) -> void:
	if cinematic == null:
		return
	var sequence: Array = []
	if kind == "intro":
		sequence = [
			{"tone":"black","chapter":"КРИМИНАЛЬНЫЙ АВТОРИТЕТ III","subtitle":"ЗАРЕЧЕНСК. 1998 ГОД.\nГОРОД БОЛЬШЕ НЕ ПРИНАДЛЕЖИТ НИКОМУ.","duration":3.2,"zoom":1.0,"shift":0.0,"people":[]},
			{"tone":"street","chapter":"ЗАРЕЧЕНСК · НОЧЬ","subtitle":"Дождь смывает следы, но не старые долги.","duration":4.2,"zoom":1.13,"shift":-26.0,"rain":true,"people":[{"x":250,"y":355,"color":"#171a21"},{"x":730,"y":355,"color":"#242128"}]},
			{"tone":"office","chapter":"ПОСЛЕДНИЕ ПЕРЕГОВОРЫ","subtitle":"Первый авторитет: «Жуков решил, что может забрать у меня весь город».","duration":4.4,"zoom":1.16,"shift":-20.0,"people":[{"x":300,"y":350,"color":"#24232a"},{"x":680,"y":350,"color":"#3a3030"}]},
			{"tone":"office","chapter":"ПРЕДАТЕЛЬСТВО","subtitle":"«Ты слишком много знаешь». В комнате становится тихо.","duration":3.2,"zoom":1.24,"shift":24.0,"people":[{"x":390,"y":350,"color":"#24232a"},{"x":650,"y":350,"color":"#3a3030"}]},
			{"tone":"street","chapter":"НАПАДЕНИЕ","subtitle":"Внезапный грохот разрывает тишину. Камера остаётся на пустой мокрой улице.","duration":2.1,"zoom":1.2,"shift":-12.0,"rain":true,"people":[{"x":420,"y":350,"color":"#202128"}]},
			{"tone":"hospital","chapter":"ПОСЛЕ НАПАДЕНИЯ","subtitle":"Ты выжил. Третий авторитет оплатил лечение и ждёт разговора.","duration":4.0,"zoom":1.12,"shift":18.0,"people":[{"x":350,"y":345,"color":"#20272b"},{"x":700,"y":350,"color":"#37302b"}]},
			{"tone":"office","chapter":"НОВАЯ ВОЙНА","subtitle":"— Люди Жукова отправляют моих людей в тюрьму. Надо с ним разобраться.","duration":4.2,"zoom":1.14,"shift":14.0,"people":[{"x":340,"y":340,"color":"#25232a"},{"x":680,"y":340,"color":"#302b30"}]}
		]
	elif kind == "lawyer":
		sequence = [
			{"tone":"documents","chapter":"ЧУЖОЙ АДВОКАТ","subtitle":"Адвокат Жукова оказывается в закрытой комнате для разговора.", "zoom":1.12,"shift":-16.0,"people":[{"x":330,"y":350,"color":"#24252b"},{"x":680,"y":350,"color":"#3b3030"}]},
			{"tone":"documents","chapter":"ПРИЗНАНИЕ","subtitle":"На столе остаются документы о переводе одного миллиона долларов.", "zoom":1.18,"shift":20.0,"people":[{"x":480,"y":350,"color":"#26232a"}]}
		]
	elif kind == "victor":
		sequence = [
			{"tone":"office","chapter":"КАБИНЕТ ВИКТОРА","subtitle":"Виктор Жуков понимает, что встреча закончилась не так, как он рассчитывал.", "zoom":1.12,"shift":-18.0,"people":[{"x":330,"y":350,"color":"#24252b"},{"x":690,"y":350,"color":"#393033"}]},
			{"tone":"street","chapter":"НОВОЕ МЕСТО ВСТРЕЧИ","subtitle":"Следующий кадр — закрытый ангар на окраине Зареченска.", "zoom":1.16,"shift":18.0,"people":[{"x":480,"y":350,"color":"#202126"}]}
		]
	elif kind == "attack":
		sequence = [
			{"tone":"street","chapter":"ПОКУШЕНИЕ","subtitle":"Пуля попадает в грудь. Кадр обрывается, звук резко стихает.","zoom":1.18,"shift":-24.0,"people":[{"x":450,"y":350,"color":"#1b1c22"},{"x":570,"y":350,"color":"#302a2a"}]},
			{"tone":"hospital","chapter":"ЧАСТНАЯ КЛИНИКА","subtitle":"Ты выжил. Третий авторитет оплатил лечение и ждёт разговора.","zoom":1.1,"shift":18.0,"people":[{"x":350,"y":350,"color":"#242a2b"},{"x":700,"y":350,"color":"#332b2b"}]}
		]
	elif kind == "reveal":
		sequence = [
			{"tone":"warehouse","chapter":"АНГАР","subtitle":"За Виктором приезжает не Андрей, а Второй авторитет.","zoom":1.12,"shift":-20.0,"people":[{"x":300,"y":350,"color":"#28242a"},{"x":650,"y":350,"color":"#343039"}]},
			{"tone":"warehouse","chapter":"НЕЖДАННЫЙ ГОСТЬ","subtitle":"Второй авторитет падает. Ты требуешь, чтобы приехал Андрей.","zoom":1.18,"shift":18.0,"people":[{"x":390,"y":350,"color":"#24252b"},{"x":650,"y":350,"color":"#343039","pose":"fallen"}]},
			{"tone":"warehouse","chapter":"ОЖИДАНИЕ","subtitle":"Второй авторитет уезжает. В ангаре появляется Андрей Жуков.","zoom":1.1,"shift":-12.0,"people":[{"x":460,"y":350,"color":"#24252b"},{"x":740,"y":350,"color":"#393033"}]},
			{"tone":"warehouse","chapter":"ПОСЛЕДНЯЯ ВСТРЕЧА","subtitle":"Дым заполняет ангар. Андрей падает, а Виктор бросается к нему.","zoom":1.16,"shift":24.0,"smoke":true,"people":[{"x":430,"y":350,"color":"#24252b"},{"x":700,"y":350,"color":"#393033","pose":"fallen"}]},
			{"tone":"warehouse","chapter":"ПРАВДА","subtitle":"Виктор остаётся рядом с Андреем. Оказывается, Андрей был твоим биологическим отцом.","zoom":1.2,"shift":0.0,"people":[{"x":470,"y":350,"color":"#202126"},{"x":620,"y":350,"color":"#3b3030","pose":"fallen"}]}
		]
	elif kind == "ending":
		sequence = [
			{"tone":"documents","chapter":"КОМПРОМАТ","subtitle":"Первый авторитет уничтожает документы на миллион долларов.","zoom":1.12,"shift":-18.0,"people":[{"x":650,"y":350,"color":"#28242a"}]},
			{"tone":"office","chapter":"ПРЕДАТЕЛЬСТВО","subtitle":"Тот, кому ты помогал, теперь считает тебя угрозой.","zoom":1.16,"shift":22.0,"people":[{"x":340,"y":350,"color":"#24252b"},{"x":690,"y":350,"color":"#383034"}]},
			{"tone":"street","chapter":"КРИМИНАЛЬНЫЙ АВТОРИТЕТ III","subtitle":"Чёрный экран. История продолжается…","zoom":1.04,"shift":0.0,"people":[]}
		]
	cinematic.call("play", sequence)

func _on_cinematic_finished() -> void:
	if ending_after_cutscene:
		ending_after_cutscene = false
		_show_dialogue("КОНЕЦ?","КРИМИНАЛЬНЫЙ АВТОРИТЕТ III","Первый авторитет уничтожил компромат и попытался избавиться от тебя. Но почему он так боялся правды? ПРОДОЛЖЕНИЕ СЛЕДУЕТ.", "В титры", func(): pass)

func _switch_part() -> void:
	part = 1 if part >= 3 else part + 1
	chapter = 0
	if part == 1:
		scene_id = "street"
	elif part == 2:
		scene_id = "avenue"
	else:
		scene_id = "conference"
	player_x = 130.0
	player_y = FLOOR_Y
	_add_history("Начата часть "+str(part))
	_refresh_hud()
	_save_game()
	queue_redraw()
	if part == 3:
		_play_cutscene("intro")

func _refresh_hud() -> void:
	var chapters: Array = _chapters_for_part()
	var year := "1996" if part == 1 else ("1997" if part == 2 else "ПРОДОЛЖЕНИЕ")
	hud_label.text = "КРИМИНАЛЬНЫЙ АВТОРИТЕТ  ·  БЕСПЛАТНО  ·  ЧАСТЬ "+str(part)+"  ·  "+year+"  ·  "+str(LOCATIONS[scene_id]["name"])
	if chapter >= chapters.size():
		objective_label.text = "ИСТОРИЯ ЗАВЕРШЕНА"
		details_label.text = "Можно начать другую часть игры."
	else:
		var ch: Dictionary = chapters[chapter]
		var task := _active_task()
		objective_label.text = str(ch["title"])+"  |  "+str(ch["objective"])
		details_label.text = str(ch["desc"])+"   Следующий шаг: "+str(task.get("name",task.get("id","начало"))).replace("_"," ")
	part_button.text = "Часть 2 →" if part == 1 else ("Часть 3 →" if part == 2 else "← Часть 1")
	log_label.clear()
	for line in history.slice(maxi(0,history.size()-5),history.size()):
		log_label.append_text("• "+line+"\n")

func _add_history(line: String) -> void:
	history.append(line)
	if history.size() > 30:
		history.pop_front()
	_refresh_hud()

func _toast(message: String) -> void:
	toast_text = message
	toast_left = 2.5
	queue_redraw()

func _save_game() -> void:
	var data := {"part":part,"chapter":chapter,"scene":scene_id,"player_x":player_x,"completed":completed,"history":history}
	var file := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH,FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	part = clampi(int(parsed.get("part",1)), 1, 3)
	chapter = int(parsed.get("chapter",0))
	scene_id = str(parsed.get("scene","street"))
	if not LOCATIONS.has(scene_id):
		scene_id = "street"
	player_x = float(parsed.get("player_x",130.0))
	completed = parsed.get("completed",{})
	history.assign(parsed.get("history",["Продолжение истории."]))
	player_y = FLOOR_Y

func _exit_tree() -> void:
	_save_game()
