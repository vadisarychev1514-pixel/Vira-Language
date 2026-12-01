# Vira (`.va`)

Автономный self-hosted компилятор со встроенным LLVM 19 (`X86;AArch64`) и `lld` (без внешнего `clang`).
Основное расширение исходников — **`.va`** (также поддерживаются `.ce` и `.lang`).

## Использование

```bash
vira new console [dir]          # создать проект (vira.proj + main.va + .gitignore)
vira new class <Name>           # создать шаблон класса <Name>.va
vira new <file.va>              # создать файл
vira build [file|proj] [flags]  # собрать проект или файл
vira run [file|proj] [flags]    # собрать и запустить
vira test [file.va]             # запустить тесты
vira check <file.va>            # проверить синтаксис
vira clean                      # удалить bin/, *.ll, *.o, *.out
vira words                      # список ключевых слов, типов и встроенных функций
vira zen                        # дзен языка Vira
vira --version | --help         # версия и справка
```

Флаги: `-o <path>`, `--fast` / `--release` (`-O2`), `--debug` (`-O0`), `--emit-ll`, `--emit-obj`, `--target <triple>`.

## Примеры

```bash
vira new console myapp
vira run myapp/vira.proj
vira build hello.va --fast -o bin/hello
vira build hello.va --target aarch64-linux-gnu --emit-obj
```

Подробное руководство по языку см. в [УЧЕБНИК.md](УЧЕБНИК.md).
