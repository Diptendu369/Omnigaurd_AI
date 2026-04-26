# OmniGuard AI

**Decentralized Crisis Orchestration Platform**
*Designed for the Google Solution Challenge 2026*

OmniGuard AI is an advanced, real-time crisis coordination platform built for the hospitality industry. By bridging the gap between distressed guests, on-site staff, and emergency responders, OmniGuard AI eliminates fragmented communication during high-stakes emergencies using Multimodal AI, intelligent routing, and offline mesh networking.

## Features

*   **One-Tap Anonymous SOS (Guest Web App):** Guests can instantly trigger an emergency alert via a friction-free web interface (e.g., accessed via NFC or QR code in a hotel room). No passwords required during a crisis.
*   **AI-Powered Situational Analysis (Gemini 1.5 Flash):** When an incident is reported, Gemini 1.5 Flash processes the venue's floor plan and incident data to assess severity, provide actionable summaries, and flag dangerous areas.
*   **Dynamic Evacuation Routing (Dijkstra Algorithm):** Calculates the shortest and safest path to an exit in real-time. The routing engine actively avoids "unsafe nodes" identified by the AI.
*   **Real-Time Command Center (Staff App):** A secure hub for staff personnel featuring a Live Incident Heatmap that syncs instantly via Firebase Cloud Firestore.
*   **BLE Mesh Fallback (Offline Connectivity):** Built-in Bluetooth Low Energy (BLE) peripheral advertising and scanning designed to form a peer-to-peer mesh network, ensuring critical alerts propagate even if Wi-Fi and Cellular networks fail.
*   **Graphical Indoor Maps:** Beautiful, custom-painted 2D floor plans that visually render nodes, edges, safe paths, and hazardous zones dynamically.

## Project Architecture

This project is structured as a monorepo containing multiple interconnected Flutter packages:

*   **`/guest_web`:** The public-facing Flutter Web App for anonymous SOS triggers.
*   **`/staff_app`:** The secure Flutter Mobile App (Android/iOS) for staff incident management.
*   **`/omniguard_shared`:** A core library containing shared data models (`OmniNode`, `OmniEdge`), the `RoutingService` (Dijkstra), the `AiService` (Gemini integration), and the `IndoorMapWidget`.
*   **`/firebase_backend`:** Node.js Cloud Functions environment (initially explored, but AI logic was shifted to the client-side for zero-cost serverless scalability).

## Getting Started

### Prerequisites
*   Flutter SDK installed
*   Firebase Project with **Authentication** (Anonymous & Email/Password) and **Firestore Database** enabled.
*   Google Gemini API Key

### Configuration
1. Clone the repository.
2. In `omniguard_shared/lib/ai_service.dart`, insert your Gemini API Key.
3. Configure Firebase for both apps using the FlutterFire CLI:
   ```bash
   flutterfire configure --project=YOUR_PROJECT_ID
   ```
4. Set up Firebase Authentication (enable Anonymous and Email/Password in the console).

### Running the Apps

**Run the Guest Web Interface:**
```bash
cd guest_web
flutter run -d chrome
```

**Run the Staff Hub:**
```bash
cd staff_app
flutter run
```
*(Use an Android/iOS emulator or physical device for full BLE Mesh testing, or run on Chrome for UI/Database testing).*

## How to Use
1. **Trigger an Emergency:** Open the Guest Web app and tap the pulsing SOS button.
2. **AI Analysis:** Watch the interface as Gemini analyzes the incident and generates a visual safe route, dynamically routing around the hazard (marked in red).
3. **Staff Response:** Log into the Staff App (`test@omniguard.com` / `password123`). The dashboard's Live Heatmap will immediately reflect the active SOS signal, the AI's severity assessment, and the unsafe zones.

## Technologies Used
*   **Frontend & Core:** Flutter, Dart
*   **AI Engine:** Google Gemini 1.5 Flash (`google_generative_ai`)
*   **Database & Auth:** Firebase (Firestore, Authentication)
*   **Offline Networking:** `flutter_blue_plus`, `flutter_ble_peripheral`
*   **Algorithms:** Custom Dijkstra Graph Routing

---
*Developed for the Google Solution Challenge.*
