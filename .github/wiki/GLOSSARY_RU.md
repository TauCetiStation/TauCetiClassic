# Как проверить перевод Tau Ceti Classic

[Открыть глоссарий в Google Таблицах](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=2093558202) · [Последняя партия](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=2093558202&fvid=577688647) · [Как проверять](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=1907308458)

1. Сравните оригинал в A и перевод в B. Уточните контекст в C. Ссылка в G открывает исходник на момент выгрузки.
2. В жёлтой колонке **D** можно предложить готовую замену. Если поле пустое, проверяем вариант из B. Перед заменой предложения снимите обе отметки. Разногласия обсудите в [ПР №15136](https://github.com/TauCetiStation/TauCetiClassic/pull/15136).
3. **Гусев** отмечает согласие в **E**, **Аззи** в **F**. Отметки доступны всем редакторам, личность голосующего не проверяется. Статус в H меняется автоматически. Две галочки означают «Одобрено» для замены или «Оставить» для текущего варианта.

## Подборки для ревью

| Что посмотреть | Как пользоваться |
|---|---|
| [Ждём Гусева](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=2093558202&fvid=784515349) · [Ждём Аззи](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=2093558202&fvid=95408931) | Один уже согласен, осталось второе мнение |
| [На проверку](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=2093558202&fvid=772426915) · [Проверить снова](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=2093558202&fvid=1740645284) | Строки из изменений ПРа и повторная проверка после правок |
| [Спорные](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=2093558202&fvid=1121472335) · [Расхождения](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=2093558202&fvid=902569312) | В J есть другой вариант или один оригинал переведён по-разному. Учитывайте назначение объекта |
| [Старый перевод](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=2093558202&fvid=178710611) · [Сверить источник](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=2093558202&fvid=1995716983) | Названия из исходного билда и случаи, где происхождение требует ручной проверки |
| [Предложения](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=2093558202&fvid=1491243824) · [Одобрено](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=2093558202&fvid=1315945960) | Предложенные замены и варианты с двумя отметками |
| [Обсуждения](https://docs.google.com/spreadsheets/d/15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA/edit#gid=1360877651) | Ссылки на вопросы ревьюеров к CSV и [первой версии памятки](https://github.com/KIBORG04/TauBORG/blob/7cf80c987f7dbb8721a5aea5d6f6bc478ff1ff41/.github/wiki/GLOSSARY_RU.md) |

Подборки показывают одни и те же строки. Используйте режимы фильтрации, чтобы не менять порядок для других участников. Падежи, примечания и служебные поля скрыты в N–W. Основной словарь хранится в [glossary.csv](../../tools/translation/glossary.csv). [Как перенести решения в код и обновить таблицу](../../tools/translation/README.md#ревью-в-google-таблицах).

## Снабжение и камеры

В консоли член экипажа подаёт **заявку**. Сотрудник отдела снабжения одобряет её, и в списке появляется **заказ**. При подаче консоль печатает бланк заявки. Вместе с грузом приходит **накладная**, по которой сверяют содержимое ящика.

- В [консоли снабжения](../../code/modules/cargo/console.dm) экипаж выбирает «Подать заявку», снабжение — «Заказать груз». В списке пишите «Одобрить», на странице заказа — «Одобрить заказ». Пока заявка рассматривается, игрок — заявитель, после одобрения — заказчик.
- Указывайте пункт назначения шаттла. На станции кнопка называется «Отправить шаттл в док», в доке — «Вызвать шаттл на станцию».
- Различайте [нагрудные и нашлемные камеры](../../code/game/machinery/computer/camera.dm). Для [мини-карты](../../tgui/packages/tgui/components/NanoMap.tsx) используйте «Масштаб» и «Сбросить вид».

## Как дополнять перевод

- Для названия игрового объекта сохраните `name`, заполните шесть форм `cases` и укажите род по [руководству проекта](TRANSLATION.md).
- В [каталоге](../../code/modules/cargo/packs.dm) ключ заказа строится из английского имени набора. Указывайте русское название в его объявлении, а у каждого предмета задавайте `catalog_name` в файле самого типа. Консоль показывает его ещё до создания предмета.
- На [картах](../../maps) пишите русскую подпись камеры в `c_tag_ru` рядом с её сетевым ключом `c_tag`. Сохраняйте номера и стороны света. Камеры, названные игроками, сохраняют заданные игроками названия.
- Пишите текст прямо в объявлении объекта или в месте вывода. Не добавляйте функции перевода, списки соответствий и словари в игровой код. Термины для сверки храните в [CSV](../../tools/translation/glossary.csv).

Для сверки терминов пригодятся [словарь переводчиков](https://wiki.taucetistation.org/Перевод), [описания консолей](https://wiki.taucetistation.org/Computers) и [список поставок](https://wiki.taucetistation.org/Supply_crates) на вики Tau Ceti Station.
