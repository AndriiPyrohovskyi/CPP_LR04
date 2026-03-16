#!/bin/bash

# Скрипт для швидкого запуску Flutter застосунку

export PATH="$PATH:$HOME/Projects/flutter/bin"

echo "Доступні пристрої:"
flutter devices

echo ""
echo "Виберіть платформу для запуску:"
echo "1) Android"
echo "2) Linux Desktop"
echo "3) Web (Chrome)"
read -p "Ваш вибір (1-3): " choice

case $choice in
    1)
        echo "Запуск на Android..."
        flutter run -d android
        ;;
    2)
        echo "Запуск на Linux Desktop..."
        flutter run -d linux
        ;;
    3)
        echo "Запуск у веб-браузері..."
        flutter run -d chrome
        ;;
    *)
        echo "Невірний вибір!"
        exit 1
        ;;
esac
