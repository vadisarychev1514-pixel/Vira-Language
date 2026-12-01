# CT — компилятор языка C EXTRA (`.ce`)

Автономный self-hosted компилятор со встроенным LLVM 19 (`X86;AArch64`) и `lld` (без внешнего `clang`).
Основное расширение исходников — **`.ce`** (также поддерживается `.lang`).

## Использование

```bash
./ct new console [dir]          # создать проект (ct.proj + main.ce + .gitignore)
./ct new class <Name>           # создать шаблон класса <Name>.ce
./ct new <file.ce>              # создать файл
./ct build [file|proj] [flags]  # собрать проект или файл
./ct run [file|proj] [flags]    # собрать и запустить
./ct test [file.ce]             # запустить тесты
./ct check <file.ce>            # проверить синтаксис
./ct clean                      # удалить bin/, *.ll, *.o, *.out
./ct words                      # список ключевых слов, типов и встроенных функций
./ct --version | --help         # версия и справка
```

Флаги: `-o <path>`, `--fast` / `--release` (`-O2`), `--debug` (`-O0`), `--emit-ll`, `--emit-obj`, `--target <triple>`.

## Примеры

```bash
./ct new console myapp
./ct run myapp/ct.proj
./ct build hello.ce --fast -o bin/hello
./ct build hello.ce --target aarch64-linux-gnu --emit-obj
./ct build hello.ce --target x86_64-pc-windows-gnu --emit-obj
```

Подробное руководство по языку см. в [УЧЕБНИК.md](УЧЕБНИК.md).
