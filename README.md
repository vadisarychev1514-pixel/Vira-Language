<p align="center">
  <img src="logo.svg" width="128" alt="C EXTRA Logo">
</p>

# C EXTRA (`.ce`) & LANG CONC (`.lang`)

Автономный **self-hosted компилятор** со встроенным бэкендом **LLVM 19 + LLD** (без внешнего `clang`, `gcc` или Python).
Компилирует простые программы за **~10–12 мс**, генерирует нативный ELF (x86_64 / AArch64) и сочетает нативную скорость C/LLVM с удобством C# и Python.

---

## Структура репозитория (ветки)

| Ветка | Назначение |
|---|---|
| **`main`** | Главная страница, документация и лицензия (`MIT`) |
| **[`CE`](../../tree/CE)** | Чистый дистрибутив **C EXTRA (`.ce`)**: `install.sh`, `uninstall.sh`, `hello.ce`, учебник, рантаймы и расширение VS Code |
| **[`LANG`](../../tree/LANG)** | Полная расширенная версия: исходный код компилятора (`langc.lang`), `llvm_bridge.cpp`, рантаймы и 54 автотеста (`hello.lang`–`t53.lang`) |

---

## Быстрый старт (ветка `CE` / Releases)

```bash
# Установка из дистрибутива (без sudo, в ~/.local)
./install.sh

# Создать и запустить проект
ct new console myapp
cd myapp
ct run
```

Пример на `.ce` (**C EXTRA**):

```csharp
string name;
read(name);
i32 x = 41;
print($"Привет, {name}! x + 1 = {x + 1}");
```

---

## Основные возможности

- **CLI в стиле `dotnet`:** `new console`, `new class`, `build`, `run`, `test`, `check`, `clean`, `words`, `zen`, `-o`, `--fast`, `--debug`, `--emit-ll`, `--emit-obj`, `--target <triple>`.
- **Типы:** `i8..i128`, `bi` (BigInt произвольной точности), `float`, `double`, `decimal`, `bdecimal`, `bool`, `char`, `str`/`string`, `dyn`, `object`/`any`, `list`, `dict`, `Thread`, `T?` (nullable).
- **Память:** стек, куча (`mall`/`reall`/`clear`), `scope` (RAII), `using`/`IDisposable`, `ref`/`out`/`in`, `unsafe`/`fixed`/`stackalloc`, `weak`, `readonly`, `static readonly`, `volatile`, `threadlocal`.
- **ООП и функциональное программирование:** `class`, `struct`, `raw struct`, `interface`, `abstract`/`sealed`/`partial`, `record` + `{ get; init; }` + `with`, `enum`, `union`, `delegate`/`event`, перегрузка операторов, `implicit`/`explicit operator`, пользовательские литералы (`100_K`, `1.5_m`), f-строки (`f"..."`, `$"..."`), extension-методы, LINQ (`.where()`, `.select()`, `.sum()`, `.count()`), `match`, `async`/`await`, `yield`, `lock`.
- **Скорость сборки и кода:** ~10–12 мс на сборку небольших файлов (ленивое подключение рантаймов), скорость выполнения циклов и матриц на уровне `g++ -O2`.

---

## Лицензия

[MIT License](LICENSE)
