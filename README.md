<p align="center"><img src=".github/assets/logo.svg" width="96" alt="CalCore logo"></p>
<h1 align="center">CalCore</h1>
<p align="center">Photograph your plate. Get the calories.</p>

<p align="center">
  <img src="screenshots/1.jpeg" width="250" alt="Home screen with three photos of a meal ready to analyse">
  <img src="screenshots/2.jpeg" width="250" alt="Results: a donut, 86 grams, 353 calories">
  <img src="screenshots/3.jpeg" width="250" alt="Menu with history, weekly stats and the calorie calculator">
</p>

Food diaries fail around day four, usually at the moment you have to search a database for "rice, cooked, medium grain" and guess how many grams are on your plate. CalCore skips that step. Take up to three photos of a meal and it works out what is there, how much of it, and what it adds up to in calories, protein, carbs, fat and fibre.

This repository is the Flutter app. The computer vision runs in [CalCore-Pipeline](https://github.com/maazxo1/CalCore-Pipeline), a Python server you host on your own machine, so your photos go to your computer and not to a cloud service.

## <img src=".github/assets/look.svg" width="22" align="center" alt=""> What the app does

- **Logs meals from photos.** Each food gets its own card with weight and macros. One tap saves the meal.
- **Sets a target.** The built-in calculator uses the Mifflin-St Jeor equation, then suggests a number for losing, holding or gaining weight.
- **Shows the week.** Seven days of calories, your macro split, your best day and your current streak.
- **Tells you when the server is down.** A pill in the top bar checks every 12 seconds, so you find out before you take the photo.

## <img src=".github/assets/how.svg" width="22" align="center" alt=""> What happens to a photo

```mermaid
flowchart LR
    A[Your photos] --> B[Find each food]
    B --> C[Cut it out]
    C --> D[Name it]
    D --> E[Measure depth]
    E --> F[Volume to grams]
    F --> G[Look up nutrition]
    G --> H[Card in the app]
```

The app does the first and last steps. Everything between them is the pipeline's job, and its README explains the models.

## <img src=".github/assets/start.svg" width="22" align="center" alt=""> Run it

**1. Start the server.** Follow the setup in [CalCore-Pipeline](https://github.com/maazxo1/CalCore-Pipeline), then run this on the computer that will do the work:

```bash
uvicorn api_server:app --host 0.0.0.0 --port 8000
```

**2. Start the app.** You need a Flutter version that ships Dart 3.10 or newer.

```bash
git clone https://github.com/maazxo1/CalCore.git
cd CalCore
flutter pub get
flutter run
```

**3. Introduce them.** The first screen asks for the server's address. Use the computer's address on your Wi-Fi, for example `http://192.168.1.5:8000`, and tap **Test Connection**. You can change it later under Settings, or set it when you build:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.5:8000
```

## <img src=".github/assets/map.svg" width="22" align="center" alt=""> Finding your way around

| Folder | What is in it |
|---|---|
| `lib/screens` | Home, history, weekly stats, calculator, settings, first-run setup |
| `lib/providers` | App state: the current analysis, saved meals, goals and streak |
| `lib/services` | The HTTP client and on-device storage |
| `lib/widgets` | Food cards, the macro ring, the menu |

## <img src=".github/assets/limits.svg" width="22" align="center" alt=""> If it doesn't connect

The phone and the computer must be on the same Wi-Fi. If they are and it still fails, the computer's firewall is probably blocking port 8000. The app talks to your server over plain HTTP, so keep it on your home network.

Weights are estimated from photos, so treat them as a good guess. More angles help.

All rights reserved, 2025 maazxo1.
