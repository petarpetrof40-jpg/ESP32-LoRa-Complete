# Contributing / Вклад в проект

Спасибо за интерес к проекту **ESP32-LoRa-CC1101-NRF24L01**!  
Thank you for your interest in **ESP32-LoRa-CC1101-NRF24L01**!

---

## Как внести вклад / How to Contribute

### 1. Форк и клонирование / Fork and Clone

```bash
# Форкните репозиторий на GitHub, затем клонируйте
# Fork the repository on GitHub, then clone
git clone https://github.com/YOUR_USERNAME/ESP32-LoRa-CC1101-NRF24L01.git
cd ESP32-LoRa-CC1101-NRF24L01
```

### 2. Создайте ветку / Create a Branch

```bash
git checkout -b feature/your-feature-name
# или / or
git checkout -b fix/your-bug-fix
```

### 3. Внесите изменения / Make Changes

- Следуйте стилю кода существующих скриптов
- Добавляйте комментарии на русском и английском языках
- Тестируйте изменения на реальном устройстве M5Stack CARDPUTER ADV

### 4. Коммит / Commit

```bash
git add .
git commit -m "feat: add new RF command for CC1101"
# Используйте префиксы: feat, fix, docs, style, refactor, test
```

### 5. Push и Pull Request / Push and Pull Request

```bash
git push origin feature/your-feature-name
```

Откройте Pull Request на GitHub с описанием изменений.

---

## Стиль кода / Code Style

### PowerShell скрипты:

- Используйте `function` для многократно используемого кода
- Параметры функций описывайте через `param()`
- Добавляйте `Write-Host` с понятными сообщениями
- Закрывайте `SerialPort` в блоке `finally`

```powershell
# Пример хорошего стиля / Example of good style
function Send-RFCommand {
    param(
        [System.IO.Ports.SerialPort]$Port,
        [string]$Command,
        [int]$DelayMs = 800
    )
    # Отправить команду / Send command
    $Port.WriteLine($Command)
    Start-Sleep -Milliseconds $DelayMs
    return $Port.ReadExisting()
}
```

---

## Отчёты об ошибках / Bug Reports

Откройте Issue на GitHub с:
1. Описанием проблемы
2. Шагами для воспроизведения
3. Ожидаемым и фактическим поведением
4. Версией прошивки Bruce и моделью устройства

---

## Лицензия / License

Внося вклад в проект, вы соглашаетесь с условиями [MIT License](LICENSE).  
By contributing, you agree to the terms of the [MIT License](LICENSE).
