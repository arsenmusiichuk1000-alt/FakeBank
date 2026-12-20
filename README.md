# NovaBank — декоративний банк із прихованим трекером витрат

Нативний SwiftUI-застосунок для iPhone (iOS 16+). Зовні — звичайний банківський екран із вигаданим балансом і демо-операціями. Усередині, за секретною комбінацією, — локальне сховище витрат.

## Як відкрити приховане меню

1. На головному екрані швидко натисни **7 разів** по логотипу **NovaBank** (верхній лівий кут). Між тапами — не більше 2,5 секунди.
2. З'явиться екран «Секретний код».
3. Введи PIN. Стандартний PIN: **2580**.
4. Відкриється меню «Витрати»: додавання суми, категорії, коментаря й дати; список записів; свайп ліворуч — видалення; підсумок за поточний місяць і загальна кількість записів.
5. PIN можна змінити в меню витрат (іконка ключа). Кнопка «Закрити» або згортання застосунку ховає сховище.

Дані зберігаються лише на пристрої у `Application Support/NovaBankVault/expenses.json`. PIN зберігається як SHA-256-хеш із випадковою сіллю в `UserDefaults`.

## Структура

```
NovaBank/
├── project.yml                  # специфікація XcodeGen
├── .github/workflows/build-ipa.yml
├── scripts/build_ipa.sh         # збірка unsigned IPA на macOS
└── NovaBank/
    ├── NovaBankApp.swift
    ├── Models/Expense.swift
    ├── Store/ExpenseStore.swift
    ├── Store/SecretStore.swift
    ├── Support/{Theme,Money,Haptics,ShakeEffect}.swift
    ├── Views/{RootView,BankHomeView,PinPadView,VaultView,AddExpenseView,ChangePinView}.swift
    └── Assets.xcassets
```

## Збірка IPA

На цій Windows-машині немає Xcode та iOS SDK, тому `.ipa` тут не компілюється. Проєкт збирається або в GitHub Actions (безкоштовний macOS-раннер), або локально на Mac.

### Варіант 1 — GitHub Actions

1. Створи репозиторій на GitHub і завантаж вміст папки `NovaBank` у гілку `main`.
2. Відкрий **Actions → Build unsigned IPA → Run workflow** (запускається і автоматично після push).
3. Після завершення завантаж артефакт **NovaBank-unsigned-ipa** — всередині `NovaBank-unsigned.ipa`.

```bash
cd NovaBank
git init -b main
git add .
git commit -m "NovaBank iOS app"
git remote add origin https://github.com/<user>/<repo>.git
git push -u origin main
```

### Варіант 2 — локально на macOS

```bash
brew install xcodegen
./scripts/build_ipa.sh
# результат: build/NovaBank-unsigned.ipa
```

Або відкрий теку у Xcode: `xcodegen generate && open NovaBank.xcodeproj`.

## Підпис і встановлення

IPA збирається непідписаним (`CODE_SIGNING_ALLOWED=NO`). Підпиши його своїм сертифікатом і профілем:

```powershell
python C:\Users\BOSS\sign_ipa.py build\NovaBank-unsigned.ipa -k cert.p12 -m app.mobileprovision -b com.dr1xx.novabank -o NovaBank-signed.ipa
```

Також підходять Sideloadly, AltStore, ESign тощо. Bundle ID за замовчуванням — `com.dr1xx.novabank`.

## Примітка

Інтерфейс банку суто декоративний: жодних мережевих запитів, реальних рахунків чи банківських інтеграцій немає. Кнопки швидких дій показують повідомлення «Демо-режим».
