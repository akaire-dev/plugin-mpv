# akaire для mpv

Українські субтитри до аніме просто в [mpv](https://mpv.io). Відкрийте серію, і скрипт сам знайде її на
[akaire](https://akaire.pp.ua) за назвою файлу та ввімкне субтитри разом зі шрифтами й оформленням команди.

## Встановлення

Потрібен mpv 0.39 або новіший. Та сама команда оновлює akaire, ваші налаштування вона не чіпає.

**Windows** (PowerShell):

```powershell
irm https://raw.githubusercontent.com/akaire-dev/plugin-mpv/HEAD/installers/windows.ps1 | iex
```

**Linux і macOS** (потрібні `curl` і `unzip`):

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/akaire-dev/plugin-mpv/HEAD/installers/unix.sh)"
```

Після встановлення перезапустіть mpv.

<details>
<summary>Портативний mpv, інша тека, встановлення вручну</summary>

- **Портативний mpv у Windows:** виконайте команду в теці, де лежить `portable_config`.
- **Інша тека налаштувань:** задайте її у змінній `MPV_CONFIG_DIR`. Теки Flatpak і Snap інсталятор знаходить сам.
- **Вручну:** розпакуйте [akaire.zip](https://github.com/akaire-dev/plugin-mpv/releases/latest/download/akaire.zip)
  у теку налаштувань mpv (`~/.config/mpv`, у Windows `%APPDATA%\mpv`).
- **Видалити:** приберіть звідти `scripts/akaire` і `script-opts/akaire.conf`.

</details>

## Користування

Просто відкрийте серію. Якщо у файлі вже є українські субтитри, akaire сам нічого не вмикає.

**Alt+a** відкриває меню, де можна:

- вибрати реліз іншої команди: для цього аніме akaire її запамʼятає;
- знайти аніме вручну, якщо назву файлу прочитано не так;
- прибрати субтитри akaire.

Іншу клавішу можна призначити в `input.conf`: `Ctrl+u script-binding akaire/menu`.

## Налаштування

Вони у файлі `script-opts/akaire.conf` у теці налаштувань mpv, з поясненням до кожного. Наприклад:

| Параметр  | Що робить                                                                          |
| --------- | ---------------------------------------------------------------------------------- |
| `auto`    | `no` — шукати субтитри лише через Alt+a                                            |
| `format`  | `srt` — простий текст замість `ass` з оформленням                                  |
| `fonts`   | `no` — не встановлювати шрифти релізів                                             |
| `api_key` | Ваш ключ API з налаштувань akaire. Необовʼязковий, але з ним більший ліміт запитів |

## Розробка

Як влаштовано код, описано на початку [`akaire/main.lua`](akaire/main.lua). Тести:

```sh
luajit tests/run.lua
bash tests/installer_test.sh
```

## Ліцензія

[MIT](LICENSE)
