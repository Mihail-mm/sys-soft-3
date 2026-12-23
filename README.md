# СПО · Лабораторная работа 3 · Вариант 2

Проект включает парсер ЛР1, графы ЛР2 и генератор кода для стековой ВМ. [Отчёт](report.md) · [Описание архитектуры](vm/stack.pdsl) · [Проверенный листинг](results/program.asm) · [Вывод RemoteTasks](results/program.txt)

## Запуск в CLion

Открыть папку проекта. В профиле Debug выбрать **lab3** и нажать Run. [Конфигурация](.run/lab3.run.xml) компилирует три файла из examples/program и создаёт `out/program.asm`. При передаче `--cfg out/graphs` также записываются CFG методов и граф вызовов. Для их просмотра можно выполнить `python render.py out/graphs` при установленном Graphviz.

## Запуск в RemoteTasks

Используется клиент из соседней папки `RemoteTasks` вместе с его DLL и ssl-cfg.yaml. Другой путь можно передать в `-ManagerDir`. В обычном терминале PowerShell из корня проекта ввести данные один раз на сеанс. Пароль не вводить прямо в командную строку.

```powershell
$env:Portable_RemoteTasks_Manager_Login = Read-Host 'Login'
$secret = Read-Host 'Password' -AsSecureString
$env:Portable_RemoteTasks_Manager_Password = [System.Net.NetworkCredential]::new('', $secret).Password
./scripts/run.ps1 out/program.asm
```

[Скрипт](scripts/run.ps1) передаёт серверу PDSL и листинг для Assemble, скачивает бинарный модуль .ptptb, затем передаёт его с описанием ВМ и файлом ввода задаче ExecuteBinaryWithInput. Рядом с листингом сохраняются .stdout и .stderr. Для основной программы ожидаются строки `sum=24`, `fact=120`, `42`, `stack`, `true`, `X`.

Дополнительные проверки после сборки в CLion выполняются в той же сессии.

```powershell
./scripts/run.ps1 vm/smoke.asm -InputFile vm/smoke.in
./cmake-build-debug/lab3.exe -o out/io.asm examples/io.txt
./scripts/run.ps1 out/io.asm -InputFile examples/io.in
./cmake-build-debug/lab3.exe -o out/ops.asm examples/ops.txt
./scripts/run.ps1 out/ops.asm
Remove-Item Env:Portable_RemoteTasks_Manager_Password
Remove-Item Env:Portable_RemoteTasks_Manager_Login
$secret.Dispose()
```

## Локальная сборка

Требуются CMake 3.20+, Ninja, C17 и генераторы Flex 2.6 и Bison 3.8. На этой машине компилятор входит в MinGW из CLion, Flex и Bison вызываются в Ubuntu через WSL. В Linux Flex и Bison должны быть доступны в PATH.

```sh
cmake -S . -B build -G Ninja
cmake --build build
ctest --test-dir build --output-on-failure
./build/lab3 -o out/program.asm --cfg out/graphs examples/program/main.txt examples/program/math.txt examples/program/util.txt
```

Параметр `-o` задаёт обязательный путь листинга. Родительская папка должна существовать. Входная точка по умолчанию — main без параметров, её можно изменить через `--entry имя`. Локальные тесты сверяют созданные листинги с проверенными на сервере файлами и обходятся без сетевого доступа.

## Деревья операций

В компактном CFG чтение x записывается как `GET(IDENT(x))`, а цель записи — как IDENT(x). Для развёрнутого CFG выполните из корня проекта

```powershell
./cmake-build-debug/lab3.exe --trees -o out/program.asm --cfg out/trees examples/program/main.txt examples/program/math.txt examples/program/util.txt
python render.py out/trees
Start-Process ./out/trees/math.gcd.svg
```

Рамка объединяет деревья одного базового блока. Пунктир показывает порядок выражений и условие IF. Цифры на сплошных рёбрах дерева задают порядок операндов. Для LOG_AND и LOG_OR подпись второго операнда указывает условие его вычисления.

## Интерактивный калькулятор

После сборки в CLion и ввода данных RemoteTasks выполните в том же терминале PowerShell из корня проекта

```powershell
New-Item -ItemType Directory -Force out | Out-Null
./cmake-build-debug/lab3.exe -o out/calc.asm examples/calc.txt
./scripts/run.ps1 out/calc.asm -Interactive
```

Скрипт собирает бинарный модуль и запускает `ExecuteBinaryWithInteractiveInput` в построчном режиме (`-il`). Ввод и вывод идут через терминал. Параметр `-InputFile` в этом режиме использовать нельзя.

Сначала введите количество выражений и нажмите Enter. Затем вводите по одному выражению на строку, оставляя пробел перед знаком операции. Например, для трёх вычислений введите

```text
3
12 + 5
-6 * 7
10 / 0
```

После каждой строки с выражением калькулятор выводит ответ (`17`, `-42`, `division by zero` соответственно). После последнего ответа программа завершается.

## Проверка calc, fib и io на RemoteTasks

После сборки lab3 и ввода данных доступа в той же сессии PowerShell выполните из корня проекта

```powershell
./scripts/check.ps1 -Cases calc,fib,io,echo
```

Без параметров [check.ps1](scripts/check.ps1) прогоняет также program, ops и smoke. Скрипт пересобирает листинги из исходных текстов, вызывает RemoteTasks и сверяет stdout с ожидаемым результатом с учётом регистра и пробелов. При несовпадении проверка останавливается. Для другого каталога сборки передайте -Compiler ./build/lab3.exe.

| Пример | Что подать на вход | Что показать |
|---|---|---|
| [calc](examples/calc.txt) | [Число выражений, затем по одному на строку](examples/calc.in). Между первым числом и знаком нужен пробел, например 12 + 5. | Пять операций, отрицательные числа, защита от нулевого делителя, неизвестный знак |
| [fib](examples/fib.txt) | [Индекс n](examples/fib.in) от 0 до 12 | Два рекурсивных вызова, печать F(0)…F(n). Лимит ограничивает стоимость наивной рекурсии. |
| [io](examples/io.txt) | [Два целых](examples/io.in), второе ненулевое | Чтение чисел, знаковые операции и вывод bool |
| [echo](examples/echo.txt) | [Одна строка ASCII](examples/echo.in) с переводом строки | Чтение до 80 байт через getc, запись в массив, печать длины и обратный вывод через putc |

Для показа своей строки ввода запустите после проверки, например, ./scripts/run.ps1 out/calc.asm -InputFile examples/calc.in. При изменении входных данных эталоны не обновляются автоматически.
