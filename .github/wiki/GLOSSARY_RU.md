# Глоссарий снабжения и видеонаблюдения

В консоли член экипажа подаёт **заявку**. Сотрудник отдела снабжения одобряет её, и в списке появляется **заказ**. При подаче консоль печатает бланк заявки. Вместе с грузом приходит **накладная**, по которой сверяют содержимое ящика.

## Термины из билда

В таблицах приведены формы из игровых строк. У одного английского названия могут быть разные переводы в зависимости от типа объекта.

| Оригинал | Перевод | Где используется |
|---|---|---|
| Quartermasters | отдел снабжения, ОС | [Отдел и его помещения](../../code/game/area/station_areas.dm#L756) |
| Cargo Bay | склад ОС | [Склад снабжения](../../code/game/area/station_areas.dm#L772) |
| Cargo Lobby | приёмная отдела снабжения | [Приёмная на «Дельте»](../../code/game/area/delta_areas.dm#L52) |
| Cargo Maintenance | техтоннель отдела снабжения | [Технические помещения](../../code/game/area/station_areas.dm#L108) |
| Quartermaster's Office | кабинет завхоза | [Кабинет руководителя ОС](../../code/game/area/station_areas.dm#L778) |
| Mail Office | почта | [Зона почты](../../code/game/area/station_areas.dm#L766) |
| Mining office | офис шахтёров | [Шахтёры в ОС](../../code/game/area/station_areas.dm#L799) |
| Supply shuttle | грузовой шаттл | [На станции и в доке](../../code/game/area/shuttle_areas.dm#L51) |
| Arrival Shuttle | трансферный шаттл | [Прибытие](../../code/game/area/shuttle_areas.dm#L63) |
| CentCom, CentComm | Центком | [Сообщения консоли связи](../../code/game/machinery/computer/communications.dm#L472) |
| Online shop | «ГрузТорг» | [Имя магазина](../../code/__DEFINES/misc.dm#L318) |
| Export tax | налог на экспорт | [Проводки при продаже](../../code/controllers/subsystem/shuttles.dm#L440) |
| Shipping manifest | накладная | [Бланки поставок](../../code/modules/paperwork/predefined_forms.dm#L220) |
| Mindshield implant | имплант защиты разума | [Импланты](../../code/game/objects/items/weapons/implants/mindshield.dm#L66) |
| Loyalty implant | имплант лояльности | [Импланты](../../code/game/objects/items/weapons/implants/mindshield.dm#L83) |
| Volitional neuroinhibitor | волевой нейроингибитор | [Импланты](../../code/game/objects/items/weapons/implants/misc.dm#L252) |

### Помещения на мониторе

| Оригинал | Перевод | Источник |
|---|---|---|
| Security camera monitor | монитор камер видеонаблюдения | [Монитор на шаттле](../../code/modules/locations/shuttles/computer.dm#L9) |
| AI Chamber | ядро ИИ | [Помещение ИИ](../../code/game/area/station_areas.dm#L950) |
| Armory | оружейная | [Оружейная](../../code/game/area/station_areas.dm#L692) |
| Atmospherics | атмосферный отдел | [Инженерные помещения](../../code/game/area/station_areas.dm#L55) |
| Bridge | мостик | [Командный отсек](../../code/game/area/station_areas.dm#L260) |
| Brig | бриг | [Служба безопасности](../../code/game/area/station_areas.dm#L656) |
| Captain's Office | капитанская рубка | [Капитан](../../code/game/area/station_areas.dm#L270) |
| Chief Engineer's Office | кабинет старшего инженера | [Инженерный отдел](../../code/game/area/station_areas.dm#L49) |
| Cyborg Station | зарядная станция киборгов | [Телекоммуникации](../../code/game/area/station_areas.dm#L991) |
| Engine Room | машинное отделение | [Двигатель](../../code/game/area/station_areas.dm#L33) |
| EVA Storage | хранилище ВКД | [Оборудование для выхода в космос](../../code/game/area/station_areas.dm#L891) |
| Medbay | медблок | [Медицина](../../code/game/area/station_areas.dm#L536) |
| Mech Bay | склад мехов | [Робототехника](../../code/game/area/station_areas.dm#L873) |
| Security Checkpoint | КПП службы безопасности | [Служба безопасности](../../code/game/area/station_areas.dm#L725) |
| Security Office | офис службы безопасности | [Служба безопасности](../../code/game/area/station_areas.dm#L645) |
| Warden's Office | кабинет смотрителя | [Смотритель](../../code/game/area/station_areas.dm#L687) |

## Формулировки в консолях

| Оригинал | Текст интерфейса | Контекст |
|---|---|---|
| Supply console | консоль шаттла снабжения | Заказы и вызов шаттла |
| QM Supply console | консоль снабжения завхоза | Вариант со свободным доступом |
| Supply request console | консоль заявок на снабжение | Терминал для экипажа |
| Request items | Подать заявку | До одобрения деньги остаются на счёте |
| Order items | Заказать груз | Переход к категориям |
| Approve / Authorize Order | Одобрить / Одобрить заказ | Списание стоимости заказа |
| Requested by | Заявитель | В списке одобренных заказов тот же человек обозначен как заказчик |
| Requisition form | бланк заявки | Печатается при подаче |
| Referrer revenue | выплата за рекомендацию | Доля стоимости доставки при покупке по реферальной ссылке |
| Supply dock | док снабжения | Точка погрузки вне станции |
| Send away | Отправить шаттл в док | Отправка со станции |
| Send to station | Вызвать шаттл на станцию | Возврат с грузом |
| Body camera | нагрудная камера | Камера сотрудника СБ |
| Head mounted camera | нашлемная камера | Камера в шлеме |
| Search for a camera | Поиск камеры | По русской подписи или исходной метке |
| Jump To Camera | Перейти к камере | Выбор в усовершенствованной консоли |
| End Camera View | Завершить просмотр | Выход из режима наблюдения |
| Zoom / Reset View | Масштаб / Сбросить вид | Управление мини-картой |

## Как дополнять перевод

- Для названия игрового объекта сохраните `name`, заполните шесть форм `cases` и укажите род по [руководству проекта](TRANSLATION.md).
- В [каталоге](../../code/modules/cargo/packs.dm) ключ заказа строится из английского имени набора. Указывайте русское название в его объявлении, а у каждого предмета задавайте `catalog_name` в файле самого типа. Консоль показывает его ещё до создания предмета.
- На [картах](../../maps) пишите русскую подпись камеры в `c_tag_ru` рядом с её сетевым ключом `c_tag`. Сохраняйте номера и стороны света. Камеры, названные игроками, сохраняют заданные игроками названия.
- Пишите текст прямо в объявлении объекта или в месте вывода. Не добавляйте функции перевода, списки соответствий и словари в игровой код. Термины для сверки храните в [CSV](../../tools/translation/glossary.csv).

Для сверки терминов пригодятся [словарь переводчиков](https://wiki.taucetistation.org/Перевод), [описания консолей](https://wiki.taucetistation.org/Computers) и [список поставок](https://wiki.taucetistation.org/Supply_crates) на вики Tau Ceti Station.
