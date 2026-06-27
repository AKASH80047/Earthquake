# 🌍 Earthquake Alert App

A modern Flutter application that provides **real-time earthquake monitoring** using earthquake data APIs. The app helps users stay informed about recent seismic activities by displaying earthquake details such as magnitude, location, depth, and occurrence time through an intuitive and responsive interface.

## ✨ Features

* **Live Earthquake Data**

  * Fetches the latest earthquake information from an API.
  * Automatically updates with recent earthquake events.

* **Earthquake List**

  * Displays all recent earthquakes in a clean and organized list.
  * Shows magnitude, location, date, and time.

* **Earthquake Details**

  * Magnitude
  * Epicenter location
  * Depth
  * Latitude & Longitude
  * Date & Time
  * Earthquake ID
  * Status (Reviewed/Automatic)

* **Interactive Map**

  * View earthquake locations on Google Maps.
  * Open the exact location with a single tap.

* **Search & Filter**

  * Search earthquakes by city or country.
  * Filter events by magnitude and date.

* **Recent & Strongest Earthquakes**

  * Separate section for major earthquakes.
  * Highlight significant seismic events.

* **Responsive Design**

  * Optimized for Android, iOS, Tablet, and Web.
  * Smooth scrolling and adaptive layouts.

* **Dark & Light Theme**

  * User-friendly interface with theme switching.

* **Error Handling**

  * Internet connectivity checks.
  * Loading indicators and retry options.

## 🏗 Architecture

The project follows a clean and scalable folder structure.

```text
lib/
├── models/
├── services/
├── providers/
├── screens/
├── widgets/
├── utils/
└── main.dart
```

## 🛠 Tech Stack

* Flutter
* Dart
* Riverpod
* HTTP Package
* Google Maps Flutter
* Intl
* Flutter SVG

## 📦 API

The application retrieves earthquake information from a public earthquake API such as:

* USGS Earthquake API
* GeoJSON Earthquake Feed

## 🚀 Getting Started

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

Build release:

```bash
flutter build apk
```

or

```bash
flutter build web
```

## 📱 Project Highlights

* Real-time earthquake monitoring
* Clean Architecture
* Responsive UI
* Interactive Maps
* Fast API Integration
* Reusable Widgets
* Modern Flutter Design

## 👨‍💻 Developer

**Akash Pandey**
Flutter Developer
