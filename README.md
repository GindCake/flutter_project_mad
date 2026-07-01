# EcoRoute Madrid

## WorkspaceGithub:  
- Repository: https://github.com/iliyannikolov/flutter_project_mad
- Releases: https://github.com/iliyannikolov/flutter_project_mad/releases   

Workspace: https://upm365.sharepoint.com/sites/MobileAppSite .  

## Description
EcoRoute Madrid is a sustainability-focused application designed specifically for the UPM community. Its primary goal is to gamify the recycling process and encourage eco-friendly habits on campus. The app allows users to locate various recycling bins (Plastic, Paper, Organic, E-Waste) across the ETSI Informática and Teleco areas, track their movement path using high-precision GPS, and earn points to climb a global leaderboard. 

Unique features include a "Quantify Self" tracking system that logs paths and login locations to local persistence, and a real-time community chat. Compared to standard maps, EcoRoute provides context-aware triggers that detect when a user is near a bin to facilitate immediate action.

## Screenshots and navigation
The app features a modular navigation system with sections for Home, Map, Chat, History, and Rewards.

<table>
  <tr>
    <td>
      <img src="img/nav1.png" width="80%" alt="Dashboard"/>
      <p align="center">User Dashboard with Streaks and Points</p>
    </td>
    <td>
      <img src="img/nav2.png" width="80%" alt="Interactive Map"/>
      <p align="center">Interactive Map with UPM Bin Locations</p>
    </td>
  </tr>
  <tr>
    <td>
      <img src="img/nav3.png" width="80%" alt="Community Chat"/>
      <p align="center">Real-time Community Chat (Firebase RTDB)</p>
    </td>
    <td>
      <img src="img/nav4.png" width="80%" alt="Leaderboard"/>
      <p align="center">Global Sustainability Rankings</p>
    </td>
  </tr>
  <tr>
    <td>
      <img src="img/nav6.png" width="80%" alt="History"/>
      <p align="center">SQLite Path and Login Audit History</p>
    </td>
    <td>
    </td>
  </tr>
</table>

## Demo Video
Video demonstrating how the app works:  
<a href="https://vimeo.com/410664338?share=copy">
<img src="img/thumb.png" alt="EcoRoute Demo" width="100" /> 
</a>

## Features
### Functional Features
- **Interactive UPM Map:** Find specific bins on the Madrid campus with a one-tap teleport button.
- **Quantify Self Tracking:** Record your sustainability routes with real-time distance calculation.
- **Rewards System:** Earn points by recycling near bins and level up from "Eco-Conscious" to "Planet Guardian."
- **Community Chat:** Synchronized real-time messaging for all authenticated users.
- **Login Audit:** Securely tracks "from where" and "when" users access the app for security transparency.
- **Campus Weather:** Real-time 5-day forecast to plan your outdoor recycling routes.

### Technical Features
- **Persistence (SQLite):** Stores path coordinates and login security events locally. Ref: [`database_helper.dart`](lib/services/database_helper.dart)
- **Persistence (CSV):** Exports local SQLite records into a standardized `;` delimited CSV file for external analysis. Ref: [`location_list_screen.dart`](lib/screens/history/location_list_screen.dart)
- **Persistence (Shared Preferences):** Maintains session metadata and last app-open timestamps.
- **Firebase Authentication:** Supports Email/Password, Google Sign-In, and Anonymous "Guest" access.
- **Firebase Realtime Database:** Handles the community chat synchronization. Ref: [`chat_screen.dart`](lib/screens/chat/chat_screen.dart)
- **Firebase Cloud Firestore:** Manages global user rankings and point totals.
- **Maps (OpenStreetMaps):** Custom tile rendering and dynamic marker management via `flutter_map`.
- **Restful APIs:** Consumes OpenWeatherMap API for live climate data.
- **Sensors (GPS):** Utilizes `geolocator` with high-accuracy settings for continuous background tracking.

## How to Use
1. **Login:** Register a new account or "Continue as Guest" to start earning points immediately.
2. **Explore:** Use the **Map** tab to find the nearest recycling bin. Use the "GO TO UPM" button to center on campus.
3. **Track:** Tap the **Record (Circle)** icon on the map to begin your route.
4. **Recycle:** Approach a bin (within 20m) and confirm the recycling action in the popup dialog.
5. **Analyze:** Visit the **History** tab to see your path records or login audit, and tap the **Share** icon to export a CSV report.

## Architecture
The project follows a Clean Architecture pattern to ensure modularity:
- `/core`: Global utilities and logging.
- `/models`: Data structures.
- `/services`: Database and logic handlers.
- `/screens`: Feature-based UI modules.

## Participants
List of MAD developers:
- Iliyan Nikolov (iliyan.nikolov@alumnos.upm.es)
- Alexander Stoyanov(a.astoyanov@alumnos.upm.es)

Workload distribution between members: (50% / 50%)

