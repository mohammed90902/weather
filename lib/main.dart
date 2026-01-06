  import 'dart:convert';
  import 'package:flutter/material.dart';
  import 'package:http/http.dart' as http;
  import 'package:intl/intl.dart';
  import 'package:provider/provider.dart';
  import 'package:shared_preferences/shared_preferences.dart';

  void main() async {
    WidgetsFlutterBinding.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
              create: (_) => AppSettingsController(prefs)..load()),
          ChangeNotifierProvider(
            create: (_) =>
                WeatherController(prefs, WeatherRepository(OpenMeteoWeatherApi()))
                  ..bootstrap(),
          ),
        ],
        child: const WeatherUniverseApp(),
      ),
    );
  }

  /// ------------------------------
  /// APP ROOT (StatelessWidget ✅)
  /// ------------------------------
  class WeatherUniverseApp extends StatelessWidget {
    const WeatherUniverseApp({super.key});

    @override
    Widget build(BuildContext context) {
      final settings = context.watch<AppSettingsController>();

      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Weather Universe',
        themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),

        /// ✅ Start at Splash Screen
        initialRoute: Routes.splash,
        onGenerateRoute: (settingsRoute) {
          final name = settingsRoute.name ?? Routes.splash;

          if (name == Routes.splash) {
            return MaterialPageRoute(builder: (_) => const SplashScreen());
          }

          if (name == Routes.shell) {
            return MaterialPageRoute(builder: (_) => const ShellScreen());
          }

          if (name == Routes.cityDetails) {
            final args = settingsRoute.arguments as CityDetailsArgs;
            return MaterialPageRoute(
                builder: (_) => CityDetailsScreen(args: args));
          }

          if (name == Routes.forecastDetails) {
            final args = settingsRoute.arguments as ForecastDetailsArgs;
            return MaterialPageRoute(
                builder: (_) => ForecastDetailsScreen(args: args));
          }

          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(child: Text('Route not found')),
            ),
          );
        },
      );
    }

    ThemeData _theme(Brightness b) {
      final base = ThemeData(
        useMaterial3: true,
        brightness: b,
        colorSchemeSeed: const Color(0xFF6AA8FF),
      );

      return base.copyWith(
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        // cardTheme: CardTheme(
        //   elevation: 0,
        //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        // ),
      );
    }
  }

  /// =====================
  /// ROUTES
  /// =====================
  class Routes {
    static const splash = '/splash';
    static const shell = '/';
    static const cityDetails = '/city-details';
    static const forecastDetails = '/forecast-details';
  }

  /// =======================================================
  /// ✅ SPLASH SCREEN (StatefulWidget)
  /// - Animated logo + progress
  /// - Auto navigate after 2 seconds
  /// =======================================================
  class SplashScreen extends StatefulWidget {
    const SplashScreen({super.key});

    @override
    State<SplashScreen> createState() => _SplashScreenState();
  }

  class _SplashScreenState extends State<SplashScreen>
      with SingleTickerProviderStateMixin {
    late final AnimationController _c;
    late final Animation<double> _scale;
    late final Animation<double> _fade;

    @override
    void initState() {
      super.initState();

      _c = AnimationController(
          vsync: this, duration: const Duration(milliseconds: 900));
      _scale = CurvedAnimation(parent: _c, curve: Curves.easeOutBack);
      _fade = CurvedAnimation(parent: _c, curve: Curves.easeIn);

      _c.forward();

      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, Routes.shell);
      });
    }

    @override
    void dispose() {
      _c.dispose();
      super.dispose();
    }

    @override
    Widget build(BuildContext context) {
      final scheme = Theme.of(context).colorScheme;

      return Scaffold(
        body: Stack(
          children: [
            // Background
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    scheme.primary.withOpacity(.20),
                    scheme.surface,
                    scheme.tertiary.withOpacity(.14),
                  ],
                ),
              ),
            ),

            // Decorative circles
            Align(
              alignment: Alignment.topRight,
              child: Container(
                width: 220,
                height: 220,
                margin: const EdgeInsets.only(top: 40, right: 16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withOpacity(.12),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                width: 260,
                height: 260,
                margin: const EdgeInsets.only(bottom: 40, left: 16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.tertiary.withOpacity(.12),
                ),
              ),
            ),

            // Center content
            Center(
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: scheme.surface.withOpacity(.72),
                      border: Border.all(
                          color: scheme.outlineVariant.withOpacity(.45)),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 24,
                          offset: const Offset(0, 14),
                          color: Colors.black.withOpacity(
                              Theme.of(context).brightness == Brightness.dark
                                  ? .22
                                  : .10),
                        )
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.cloud, size: 54, color: scheme.primary),
                        const SizedBox(height: 10),
                        Text(
                          'Weather Universe',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Welcome',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 16),
                        const SizedBox(
                            width: 160, child: LinearProgressIndicator()),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  /// =====================
  /// MODELS
  /// =====================
  class City {
    const City({
      required this.name,
      required this.latitude,
      required this.longitude,
      this.country,
      this.admin1,
    });

    final String name;
    final double latitude;
    final double longitude;
    final String? country;
    final String? admin1;

    String get display {
      final parts = <String>[name];
      if ((admin1 ?? '').trim().isNotEmpty) parts.add(admin1!.trim());
      if ((country ?? '').trim().isNotEmpty) parts.add(country!.trim());
      return parts.join(', ');
    }

    Map<String, dynamic> toJson() => {
          'name': name,
          'latitude': latitude,
          'longitude': longitude,
          'country': country,
          'admin1': admin1,
        };

    factory City.fromJson(Map<String, dynamic> j) => City(
          name: j['name'],
          latitude: (j['latitude'] as num).toDouble(),
          longitude: (j['longitude'] as num).toDouble(),
          country: j['country'],
          admin1: j['admin1'],
        );

    factory City.fromOpenMeteo(Map<String, dynamic> j) => City(
          name: j['name'] ?? 'Unknown',
          latitude: (j['latitude'] as num).toDouble(),
          longitude: (j['longitude'] as num).toDouble(),
          country: j['country'],
          admin1: j['admin1'],
        );
  }

  class WeatherBundle {
    const WeatherBundle({
      required this.city,
      required this.updatedAt,
      required this.current,
      required this.hourly,
      required this.daily,
    });

    final City city;
    final DateTime updatedAt;
    final CurrentWeather current;
    final List<HourlyWeather> hourly;
    final List<DailyWeather> daily;

    String get updatedLabel => DateFormat('EEE, MMM d · HH:mm').format(updatedAt);

    Map<String, dynamic> toJson() => {
          'city': city.toJson(),
          'updatedAt': updatedAt.toIso8601String(),
          'current': current.toJson(),
          'hourly': hourly.map((e) => e.toJson()).toList(),
          'daily': daily.map((e) => e.toJson()).toList(),
        };

    factory WeatherBundle.fromJson(Map<String, dynamic> j) => WeatherBundle(
          city: City.fromJson(j['city']),
          updatedAt: DateTime.parse(j['updatedAt']),
          current: CurrentWeather.fromJson(j['current']),
          hourly: (j['hourly'] as List)
              .map((e) => HourlyWeather.fromJson(e))
              .toList(),
          daily:
              (j['daily'] as List).map((e) => DailyWeather.fromJson(e)).toList(),
        );
  }

  class CurrentWeather {
    const CurrentWeather({
      required this.temperature,
      required this.apparentTemperature,
      required this.humidity,
      required this.windSpeed,
      required this.weatherCode,
      required this.isDay,
    });

    final double temperature;
    final double apparentTemperature;
    final double humidity;
    final double windSpeed;
    final int weatherCode;
    final bool isDay;

    Map<String, dynamic> toJson() => {
          'temperature': temperature,
          'apparentTemperature': apparentTemperature,
          'humidity': humidity,
          'windSpeed': windSpeed,
          'weatherCode': weatherCode,
          'isDay': isDay,
        };

    factory CurrentWeather.fromJson(Map<String, dynamic> j) => CurrentWeather(
          temperature: (j['temperature'] as num).toDouble(),
          apparentTemperature: (j['apparentTemperature'] as num).toDouble(),
          humidity: (j['humidity'] as num).toDouble(),
          windSpeed: (j['windSpeed'] as num).toDouble(),
          weatherCode: (j['weatherCode'] as num).toInt(),
          isDay: j['isDay'] as bool,
        );
  }

  class HourlyWeather {
    const HourlyWeather({
      required this.time,
      required this.temperature,
      required this.weatherCode,
    });

    final DateTime time;
    final double temperature;
    final int weatherCode;

    String get hourLabel => DateFormat('HH:mm').format(time);

    Map<String, dynamic> toJson() => {
          'time': time.toIso8601String(),
          'temperature': temperature,
          'weatherCode': weatherCode,
        };

    factory HourlyWeather.fromJson(Map<String, dynamic> j) => HourlyWeather(
          time: DateTime.parse(j['time']),
          temperature: (j['temperature'] as num).toDouble(),
          weatherCode: (j['weatherCode'] as num).toInt(),
        );
  }

  class DailyWeather {
    const DailyWeather({
      required this.date,
      required this.min,
      required this.max,
      required this.weatherCode,
    });

    final DateTime date;
    final double min;
    final double max;
    final int weatherCode;

    String get dayLabel => DateFormat('EEE').format(date);

    Map<String, dynamic> toJson() => {
          'date': date.toIso8601String(),
          'min': min,
          'max': max,
          'weatherCode': weatherCode,
        };

    factory DailyWeather.fromJson(Map<String, dynamic> j) => DailyWeather(
          date: DateTime.parse(j['date']),
          min: (j['min'] as num).toDouble(),
          max: (j['max'] as num).toDouble(),
          weatherCode: (j['weatherCode'] as num).toInt(),
        );
  }

  /// =================================
  /// DATA LAYER (Repository + API)
  /// =================================
  abstract class WeatherApi {
    Future<List<City>> searchCities(String query);
    Future<WeatherBundle> getWeather(
        {required String cityName, required bool metric});
  }

  class OpenMeteoWeatherApi implements WeatherApi {
    OpenMeteoWeatherApi({http.Client? client})
        : _client = client ?? http.Client();
    final http.Client _client;

    @override
    Future<List<City>> searchCities(String query) async {
      final uri = Uri.parse(
        'https://geocoding-api.open-meteo.com/v1/search?name=${Uri.encodeComponent(query)}&count=8&language=en&format=json',
      );
      final r = await _client.get(uri);
      if (r.statusCode < 200 || r.statusCode >= 300) {
        throw Exception('City search failed (${r.statusCode})');
      }
      final data = jsonDecode(r.body) as Map<String, dynamic>;
      final results = (data['results'] as List?) ?? const [];
      return results
          .map((e) => City.fromOpenMeteo(e as Map<String, dynamic>))
          .toList(growable: false);
    }

    @override
    Future<WeatherBundle> getWeather(
        {required String cityName, required bool metric}) async {
      final cities = await searchCities(cityName);
      if (cities.isEmpty) throw Exception('City not found');
      final city = cities.first;

      final tempUnit = metric ? 'celsius' : 'fahrenheit';
      final windUnit = metric ? 'kmh' : 'mph';

      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=${city.latitude}'
        '&longitude=${city.longitude}'
        '&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m'
        '&hourly=temperature_2m,weather_code'
        '&daily=weather_code,temperature_2m_max,temperature_2m_min'
        '&timezone=auto'
        '&temperature_unit=$tempUnit'
        '&wind_speed_unit=$windUnit',
      );

      final r = await _client.get(uri);
      if (r.statusCode < 200 || r.statusCode >= 300) {
        throw Exception('Weather fetch failed (${r.statusCode})');
      }
      final json = jsonDecode(r.body) as Map<String, dynamic>;
      return _parse(city, json);
    }

    WeatherBundle _parse(City city, Map<String, dynamic> json) {
      final current = json['current'] as Map<String, dynamic>;

      final currentWeather = CurrentWeather(
        temperature: (current['temperature_2m'] as num).toDouble(),
        apparentTemperature: (current['apparent_temperature'] as num).toDouble(),
        humidity: (current['relative_humidity_2m'] as num).toDouble(),
        windSpeed: (current['wind_speed_10m'] as num).toDouble(),
        weatherCode: (current['weather_code'] as num).toInt(),
        isDay: (current['is_day'] as num).toInt() == 1,
      );

      final hourly = json['hourly'] as Map<String, dynamic>;
      final hourlyTimes = (hourly['time'] as List).cast<String>();
      final hourlyTemps = (hourly['temperature_2m'] as List).cast<num>();
      final hourlyCodes = (hourly['weather_code'] as List).cast<num>();
      final hourlyList = <HourlyWeather>[];
      for (int i = 0; i < hourlyTimes.length && i < 24; i++) {
        hourlyList.add(
          HourlyWeather(
            time: DateTime.parse(hourlyTimes[i]),
            temperature: hourlyTemps[i].toDouble(),
            weatherCode: hourlyCodes[i].toInt(),
          ),
        );
      }

      final daily = json['daily'] as Map<String, dynamic>;
      final dailyTimes = (daily['time'] as List).cast<String>();
      final dailyMax = (daily['temperature_2m_max'] as List).cast<num>();
      final dailyMin = (daily['temperature_2m_min'] as List).cast<num>();
      final dailyCodes = (daily['weather_code'] as List).cast<num>();
      final dailyList = <DailyWeather>[];
      for (int i = 0; i < dailyTimes.length && i < 7; i++) {
        dailyList.add(
          DailyWeather(
            date: DateTime.parse(dailyTimes[i]),
            min: dailyMin[i].toDouble(),
            max: dailyMax[i].toDouble(),
            weatherCode: dailyCodes[i].toInt(),
          ),
        );
      }

      return WeatherBundle(
        city: city,
        updatedAt: DateTime.now(),
        current: currentWeather,
        hourly: hourlyList,
        daily: dailyList,
      );
    }
  }

  class WeatherRepository {
    WeatherRepository(this.api);
    final WeatherApi api;

    Future<List<City>> searchCities(String q) => api.searchCities(q);
    Future<WeatherBundle> fetchWeather(String cityName, bool metric) =>
        api.getWeather(cityName: cityName, metric: metric);
  }

  /// =================================
  /// CONTROLLERS
  /// =================================
  class AppSettingsController extends ChangeNotifier {
    AppSettingsController(this._prefs);

    final SharedPreferences _prefs;

    bool darkMode = true;
    bool metric = true;

    static const _kDarkMode = 'settings.darkMode';
    static const _kMetric = 'settings.metric';

    void load() {
      darkMode = _prefs.getBool(_kDarkMode) ?? true;
      metric = _prefs.getBool(_kMetric) ?? true;
      notifyListeners();
    }

    Future<void> setDarkMode(bool v) async {
      darkMode = v;
      await _prefs.setBool(_kDarkMode, v);
      notifyListeners();
    }

    Future<void> setMetric(bool v) async {
      metric = v;
      await _prefs.setBool(_kMetric, v);
      notifyListeners();
    }
  }

  class WeatherController extends ChangeNotifier {
    WeatherController(this._prefs, this._repo);

    final SharedPreferences _prefs;
    final WeatherRepository _repo;

    bool loading = false;
    String? error;

    WeatherBundle? currentBundle;
    String currentCity = 'Sulaymaniyah';

    List<String> savedCities = [];

    static const _kSaved = 'savedCities';
    static const _kCurrent = 'currentCity';

    Future<void> bootstrap() async {
      savedCities = _prefs.getStringList(_kSaved) ?? [];
      currentCity = _prefs.getString(_kCurrent) ?? 'Sulaymaniyah';
      notifyListeners();
      await refresh();
    }

    Future<void> refresh() async {
      final s = AppSettingsController(_prefs)..load();
      await loadCity(currentCity, metric: s.metric);
    }

    Future<void> loadCity(String cityName, {required bool metric}) async {
      loading = true;
      error = null;
      notifyListeners();

      try {
        final bundle = await _repo.fetchWeather(cityName, metric);
        currentBundle = bundle;
        currentCity = bundle.city.name;
        await _prefs.setString(_kCurrent, currentCity);
      } catch (e) {
        error = e.toString();
      } finally {
        loading = false;
        notifyListeners();
      }
    }

    Future<void> toggleSaved(String cityName) async {
      if (savedCities.contains(cityName)) {
        savedCities.remove(cityName);
      } else {
        savedCities.add(cityName);
      }
      await _prefs.setStringList(_kSaved, savedCities);
      notifyListeners();
    }

    bool isSaved(String cityName) => savedCities.contains(cityName);

    Future<List<City>> searchCities(String query) => _repo.searchCities(query);
  }

  /// =====================
  /// UI
  /// =====================
  class ShellScreen extends StatefulWidget {
    const ShellScreen({super.key});

    @override
    State<ShellScreen> createState() => _ShellScreenState();
  }

  class _ShellScreenState extends State<ShellScreen> {
    int index = 0;

    @override
    Widget build(BuildContext context) {
      final wc = context.watch<WeatherController>();
      final settings = context.watch<AppSettingsController>();

      final pages = [
        TodayScreen(onOpenSearch: () => _openSearchSheet(context)),
        const ForecastScreen(),
        const SavedScreen(),
        const SettingsScreen(),
      ];

      return Scaffold(
        drawer: AppDrawer(
          onGo: (targetIndex) {
            Navigator.pop(context);
            setState(() => index = targetIndex);
          },
        ),
        appBar: AppBar(
          title: Text('Weather Universe • ${wc.currentCity}'),
          actions: [
            IconButton(
              tooltip: 'Refresh',
              icon: const Icon(Icons.refresh),
              onPressed: wc.loading ? null : () => wc.refresh(),
            ),
            IconButton(
              tooltip: settings.darkMode ? 'Light mode' : 'Dark mode',
              icon: Icon(settings.darkMode ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => settings.setDarkMode(!settings.darkMode),
            ),
          ],
        ),
        body: Stack(
          children: [
            const AppBackground(),
            SafeArea(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: pages[index],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          icon: const Icon(Icons.search),
          label: const Text('Search'),
          onPressed: () => _openSearchSheet(context),
        ),
        persistentFooterButtons: [
          TextButton.icon(
            onPressed: () => setState(() => index = 3),
            icon: const Icon(Icons.settings),
            label: const Text('Settings'),
          ),
          TextButton.icon(
            onPressed: wc.currentBundle == null
                ? null
                : () {
                    Navigator.pushNamed(
                      context,
                      Routes.cityDetails,
                      arguments: CityDetailsArgs(
                          bundle: wc.currentBundle!, metric: settings.metric),
                    );
                  },
            icon: const Icon(Icons.info_outline),
            label: const Text('Details'),
          ),
        ],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: index,
          onTap: (i) => setState(() => index = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.today), label: 'Today'),
            BottomNavigationBarItem(
                icon: Icon(Icons.view_week), label: 'Forecast'),
            BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Saved'),
            BottomNavigationBarItem(icon: Icon(Icons.tune), label: 'Settings'),
          ],
        ),
      );
    }

    void _openSearchSheet(BuildContext context) {
      showModalBottomSheet(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (_) => const SearchCitySheet(),
      );
    }
  }

  class TodayScreen extends StatelessWidget {
    const TodayScreen({super.key, required this.onOpenSearch});
    final VoidCallback onOpenSearch;

    @override
    Widget build(BuildContext context) {
      final wc = context.watch<WeatherController>();
      final settings = context.watch<AppSettingsController>();

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Today',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'Search city',
                icon: const Icon(Icons.search),
                onPressed: onOpenSearch,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (wc.loading) ...[
            const GlassCard(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Row(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(width: 12),
                    Expanded(child: Text('Loading weather...')),
                  ],
                ),
              ),
            )
          ] else if (wc.error != null) ...[
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.error_outline),
                        SizedBox(width: 10),
                        Text('Something went wrong'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(wc.error!),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: () => wc.refresh(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
          ] else if (wc.currentBundle != null) ...[
            _CurrentCard(bundle: wc.currentBundle!, metric: settings.metric),
            const SizedBox(height: 14),
            _HourlyStrip(bundle: wc.currentBundle!, metric: settings.metric),
            const SizedBox(height: 14),
            _QuickActionsRow(bundle: wc.currentBundle!, metric: settings.metric),
          ],
        ],
      );
    }
  }

  class _CurrentCard extends StatelessWidget {
    const _CurrentCard({required this.bundle, required this.metric});
    final WeatherBundle bundle;
    final bool metric;

    @override
    Widget build(BuildContext context) {
      final unit = metric ? '°C' : '°F';
      final windUnit = metric ? 'km/h' : 'mph';

      return GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                bundle.city.display,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text('Updated: ${bundle.updatedLabel}'),
              const SizedBox(height: 16),
              Row(
                children: [
                  WeatherIcon(
                      code: bundle.current.weatherCode,
                      isDay: bundle.current.isDay,
                      size: 44),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '${bundle.current.temperature.toStringAsFixed(0)}$unit',
                      style: Theme.of(context)
                          .textTheme
                          .displaySmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                          'Feels like ${bundle.current.apparentTemperature.toStringAsFixed(0)}$unit'),
                      Text(
                          'Humidity ${bundle.current.humidity.toStringAsFixed(0)}%'),
                      Text(
                          'Wind ${bundle.current.windSpeed.toStringAsFixed(0)} $windUnit'),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
  }

  class _HourlyStrip extends StatelessWidget {
    const _HourlyStrip({required this.bundle, required this.metric});
    final WeatherBundle bundle;
    final bool metric;

    @override
    Widget build(BuildContext context) {
      final unit = metric ? '°C' : '°F';

      return GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Next 24 hours',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              SizedBox(
                height: 104,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: bundle.hourly.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final h = bundle.hourly[i];
                    return Container(
                      width: 92,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: Theme.of(context)
                            .colorScheme
                            .surface
                            .withOpacity(.55),
                        border: Border.all(
                            color: Theme.of(context)
                                .colorScheme
                                .outlineVariant
                                .withOpacity(.45)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(h.hourLabel,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          WeatherIcon(code: h.weatherCode, isDay: true, size: 24),
                          const SizedBox(height: 6),
                          Text('${h.temperature.toStringAsFixed(0)}$unit'),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  class _QuickActionsRow extends StatelessWidget {
    const _QuickActionsRow({required this.bundle, required this.metric});
    final WeatherBundle bundle;
    final bool metric;

    @override
    Widget build(BuildContext context) {
      return Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              icon: const Icon(Icons.view_week),
              label: const Text('7-day'),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  Routes.forecastDetails,
                  arguments: ForecastDetailsArgs(bundle: bundle, metric: metric),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.info_outline),
              label: const Text('Details'),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  Routes.cityDetails,
                  arguments: CityDetailsArgs(bundle: bundle, metric: metric),
                );
              },
            ),
          ),
        ],
      );
    }
  }
