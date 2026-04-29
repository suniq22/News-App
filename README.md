# News App

![Swift](https://img.shields.io/badge/Swift-5.9-orange?style=flat-square&logo=swift)
![iOS](https://img.shields.io/badge/iOS-17.0+-blue?style=flat-square&logo=apple)
![Xcode](https://img.shields.io/badge/Xcode-15+-147EFB?style=flat-square&logo=xcode)
![Architecture](https://img.shields.io/badge/Architecture-MVVM-green?style=flat-square)
![Combine](https://img.shields.io/badge/Reactive-Combine-purple?style=flat-square)
![CoreData](https://img.shields.io/badge/Storage-CoreData-red?style=flat-square)

An iOS application for aggregating news from an external source. Allows users to browse content, manage favorites, and filter unwanted sources.

---

## Table of Contents

- [Features](#features)
- [Screenshots](#screenshots)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Requirements](#requirements)
- [Installation](#installation)
- [API](#api)
- [Localization](#localization)

---

## Features

**Main Screen**
- News feed with a segmented control: All, Favorites, Blocked
- Each article displays source icon, title, category, and date
- Pull-to-refresh and infinite pagination
- States: loading, error, empty result

**Favorites**
- List of saved articles
- Add and remove from favorites via context menu
- Block an article directly from the Favorites tab

**Blocked**
- List of blocked sources
- Unblock via context menu

**Ad Blocks**
- Displayed at positions 3, 6, and 8 in the All feed
- Three types: All News in One Place, Be First to Know, Read. Learn. Share.
- Order is randomized on each load, no duplicates
- Each block navigates to a dedicated screen (push or fullscreen cover)

**Error Handling**
- Custom alerts for network errors and user actions
- Separate logic for initial load vs. refresh failures

---

## Screenshots

<table>
  <tr>
    <td><img src="NewsApp/Screenshots/1.jpg" width="200"/></td>
    <td><img src="NewsApp/Screenshots/4.jpg" width="200"/></td>
    <td><img src="NewsApp/Screenshots/7.jpg" width="200"/></td>
    <td><img src="NewsApp/Screenshots/8.jpg" width="200"/></td>
  </tr>
  <tr>
    <td><img src="NewsApp/Screenshots/9.jpg" width="200"/></td>
    <td><img src="NewsApp/Screenshots/11.jpg" width="200"/></td>
    <td><img src="NewsApp/Screenshots/13.jpg" width="200"/></td>
    <td><img src="NewsApp/Screenshots/17.jpg" width="200"/></td>
  </tr>
  <tr>
    <td><img src="NewsApp/Screenshots/18.jpg" width="200"/></td>
    <td><img src="NewsApp/Screenshots/19.jpg" width="200"/></td>
    <td><img src="NewsApp/Screenshots/20.jpg" width="200"/></td>
    <td><img src="NewsApp/Screenshots/21.jpg" width="200"/></td>
  </tr>
</table>

---

## Architecture

The project follows the **MVVM** pattern with a reactive layer built on **Combine**.

```
Views
  └── receives state from ViewModel, sends user actions
ViewModel
  └── subscribes to Repository, holds UI state
Repository
  └── combines API and Storage via CombineLatest
APIService
  └── network requests via URLSession
StorageService
  └── Core Data operations
```
---

## Tech Stack

| Technology | Usage |
|---|---|
| SwiftUI | Entire user interface |
| Combine | Reactive bindings between layers |
| Core Data | Persisting favorites and blocked articles |
| async/await | Asynchronous network requests |
| Kingfisher | Source icon loading and caching |
| URLSession | Networking layer |
| XCStrings | Localization (EN, RU) |

---

## Project Structure

```
NewsApp
├── App
│   └── NewsAppApp.swift
├── Common
│   ├── ViewState.swift
│   ├── NewsSegment.swift
│   └── ArticleAction.swift
├── Models
│   ├── Article.swift
│   ├── ArticleDTO.swift
│   └── NewsResponseDTO.swift
├── Networking
│   ├── APIClient.swift
│   ├── APIEndpoint.swift
│   ├── APIError.swift
│   └── NewsEndpoint.swift
├── Services
│   ├── NewsAPIService.swift
│   ├── ArticleRepository.swift
│   └── ArticleStorageService.swift
├── Storage
│   ├── CoreDataStack.swift
│   ├── ArticleEntity+CoreDataClass.swift
│   ├── ArticleEntity+CoreDataProperties.swift
│   ├── ArticleEntity+Mapping.swift
│   └── ArticleStatus.swift
├── ViewModels
│   └── NewsViewModel.swift
├── Views
│   ├── NewsView.swift
│   ├── AllNewsContentView.swift
│   ├── FavoritesContentView.swift
│   ├── BlockedContentView.swift
│   ├── AdCardView.swift
│   ├── AdDetailView.swift
│   ├── ArticleRowView.swift
│   ├── ArticleActionPopupView.swift
│   ├── CustomAlertView.swift
│   └── LiquidGlassBackground.swift
├── Utilities
│   ├── APIKeyProvider.swift
│   ├── LanguageProvider.swift
│   └── DIContainer.swift
└── Extensions
    ├── ArticleDTOMapper.swift
    ├── DateFormatters.swift
    └── Color+App.swift
```

---

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+
- Active API key from [NewsData.io](https://newsdata.io)

---

## Installation

**1. Clone the repository**

```bash
git clone https://github.com/username/NewsApp.git
cd NewsApp
```

**2. Install dependencies**

Open `NewsApp.xcodeproj` in Xcode. Kingfisher is added via Swift Package Manager and resolves automatically on first launch.

**3. Configure the API key**

Create a `Config.xcconfig` file in the project root:

```
NEWS_DATA_API_KEY = your_api_key_here
```

Make sure the file is listed in `.gitignore` and linked to the target via Build Settings → Configurations.

**4. Run**

Select a simulator or real device and press Run (⌘R).

---

## API

The app uses [NewsData.io](https://newsdata.io) — a public news API.

**Endpoint:**
```
GET https://newsdata.io/api/1/latest
```

**Parameters:**

| Parameter | Description |
|---|---|
| `apiKey` | API key from Config.xcconfig |
| `language` | Device language (en / ru) |
| `page` | Next page token for pagination |

**Error handling:**

| Error | Behavior |
|---|---|
| No internet | Alert: "No Internet connection" |
| Server error | Alert: "Something Went Wrong" |
| Initial load failed | Error screen with Refresh button |
| Refresh failed | Alert over the existing feed, data preserved |

---

## Localization

Two languages are supported: **English** (default) and **Russian**.

Implemented via `.xcstrings` (String Catalog). The language is determined automatically from device settings via `LanguageProvider`.

To test Russian localization in the simulator:
`Edit Scheme → Options → App Language → Russian`
