# Лабораторна робота № 4

**Тема:** Створення простого додатку на Flutter

**Завдання:** Написати свій перший додаток Flutter

---

## Теоретичні відомості

Flutter — це набір засобів розробки від Google, який дозволяє спеціалістам створювати сучасні кросплатформні мобільні програми для iOS та Android з мінімальними витратами часу. Розробникам достатньо створити єдину кодову базу, яка надалі компілюється окремо на кожній операційній системі без будь-яких програмних доробок. Програми, створені на Flutter, мало чим поступаються нативним у плані продуктивності, при цьому їх розробка обходиться бізнесу значно дешевше. Це надає технології широкі можливості розвитку, завдяки чому вона, незважаючи на відносну молодість, успішно конкурує з React Native. На Flutter було створено багато програмних продуктів великих корпорацій, таких як Google Ads, Alibaba, eBay та Cryptomaniac, що свідчить про спроможність і поширеність технології.

Попри поширене переконання, сам по собі Flutter не є мовою програмування, а для створення програмного забезпечення він використовує Dart. Dart — це мова, що інтерпретується, яка також як і SDK була створена корпорацією Google. Реліз Dart відбувся восени 2011 року, проте суттєва популярність прийшла до неї дещо пізніше — у 2017 році, коли було анонсовано бета-версію Flutter. Вже у 2021 році в Google повідомили про вихід Flutter 2, через що інтерес до Dart піднявся на новий рівень. Сьогодні Dart активно використовується для розробки різних програмних продуктів, у тому числі серверних, десктопних, мобільних і веб-додатків. Відмінна риса мови полягає в тому, що написаний на ній код компілюється в нативний машинний код, що забезпечує продуктивність, порівнянну з нативними застосунками.

### Системні вимоги для розробки на Flutter (Windows)

Для роботи Flutter на Windows потрібне таке встановлене програмне забезпечення:

- Git for Windows версії 2.4 або новішої
- Android Studio 2022.3 (Giraffe) або новішої версії для налагодження та компіляції коду Java або Kotlin для Android. Flutter потребує повної версії Android Studio.

Офіційною документацією Flutter рекомендується використовувати Visual Studio Code як середовище розробки. Після встановлення VS Code необхідно встановити відповідне розширення для розробки на Flutter.

---

## Практична частина

### Опис додатку

У межах виконання лабораторної роботи розроблено мобільний Flutter-додаток для відображення поточної погоди та прогнозу. Додаток отримує дані з локального REST API-сервера та відображає їх у вигляді зручних карток для кожного населеного пункту.

### Структура проекту

Проект побудовано за архітектурним підходом з розподілом відповідальностей на шари:

```
lib/
  main.dart               — точка входу, головний екран застосунку
  models/
    weather_data.dart     — модель даних погоди
  services/
    weather_service.dart  — сервіс для отримання даних з API
  widgets/
    weather_card.dart     — віджет картки погоди
```

### Модель даних (weather_data.dart)

Клас `WeatherData` описує структуру одного запису про погоду та містить поля: тип запису (`type`), назву місця (`location`), температуру (`temperature`), стан погоди (`condition`), дату (`date`) та час (`time`). Передбачено фабричний конструктор `fromJson` для десеріалізації даних із формату JSON, а також допоміжні геттери `isCurrent` та `isForecast` для розрізнення поточної погоди від прогнозу.

```dart
class WeatherData {
  final String type;
  final String location;
  final String temperature;
  final String condition;
  final String date;
  final String time;

  WeatherData({
    required this.type,
    required this.location,
    required this.temperature,
    required this.condition,
    required this.date,
    required this.time,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      type: json['type'] ?? '',
      location: json['location'] ?? '',
      temperature: json['temperature'] ?? '',
      condition: json['condition'] ?? '',
      date: json['date'] ?? '',
      time: json['time'] ?? '',
    );
  }

  bool get isCurrent => type == 'current';
  bool get isForecast => type == 'hourly_forecast';
}
```

### Сервіс отримання даних (weather_service.dart)

Клас `WeatherService` відповідає за мережеву взаємодію з API. Метод `fetchWeather` виконує HTTP GET-запит до ендпоінту `/api/weather`, декодує отриманий JSON-масив у список об'єктів `WeatherData`, після чого групує записи за назвою населеного пункту та сортує їх так, щоб поточна погода завжди відображалась першою. Передбачено підтримку конфігурування URL-адреси сервера через статичну змінну `customApiUrl`.

```dart
class WeatherService {
  static String? customApiUrl;

  static String get apiUrl {
    if (customApiUrl != null) {
      return 'http://$customApiUrl/api/weather';
    }
    return 'http://localhost:3000/api/weather';
  }

  Future<Map<String, List<WeatherData>>> fetchWeather() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        final List<WeatherData> allWeatherData =
            jsonData.map((item) => WeatherData.fromJson(item)).toList();

        Map<String, List<WeatherData>> groupedData = {};
        for (var weather in allWeatherData) {
          if (!groupedData.containsKey(weather.location)) {
            groupedData[weather.location] = [];
          }
          groupedData[weather.location]!.add(weather);
        }

        for (var entry in groupedData.entries) {
          entry.value.sort((a, b) {
            if (a.isCurrent && !b.isCurrent) return -1;
            if (!a.isCurrent && b.isCurrent) return 1;
            return 0;
          });
        }

        return groupedData;
      } else {
        throw Exception('Не вдалося завантажити дані. Статус: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Помилка з\'єднання: $e');
    }
  }
}
```

### Віджет картки погоди (weather_card.dart)

Клас `WeatherCard` є без стану (`StatelessWidget`) та відповідає за візуальне представлення погоди для одного населеного пункту. Картка відображає назву міста, поточну температуру і стан погоди, а також погодинний прогноз у вигляді списку. Для оформлення використовується градієнтний фон з відтінками синього кольору, заокруглені кути та напівпрозорі контейнери для вторинних елементів.

### Головний екран (main.dart)

Точка входу в застосунок визначає клас `WeatherApp` — кореневий `StatelessWidget`, що налаштовує `MaterialApp` з темою на основі синього кольору та режимом Material 3. Головний екран реалізовано через `WeatherHomePage` — `StatefulWidget`, який при ініціалізації автоматично завантажує дані про погоду. Передбачено три стани відображення: завантаження (індикатор прогресу), помилка (повідомлення з кнопкою повтору) та успішне завантаження (прокручуваний список карток). Кнопка оновлення розміщена у вигляді `FloatingActionButton` у нижньому правому куті екрана.

### Запуск додатку

Для запуску застосунку розроблено допоміжний скрипт `run.sh`, що дозволяє обрати цільову платформу: Android, Linux Desktop або веб-браузер (Chrome).

---

## Висновки

У ході виконання лабораторної роботи було отримано практичні навички розробки кросплатформних мобільних застосунків за допомогою фреймворку Flutter та мови програмування Dart. Розроблено повноцінний Flutter-додаток для відображення погоди, що демонструє ключові концепції фреймворку: використання `StatefulWidget` та `StatelessWidget`, побудову адаптивного інтерфейсу за допомогою Material Design 3, асинхронне отримання даних з REST API, групування та сортування даних, обробку різних станів завантаження. Застосовано архітектурний підхід з розподілом коду на шари моделей, сервісів та віджетів, що забезпечує зручну підтримку та масштабування проекту.
