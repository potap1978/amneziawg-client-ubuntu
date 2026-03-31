#!/bin/bash

# Цвета для вывода
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Начало установки AmneziaWG...${NC}"

# Функция для проверки успешности выполнения команды
check_success() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ $1${NC}"
    else
        echo -e "${RED}✗ Ошибка: $1${NC}"
        exit 1
    fi
}

# Установка зависимостей с обработкой ошибки openresolv
echo -e "${YELLOW}Установка зависимостей...${NC}"
if ! apt install -y git build-essential ncurses-dev xz-utils libssl-dev bc flex libelf-dev bison make mokutil dkms qrencode iptables 2>/dev/null; then
    echo -e "${YELLOW}Повторная попытка без openresolv...${NC}"
    apt install -y git build-essential ncurses-dev xz-utils libssl-dev bc flex libelf-dev bison make mokutil dkms qrencode iptables
fi
check_success "Установка зависимостей"

# Установка amneziawg-tools
echo -e "${YELLOW}Установка amneziawg-tools...${NC}"
cd /tmp
wget -q https://github.com/amnezia-vpn/amneziawg-tools/archive/refs/tags/v1.0.20260223.tar.gz
check_success "Загрузка amneziawg-tools"

tar xvfz v1.0.20260223.tar.gz > /dev/null 2>&1
cd amneziawg-tools-1.0.20260223/src
make > /dev/null 2>&1
make install > /dev/null 2>&1
check_success "Установка amneziawg-tools"

# Установка Go
echo -e "${YELLOW}Установка Go...${NC}"
cd /tmp
if [ ! -f "/usr/local/bin/go" ]; then
    wget -q https://go.dev/dl/go1.22.3.linux-amd64.tar.gz
    check_success "Загрузка Go"
    
    tar xvfz go1.22.3.linux-amd64.tar.gz > /dev/null 2>&1
    mv go /opt/go1.22.3
    ln -s /opt/go1.22.3/bin/go /usr/local/bin/go
    check_success "Установка Go"
else
    echo -e "${GREEN}✓ Go уже установлен${NC}"
fi

# Установка amneziawg-go
echo -e "${YELLOW}Установка amneziawg-go...${NC}"
cd /tmp
wget -q https://github.com/amnezia-vpn/amneziawg-go/archive/refs/tags/v0.2.16.tar.gz
check_success "Загрузка amneziawg-go"

tar xvfz v0.2.16.tar.gz > /dev/null 2>&1
cd amneziawg-go-0.2.16
make > /dev/null 2>&1
cp amneziawg-go /usr/local/bin
check_success "Установка amneziawg-go"

# Создание директории для конфигов
mkdir -p /etc/amnezia/amneziawg

# Открытие файла для редактирования
echo -e "${YELLOW}Открываю файл конфигурации для редактирования...${NC}"
echo -e "${YELLOW}Вставьте конфигурацию клиента AmneziaWG и сохраните файл (F2 или Ctrl+S)${NC}"
sleep 2

mcedit /etc/amnezia/amneziawg/awg0.conf

# Проверка, был ли файл сохранен (не пустой)
if [ ! -s /etc/amnezia/amneziawg/awg0.conf ]; then
    echo -e "${RED}Файл конфигурации пуст! Пожалуйста, добавьте конфигурацию.${NC}"
    exit 1
fi

echo -e "${YELLOW}Запуск VPN...${NC}"
# Запуск VPN
awg-quick up awg0 2>&1

# Проверка статуса VPN
if ip link show awg0 > /dev/null 2>&1; then
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}✓ VPN успешно запущен!${NC}"
    echo -e "${GREEN}Интерфейс awg0 активен${NC}"
    
    # Показываем IP адрес интерфейса если есть
    IP_ADDR=$(ip addr show awg0 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
    if [ ! -z "$IP_ADDR" ]; then
        echo -e "${GREEN}IP адрес: $IP_ADDR${NC}"
    fi
    
    echo -e "${GREEN}========================================${NC}"
else
    echo -e "${RED}========================================${NC}"
    echo -e "${RED}✗ VPN не запущен! Проверьте конфигурацию.${NC}"
    echo -e "${RED}Для просмотра ошибок выполните: awg-quick up awg0${NC}"
    echo -e "${RED}========================================${NC}"
fi

echo -e "${YELLOW}Установка завершена${NC}"
