# Weather Universe (Pro UI/UX)

An upgraded Flutter weather app with **advanced UI/UX**, real data, and an architecture you can scale.

## ✅ What’s included

- **Modern UI/UX** (Material 3 + glass cards + smooth animations)
- **Weather-reactive animated background**
- **Bottom navigation**: Today / Forecast / Saved / Settings
- **City search with autocomplete**
- **Current weather** + **hourly (24h)** + **7-day forecast**
- **Favorites + Search history** (persisted using `shared_preferences`)
- **Theme**: Light / Dark / System
- **Provider switch**: Open-Meteo (default) OR **your own API**

## ▶️ Run

```bash
flutter pub get
flutter run -d chrome
```

## 🌐 Using your own weather API

Go to **Settings → API Provider → Your API**, then set the Base URL.

### Expected endpoints

#### 1) City search

`GET {baseUrl}/search?query=<text>`

Response:

```json
{
  "results": [
    {
      "name": "Sulaymaniyah",
      "latitude": 35.56,
      "longitude": 45.43,
      "country": "Iraq",
      "admin1": "Kurdistan"
    }
  ]
}
```

#### 2) Weather data

`GET {baseUrl}/weather?city=<name>&metric=true`

Response:

```json
{
  "city": {"name": "Sulaymaniyah", "latitude": 35.56, "longitude": 45.43, "country": "Iraq", "admin1": "Kurdistan"},
  "updatedAt": "2026-01-06T12:30:00Z",
  "current": {"temperature": 12.5, "apparentTemperature": 11.8, "humidity": 65, "windSpeed": 3.5, "weatherCode": 1, "isDay": true},
  "hourly": [{"time": "2026-01-06T13:00:00Z", "temperature": 12.0, "weatherCode": 2}],
  "daily": [{"date": "2026-01-06", "tempMin": 7.2, "tempMax": 15.8, "weatherCode": 2}]
}
```

> Want different paths? You can change them in `lib/data/api/custom_weather_api.dart`.

## 🧩 Project structure

- `lib/data/` → API clients + models + repository
- `lib/controller/` → app state (settings + weather)
- `lib/ui/` → screens + widgets
