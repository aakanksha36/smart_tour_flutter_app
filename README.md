# 🌍 Smart Tour Management System

A comprehensive travel planning and booking application built with **Flutter** and **Firebase**. This project provides a seamless experience for travelers to explore destinations and for administrators to manage tours.

## 🚀 Key Features

### 👤 For Users (Travelers)
- **User Authentication:** Secure Login and Signup using Firebase Auth.
- **Destination Explorer:** Browse domestic and international tour packages with category filters (Beach, Adventure, Hill Station, etc.).
- **Detailed Itineraries:** View day-wise plans, inclusions, exclusions, and hotel details.
- **Booking System:** Book trips with date selection and automatic slot management.
- **AI Travel Assistant:** Keyword-based chatbot to help with budget, destination, and package queries.
- **Personalization:** Add trips to "Favorites" and toggle between **Dark/Light Mode**.
- **External Intents:** Launch Google Maps directly from the app for destination navigation.

### 🛠 For Administrators
- **Real-time Analytics:** Dashboard showing total users, total bookings, and revenue.
- **CRUD Operations:** Create, Update, and Delete tour packages.
- **Booking Management:** View all user bookings and update their status (Confirmed/Completed/Cancelled).
- **Data Persistence:** All data is synced in real-time with Cloud Firestore.

## 🛠 Tech Stack & Libraries
- **Frontend:** Flutter (Dart)
- **Backend:** Firebase (Auth, Firestore)
- **State Management:** Provider
- **External APIs:** Google Maps (via url_launcher)
- **Media:** video_player & audioplayers (for promotional content)

## 📁 Project Structure
- `lib/models`: Data structures for Trips and Bookings.
- `lib/screens`: All UI screens (Home, Admin, Chatbot, etc.).
- `lib/services`: Logical services for Auth, Firestore, and Theming.
- `lib/widgets`: Reusable UI components like `PackageCard`.

## 📸 Installation & Setup
1. Clone the repository.
2. Run `flutter pub get` to install dependencies.
3. Ensure your `google-services.json` is in the `android/app/` folder.
4. Use `flutter run` to launch the app.

---
*Created as a Mini Project for Tour Management.*
