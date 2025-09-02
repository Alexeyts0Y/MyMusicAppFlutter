# demo

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

Пакеты для поиска аудиофайлов:
- file_picker
- path_provider

Пакеты для аудиоплеера:
    Основные пакеты:
    - just_audio (воспроизведение)
    - audio_service (фоновый режим и управление)

    Реализовать:
    - Перемотка (через seek)
    - Переключение треков
    - Shuffle(Перемешивание)/repeat режимы

Экран библиотеки (features/library):
    - ListView.builder для отображения треков

Экран плеера:
    - Ползунок прогресса
    - кнопки управления

Дополнительно:
    - Для хранения метаданных (избранное, плейлисты) использовать hive или sqflite
    - Для красивого UI: flutter_slidable (свайпы), liquid_progress_indicator (анимации)