/// =====================
/// FORECAST SCREEN
/// =====================
class ForecastScreen extends StatelessWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wc = context.watch<WeatherController>();
    final settings = context.watch<AppSettingsController>();

    if (wc.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (wc.error != null) {
      return Center(
        child: Text(
          'Error: ${wc.error}',
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (wc.currentBundle == null) {
      return const Center(child: Text('No forecast available'));
    }

    final bundle = wc.currentBundle!;
    final unit = settings.metric ? '°C' : '°F';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
      children: [
        Text(
          '7-Day Forecast',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),

        // Better looking forecast cards
        ...bundle.daily.map((day) {
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Weather icon
                  WeatherIcon(
                    code: day.weatherCode,
                    isDay: true,
                    size: 36,
                  ),
                  const SizedBox(width: 14),

                  // Day label
                  Expanded(
                    child: Text(
                      day.dayLabel,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),

                  // Min/Max temperatures
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Max: ${day.max.toStringAsFixed(0)}$unit',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Min: ${day.min.toStringAsFixed(0)}$unit',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }
}

  class SavedScreen extends StatefulWidget {
    const SavedScreen({super.key});

    @override
    State<SavedScreen> createState() => _SavedScreenState();
  }

  class _SavedScreenState extends State<SavedScreen> {
    String filter = '';

    @override
    Widget build(BuildContext context) {
      final wc = context.watch<WeatherController>();
      final settings = context.watch<AppSettingsController>();

      final filtered = wc.savedCities
          .where((c) => c.toLowerCase().contains(filter.trim().toLowerCase()))
          .toList(growable: false);

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
        children: [
          Text('Saved Cities',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Filter saved cities...',
              prefixIcon: Icon(Icons.filter_list),
            ),
            onChanged: (v) => setState(() => filter = v),
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            const GlassCard(
              child: Padding(
                padding: EdgeInsets.all(18),
                child:
                    Text('No saved cities yet. Tap ⭐ in Details to save a city.'),
              ),
            )
          else
            ...filtered.map(
              (city) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  child: ListTile(
                    leading: const Icon(Icons.location_city),
                    title: Text(city),
                    subtitle: const Text('Tap to load weather'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => wc.toggleSaved(city),
                    ),
                    onTap: () async {
                      await wc.loadCity(city, metric: settings.metric);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text('Loaded $city')));
                    },
                  ),
                ),
              ),
            ),
        ],
      );
    }
  }

  class SettingsScreen extends StatelessWidget {
    const SettingsScreen({super.key});

    @override
    Widget build(BuildContext context) {
      final settings = context.watch<AppSettingsController>();
      final wc = context.watch<WeatherController>();

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
        children: [
          Text('Settings',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          GlassCard(
            child: SwitchListTile(
              title: const Text('Dark Mode'),
              value: settings.darkMode,
              onChanged: (v) => settings.setDarkMode(v),
              secondary: const Icon(Icons.dark_mode),
            ),
          ),
          const SizedBox(height: 10),
          GlassCard(
            child: SwitchListTile(
              title: const Text('Metric Units'),
              subtitle: const Text('°C & km/h vs °F & mph'),
              value: settings.metric,
              onChanged: (v) async {
                await settings.setMetric(v);
                await wc.loadCity(wc.currentCity, metric: settings.metric);
              },
              secondary: const Icon(Icons.straighten),
            ),
          ),
        ],
      );
    }
  }

  /// =====================
  /// DETAILS SCREENS
  /// =====================
  class CityDetailsArgs {
    CityDetailsArgs({required this.bundle, required this.metric});
    final WeatherBundle bundle;
    final bool metric;
  }

  class CityDetailsScreen extends StatelessWidget {
    const CityDetailsScreen({super.key, required this.args});
    final CityDetailsArgs args;

    @override
    Widget build(BuildContext context) {
      final wc = context.watch<WeatherController>();
      final b = args.bundle;
      final unit = args.metric ? '°C' : '°F';

      return Scaffold(
        appBar: AppBar(title: Text('Details • ${b.city.name}')),
        body: Stack(
          children: [
            const AppBackground(),
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                GlassCard(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.city.display,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 6),
                        Text('Updated: ${b.updatedLabel}'),
                        const Divider(height: 24),
                        Row(
                          children: [
                            Expanded(
                                child: _kv('Temperature',
                                    '${b.current.temperature.toStringAsFixed(0)}$unit')),
                            Expanded(
                                child: _kv('Feels like',
                                    '${b.current.apparentTemperature.toStringAsFixed(0)}$unit')),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                                child: _kv('Humidity',
                                    '${b.current.humidity.toStringAsFixed(0)}%')),
                            Expanded(
                                child: _kv(
                                    'Weather code', '${b.current.weatherCode}')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                GlassCard(
                  child: ListTile(
                    leading: Icon(
                        wc.isSaved(b.city.name) ? Icons.star : Icons.star_border),
                    title: Text(
                        wc.isSaved(b.city.name) ? 'Saved' : 'Save this city'),
                    subtitle: const Text('Tap to toggle'),
                    onTap: () => wc.toggleSaved(b.city.name),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    Widget _kv(String k, String v) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(v),
        ],
      );
    }
  }

  class ForecastDetailsArgs {
    ForecastDetailsArgs(
        {required this.bundle, required this.metric, this.focusIndex = 0});
    final WeatherBundle bundle;
    final bool metric;
    final int focusIndex;
  }

  class ForecastDetailsScreen extends StatelessWidget {
    const ForecastDetailsScreen({super.key, required this.args});
    final ForecastDetailsArgs args;

    @override
    Widget build(BuildContext context) {
      final b = args.bundle;
      final unit = args.metric ? '°C' : '°F';

      return Scaffold(
        appBar: AppBar(title: Text('7-Day Forecast • ${b.city.name}')),
        body: Stack(
          children: [
            const AppBackground(),
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                GlassCard(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Daily forecast',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 10),
                        ...List.generate(b.daily.length, (i) {
                          final d = b.daily[i];
                          final focused = i == args.focusIndex;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: focused
                                    ? Theme.of(context)
                                        .colorScheme
                                        .primary
                                        .withOpacity(.18)
                                    : Theme.of(context)
                                        .colorScheme
                                        .surface
                                        .withOpacity(.6),
                                border: Border.all(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .outlineVariant
                                        .withOpacity(.45)),
                              ),
                              child: Row(
                                children: [
                                  WeatherIcon(
                                      code: d.weatherCode, isDay: true, size: 28),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(d.dayLabel,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800)),
                                  ),
                                  Text('Min ${d.min.toStringAsFixed(0)}$unit'),
                                  const SizedBox(width: 10),
                                  Text('Max ${d.max.toStringAsFixed(0)}$unit'),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
  }

  /// =====================
  /// DRAWER
  /// =====================
  class AppDrawer extends StatelessWidget {
    const AppDrawer({super.key, required this.onGo});
    final void Function(int index) onGo;

    @override
    Widget build(BuildContext context) {
      return Drawer(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              const ListTile(
                leading: Icon(Icons.cloud),
                title: Text('Weather Universe',
                    style: TextStyle(fontWeight: FontWeight.w900)),
              ),
              const Divider(),
              ListTile(
                  leading: const Icon(Icons.today),
                  title: const Text('Today'),
                  onTap: () => onGo(0)),
              ListTile(
                  leading: const Icon(Icons.view_week),
                  title: const Text('Forecast'),
                  onTap: () => onGo(1)),
              ListTile(
                  leading: const Icon(Icons.bookmark),
                  title: const Text('Saved'),
                  onTap: () => onGo(2)),
              ListTile(
                  leading: const Icon(Icons.settings),
                  title: const Text('Settings'),
                  onTap: () => onGo(3)),
            ],
          ),
        ),
      );
    }
  }

  /// =====================
  /// SEARCH SHEET
  /// =====================
  class SearchCitySheet extends StatefulWidget {
    const SearchCitySheet({super.key});

    @override
    State<SearchCitySheet> createState() => _SearchCitySheetState();
  }

  class _SearchCitySheetState extends State<SearchCitySheet> {
    final controller = TextEditingController();
    List<City> results = [];
    bool loading = false;
    String? error;

    @override
    void dispose() {
      controller.dispose();
      super.dispose();
    }

    @override
    Widget build(BuildContext context) {
      final wc = context.watch<WeatherController>();
      final settings = context.watch<AppSettingsController>();

      return Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 14,
          bottom: MediaQuery.of(context).viewInsets.bottom + 18,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 5,
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Search City',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ),
                IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Type city name...',
                prefixIcon: Icon(Icons.location_searching),
              ),
              onSubmitted: (_) => _search(wc),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.search),
                    label: const Text('Search'),
                    onPressed: loading ? null : () => _search(wc),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.my_location),
                    label: const Text('Use current'),
                    onPressed: loading
                        ? null
                        : () async {
                            await wc.loadCity(wc.currentCity,
                                metric: settings.metric);
                            if (!mounted) return;
                            Navigator.pop(context);
                          },
                  ),
                ),
              ],
            ),
            if (loading) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(),
            ],
            if (error != null) ...[
              const SizedBox(height: 10),
              Text(error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 10),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: results.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final c = results[i];
                  return GlassCard(
                    child: ListTile(
                      leading: const Icon(Icons.place_outlined),
                      title: Text(c.display),
                      subtitle: Text(
                          'Lat ${c.latitude.toStringAsFixed(2)} • Lon ${c.longitude.toStringAsFixed(2)}'),
                      onTap: () async {
                        await wc.loadCity(c.name, metric: settings.metric);
                        if (!mounted) return;
                        Navigator.pop(context);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    }

    Future<void> _search(WeatherController wc) async {
      final q = controller.text.trim();
      if (q.isEmpty) return;

      setState(() {
        loading = true;
        error = null;
        results = [];
      });

      try {
        final r = await wc.searchCities(q);
        setState(() => results = r);
      } catch (e) {
        setState(() => error = e.toString());
      } finally {
        setState(() => loading = false);
      }
    }
  }

  /// =====================
  /// REUSABLE UI
  /// =====================
  class AppBackground extends StatelessWidget {
    const AppBackground({super.key});

    @override
    Widget build(BuildContext context) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(.15),
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.tertiary.withOpacity(.12),
            ],
          ),
        ),
        child: Align(
          alignment: Alignment.topRight,
          child: Container(
            width: 220,
            height: 220,
            margin: const EdgeInsets.only(top: 20, right: 12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.primary.withOpacity(.12),
            ),
          ),
        ),
      );
    }
  }

  class GlassCard extends StatelessWidget {
    const GlassCard({super.key, required this.child});
    final Widget child;

    @override
    Widget build(BuildContext context) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Theme.of(context).colorScheme.surface.withOpacity(.66),
          border: Border.all(
              color:
                  Theme.of(context).colorScheme.outlineVariant.withOpacity(.45)),
          boxShadow: [
            BoxShadow(
              blurRadius: 18,
              offset: const Offset(0, 10),
              color: Colors.black.withOpacity(
                  Theme.of(context).brightness == Brightness.dark ? .20 : .08),
            ),
          ],
        ),
        child: child,
      );
    }
  }

  class WeatherIcon extends StatelessWidget {
    const WeatherIcon(
        {super.key, required this.code, required this.isDay, this.size = 28});
    final int code;
    final bool isDay;
    final double size;

    @override
    Widget build(BuildContext context) {
      return Icon(_map(code, isDay), size: size);
    }

    IconData _map(int code, bool isDay) {
      if (code == 0) return isDay ? Icons.wb_sunny : Icons.nights_stay;
      if (code <= 3) return Icons.cloud;
      if (code <= 48) return Icons.foggy;
      if (code <= 67) return Icons.grain;
      if (code <= 77) return Icons.ac_unit;
      if (code <= 82) return Icons.beach_access;
      if (code <= 99) return Icons.thunderstorm;
      return Icons.help_outline;
    }
  }
