# 🎬 Listing App

A modern **movie listing application** developed with **Swift and UIKit**. The application allows users to discover popular movies, search for movies, and view detailed information about selected movies.

The project was developed with a clean and modular structure using the **MVVM architecture** and **TMDB API**.

---

## ✨ Features

* 🎬 Browse popular movies
* 🔍 Search for movies
* ⭐ Display movie ratings
* 📅 Display movie release dates
* 🎞️ Display movie posters
* 📖 View detailed movie information
* 📝 Display movie overview and description
* 🌐 Fetch movie data from an external API
* ⏳ Handle loading states
* ⚠️ Handle API and network errors
* 📱 Responsive UIKit interface

---

## 🛠️ Technologies

* 💻 **Swift**
* 📱 **UIKit**
* 🧩 **UICollectionView**
* 🌐 **REST API**
* 🔗 **URLSession**
* 📦 **JSON Decoding**
* 🏗️ **MVVM Architecture**
* 🛠️ **Xcode**

---

## 🏗️ Architecture

The application follows the **MVVM (Model-View-ViewModel)** architecture.

```text
ListingApp
│
├── App
│   └── AppDelegate.swift
│
├── Controllers
│   ├── MovieListViewController.swift
│   └── MovieDetailViewController.swift
│
├── Models
│   ├── Movie.swift
│   └── MovieResponse.swift
│
├── Services
│   ├── NetworkError.swift
│   ├── TMDBEndpoint.swift
│   └── TMDBService.swift
│
├── Utilities
│   ├── Constants.swift
│   ├── ImageCache.swift
│   ├── ImageLoader.swift
│   ├── UIView+Layout.swift
│   └── UIViewController+Alert.swift
│
├── ViewModels
│   ├── MovieListViewModel.swift
│   └── MovieDetailViewModel.swift
│
├── Views
│   ├── Cells
│   │   └── MovieCollectionViewCell.swift
│   │
│   └── CustomViews
│       ├── EmptyStateView.swift
│       └── RatingBadgeView.swift
│
├── LaunchScreen.storyboard
├── .gitignore
└── README.md
```

---

## 🌐 API

The application uses the **The Movie Database (TMDB) API** to retrieve movie information.

The API provides:

* 🎬 Movie titles
* 🖼️ Movie posters
* ⭐ Movie ratings
* 📅 Release dates
* 📝 Movie descriptions
* 🆔 Movie IDs

An API key is required to run the application.

---

---

## 📱 Screenshots

<div align="center">
  <table>
    <tr>
      <td align="center" width="33%">
        <b>🎬 Popular Films</b><br><br>
        <img src="https://github.com/user-attachments/assets/20a99ef2-6d8e-4092-9639-13736d9c01eb" width="100%" alt="Popüler Filmler" />
      </td>
      <td align="center" width="33%">
        <b>🔍 Film Searching</b><br><br>
        <img src="https://github.com/user-attachments/assets/2952b88a-2e68-4e2a-82c9-10152ef38b2d" width="100%" alt="Film Arama" />
      </td>
      <td align="center" width="33%">
        <b>🎞️ Film Details</b><br><br>
        <img src="https://github.com/user-attachments/assets/9eefeb54-2269-475e-b8f6-70230c1b0284" width="100%" alt="Film Detayı" />
      </td>
    </tr>
  </table>
</div>

---

## 🔄 How It Works

1. 🚀 The application starts and requests movie data from the TMDB API.
2. 🌐 The API returns movie information in JSON format.
3. 📦 The JSON response is decoded into Swift models.
4. 🧠 The ViewModel manages the received movie data.
5. 🎬 The ViewController displays movies inside a `UICollectionView`.
6. 🔍 Users can search for specific movies.
7. 👆 Users can select a movie from the list.
8. 📖 The selected movie's details are displayed on the detail screen.

---

## 📂 Project Structure

### 🎬 Model

Contains the data models used by the application.

The `Movie` model represents the movie information received from the API.

### 🎨 View

Contains reusable UI components such as collection view cells and other interface elements.

### 🧠 ViewModel

The ViewModel manages movie data and handles communication between the network layer and the ViewController.

### 📱 ViewController

ViewControllers are responsible for displaying the user interface and handling user interactions.

### 🌐 Network

Responsible for making API requests and decoding the received JSON data.

---

## ⚙️ Installation

### 1️⃣ Clone the Repository

```bash
git clone https://github.com/yuksel17/Listing-App.git
cd Listing-App
```

### 2️⃣ Open the Project

Open the `.xcodeproj` file in **Xcode**.

### 3️⃣ Add Your API Key

Add your TMDB API key to the appropriate configuration file.

### 4️⃣ Run the Application

Select an iOS Simulator or a connected iPhone and press **Run ▶️** in Xcode.

---

## 📋 Requirements

* 🍎 macOS
* 🛠️ Xcode
* 📱 iOS 15.0+
* 💻 Swift 5+
* 🌐 Internet connection
* 🔑 TMDB API key

---

## 🎯 Learning Outcomes

Through this project, I improved my knowledge of:

* 📱 UIKit development
* 🎬 UICollectionView
* 🏗️ MVVM architecture
* 🌐 REST APIs
* 🔗 URLSession
* 📦 JSON decoding
* ⚡ Asynchronous network requests
* 📱 UIKit development (Programmatic UI)
* 📐 Auto Layout with NSLayoutConstraint
* 🧩 Reusable UI components
* 🧠 ViewModel-based application architecture
* 🔀 Git and GitHub

---

## 🚀 Future Improvements

Possible improvements for the project include:

* ❤️ Favorite movies
* 📌 Watchlist functionality
* 🎭 Movie categories
* 🌙 Dark mode
* ✨ Improved animations

---

## 👩‍💻 Author

**Yüksel Işıklar**

Software Engineering Student
