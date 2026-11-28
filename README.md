# MovieX

MovieX is a Flutter application for discovering movies and exploring movie-related information using the [TMDB API](https://developer.themoviedb.org/).

The application provides access to trending and popular movies, detailed movie information, cast and crew details, and user account features.

## Features

- Browse popular and trending movies.
- Switch between daily and weekly trending movies.
- View detailed movie information, including overview, genres and ratings.
- Explore cast and crew members.
- Watch movie trailers.
- Authenticate with a TMDB account.
- View user profile and rated movies.
- Manage favorite movies.

## Screenshots

| Discover                               | Movie Details                                  |
|----------------------------------------|------------------------------------------------|
| ![Home](screenshots/discover_page.png) | ![Movie Details](screenshots/movie_detail.png) |

| Profile                                  | Favorites                                    |
|------------------------------------------|----------------------------------------------|
| ![Profile](screenshots/profile_page.png) | ![Favorites](screenshots/favorites_page.png) |

## Tech Stack

- **Flutter & Dart** — cross-platform application development.
- **Riverpod 3** — state management and dependency injection.
- **Dio** — HTTP client and API communication.
- **GoRouter** — declarative navigation and routing.
- **Freezed** — immutable data classes and unions.
- **json_serializable** — JSON serialization and deserialization.
- **Talker** — application logging and network request monitoring.

## Architecture

The project follows a feature-first structure with separation of concerns inspired by Clean Architecture.

Each feature is divided into three layers:

- **Presentation** — UI, pages, widgets and state management.
- **Domain** — business logic, entities, repository contracts and use cases.
- **Data** — API communication, DTOs and repository implementations.

The application uses the Repository Pattern and Use Cases to separate business logic from data sources and presentation.

## Project Structure

```text
lib/
├── core/
│   ├── app/
│   │   ├── router/
│   │   └── widgets/
│   ├── network/
│   ├── providers/
│   ├── theme/
│   ├── utils/
│   └── widgets/
│
├── features/
│   ├── account/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   └── movies/
│       ├── data/
│       ├── domain/
│       └── presentation/
│
└── main.dart
```

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- A TMDB account
- TMDB API Key and API Read Access Token

## Installation

Clone the repository:

```bash
git clone https://github.com/Subilme/moviex.git
cd moviex
```

Install dependencies:

```bash
flutter pub get
```

### Configuration

The application requires TMDB API credentials.

Create an `env.json` file in the project root directory using `env.example.json` as a template, or provide the credentials directly through command-line arguments.

### Run the application

**Option 1: Using command-line arguments**

```bash
flutter run \
  --dart-define=TMDB_API_KEY=your_api_key \
  --dart-define=TMDB_AUTH_TOKEN=your_access_token \
  --dart-define=TMDB_ACCOUNT_ID=your_account_id
```

**Option 2: Using an environment file**

```bash
flutter run --dart-define-from-file=env.json
```

> Make sure your `env.json` file is not committed to version control.

## Data Source

Movie data is provided by [The Movie Database (TMDB)](https://www.themoviedb.org/).

This product uses the TMDB API but is not endorsed or certified by TMDB.