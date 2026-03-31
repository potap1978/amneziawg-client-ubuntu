📝 Описание
AmneziaWG Client Installer — автоматический скрипт установки AmneziaWG (форка WireGuard с обфускацией) на Ubuntu/Debian.

Что делает:
Устанавливает все зависимости (автоматически пропускает openresolv при ошибке)

Собирает и устанавливает amneziawg-tools и amneziawg-go

Создаёт директорию /etc/amnezia/amneziawg/

Открывает mcedit для редактирования конфигурации awg0.conf

Запускает VPN и выводит статус подключения

## 🚀 Быстрая установка

```bash
bash <(curl -sL https://raw.githubusercontent.com/potap1978/amneziawg-client-ubuntu/main/amneziawg-client-ubuntu.sh)
