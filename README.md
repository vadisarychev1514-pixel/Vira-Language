# C EXTRA (`.ce`) & LANG CONC (`.lang`) — self-hosted компилятор

Репозиторий объединяет два варианта:
- **CE (`ce/`, расширение `.ce`)** — чистый язык **C EXTRA** с быстрой установкой (`install.sh`), примером `hello.ce` и расширением VS Code.
- **LANG (корень репозитория, расширение `.lang`)** — расширенная версия и полный исходный код self-hosted компилятора (`langc.lang`), `llvm_bridge.cpp`, рантаймы и 54 теста.

100% self-hosted компилятор языка LANG CONC / CT (C Tetra). Написан на самом языке (`langc.lang`), генерирует LLVM IR в памяти и собирает нативные бинарники через встроенные **LLVM 19 + LLD** без внешнего `clang` и Python.

```
.lang / ct.proj  →  [Preprocessor]  →  [Lexer]  →  [Parser]  →  [CodeGen → LLVM IR]  →  LLVM 19 + LLD  →  нативный ELF
```

## CLI (в стиле `dotnet`)

```bash
./lang new console [dir]          # создать проект (ct.proj + main.lang + .gitignore)
./lang new class <Name>           # создать шаблон класса <Name>.lang
./lang new <file.lang>            # создать одиночный файл
./lang build [file|proj] [flags]  # собрать проект или файл (ищет ct.proj / lang.proj / main.lang)
./lang run [file|proj] [flags]    # собрать и запустить
./lang test [file.lang]           # прогнать все тесты (hello..t53) или конкретный тест
./lang check <file.lang>          # быстрая проверка синтаксиса без кодогенерации
./lang clean                      # очистить артефакты сборки (bin/, *.ll, *.o, *.out)
./lang words                      # список ключевых слов, типов и встроенных функций
./lang --version | --help         # версия и справка
```

Флаги `build` / `run`:
- `-o <path>` / `--out <path>` — путь к выходному бинарнику (по умолчанию `bin/<name>` для проекта или `<base>` для файла).
- `--fast` / `--release` (`-c Release`) — оптимизация `-O2`.
- `--debug` (`-c Debug`) — `-O0` (отладочный режим).
- `--emit-ll` — сохранить LLVM IR (`.ll`).
- `--emit-obj` — собрать только объектный файл (`.o`).
- `--target <triple>` — кросс-компиляция (например `aarch64-linux-gnu`, `x86_64-pc-windows-gnu`, `aarch64-apple-darwin`).

## Возможности языка (паритет с C# + системный уровень)

| Область | Возможности |
|---|---|
| Типы | `void`, `bool`/`i1`, `i8 i16 i24 i32 i48 i64 i96 i128`, `bi` (произвольная точность), `float`, `double`, `decimal`, `bdecimal`, `char`, `str`/`string`, `ptr`, `dyn`, `object`/`any`, `list`, `dict`, `Thread`, `T?` (nullable) |
| Переменные и память | `const`, `global`, `stack`, `heap`, `scope` (RAII), `fix`, `readonly`, `static readonly`, `volatile`, `threadlocal`, `weak`, `using` / `IDisposable`, `mall`/`reall`/`clear`, `ref`/`out`/`in`, `unsafe`/`fixed`/`stackalloc` |
| ООП и типы данных | `class`, `struct` (packed), `raw struct` (C-ABI), `interface`/`implements`, `abstract`/`sealed`, `partial class`, `record` + `{ get; init; }` + `with { ... }`, `enum`, `union`, наследование `: Base` + `: this(...)`/`: base(...)`, конструкторы и `~Dtor()`, `static C()`, перегрузка операторов, индексаторы `this[...]`, `implicit`/`explicit operator`, `new { ... }` |
| Функциональное и LINQ | Лямбды, замыкания, `delegate`/`event` (`+=`/`-=`), extension-методы (`this T x`), `.where()`, `.select()`, `.sum()`, `.count()`, `match` / `switch`-выражения, кортежи + `let (a, b) = ...`, `params`, optional/named аргументы |
| Поток и асинхронность | `if/elif/else`, `also if`, `switch`/`cswitch`, `while`, `do while`, `for`, `foreach` (`for x in arr`, `for k, v in dict`, `range(n)`), `try`/`catch`/`throw`, `async`/`await` (pthread), `yield`, `Thread` (`start`/`join`), `lock (obj) { }`, `checked`/`unchecked` |
| Метапрограммирование | Атрибуты `[Attr]`, `typeof(x).name`, `get_fields()`, `nameof()`, `sizeof()`, `default`, препроцессор `#define`/`#if`/`#ifdef`/`#else`/`#endif`/`#include`, пользовательские литералы (`100_K`, `1.5_m`) |
| Стандартная библиотека | Математические (`sqrt`, `pow`, `sin`, `cos`, ...), строковые (`str_split`, `str_join`, `str_trim`, `str_find`, `str_replace`, `str_to_upper`, `str_to_lower`), `map_*`, `dict_*`, `list_new`, `pq_*`, `file_read`/`file_write`, `sort`, `now_ms`, `sys_exec` |

## Тесты

`./lang test` прогоняет **54 теста** (`hello.lang` и `t1.lang`–`t53.lang`), покрывающие все возможности языка, включая `bi`, ООП, интерфейсы, LINQ, `async`/`await`, `Thread`, `lock`, `weak`, `readonly`, `volatile`, `threadlocal`, `object`/`any`, `implicit`/`explicit` и пользовательские литералы.

## Пересборка компилятора (bootstrap)

```bash
cd /home/vadim/Документы/LANG
./lang build langc.lang --fast --emit-obj
g++ -Os -Wl,--gc-sections -s langc.o \
  /home/vadim/.cache/lang-llvm/install/lib/liblang_llvm.a \
  -L/home/vadim/.cache/lang-llvm/install/lib -llldELF -llldCommon \
  $(/home/vadim/.cache/lang-llvm/build/bin/llvm-config --libs core irreader passes lto option x86 aarch64 --system-libs) \
  -lpthread -o lang_new && rm -f langc.o && mv lang_new lang
./lang build langc.lang --fast --emit-obj && rm -f langc.o   # stage 2
./lang test
```

## Рантайм-файлы

Компилятор встраивает `bi_runtime.ll` (bignum), `dec_runtime.ll` (decimal) и `sd_runtime.ll` (строки/словари), расположенные рядом с бинарником.
