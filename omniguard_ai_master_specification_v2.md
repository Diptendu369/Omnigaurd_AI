# MISSION BRIEF: Rapid Crisis Response (OmniGuard AI)

## Problem Statement: Rapid Crisis Response
**Accelerated Emergency Response and Crisis Coordination in Hospitality**
Hospitality venues face unpredictable, high-stakes emergencies that demand instantaneous, coordinated reactions to protect lives and property. During a crisis, critical information is often siloed, fracturing communication between distressed guests, on-site staff, and first responders.

### Objective
Design a robust solution to instantly detect, report, and synchronize crisis response efforts across a decentralized hospitality ecosystem. Eliminate fragmented communication by creating a highly reliable bridge between distressed individuals, active personnel, and emergency services.

---

## 1. Project Overview
**Project Name:** OmniGuard AI  
**Competition:** Google Solution Challenge 2026  
**Concept:** A decentralized, real-time crisis orchestration platform bridging guests, staff, and responders through Multimodal AI and mesh networking.

---

## 2. Technical Architecture
### Frontend (Flutter)
- **Guest Interface:** Flutter Web (Lightweight, Anonymous Auth). Accessible via QR code/NFC.
- **Staff Interface:** Flutter Mobile (iOS/Android, Firebase Auth, BLE Mesh capabilities).

### Backend (Firebase & Google Cloud)
- **Database:** Firestore (Real-time sync for sub-200ms latency).
- **Functions:** Node.js Cloud Functions for AI Orchestration and situational summaries.
- **Storage:** Firebase Storage for audio/visual evidence.
- **AI Engine:** Gemini 1.5 Flash (Multimodal analysis of sensor and user data).

---

## 3. Data Schema (Firestore)
### /venues/{venueId}
- `name`: String
- `floor_plans`: Map (Floor Level -> ImageURL)
- `nodes`: List of { id, x, y, floor, type: "room"|"exit"|"hallway" }
- `edges`: List of { from, to, distance, weight }

### /incidents/{incidentId}
- `type`: "fire" | "medical" | "security"
- `status`: "active" | "evacuating" | "resolved"
- `location_node`: node_id
- `ai_analysis`: { severity: 1-10, summary: String, unsafe_nodes: [node_ids] }
- `timestamp`: serverTimestamp

---

## 4. MASTER PROMPT FOR ANTIGRAVITY (Copy/Paste below)

**PROMPT START**
You are a Senior AI Systems Architect and Lead Flutter Developer. You are building 'OmniGuard AI' for the Google Solution Challenge 2026. Your mission is to solve the 'Rapid Crisis Response' problem by eliminating information silos in hospitality.

### Core Implementation Instructions:

1. **Scaffold Flutter Multi-Target Project:**
   - Create a `guest_web` module: Focus on zero-friction. One-click SOS.
   - Create a `staff_app` module: Task management and live coordination.
   - Implement `firebase_auth` (Anonymous for guest web-entry).

2. **Develop the Dijkstra Routing Engine:**
   - Create a service `RoutingService` using the nodes/edges schema.
   - Implement dynamic pathfinding that avoids `unsafe_nodes` identified by AI.
   - Provide the shortest safe path to the nearest 'exit' type node.

3. **Develop the Gemini Orchestrator (Cloud Function):**
   - Write a Node.js Cloud Function triggered on incident creation.
   - Send sensor data and guest audio/text to Gemini 1.5 Flash via Vertex AI.
   - **Requirement:** Output a structured JSON containing the threat summary and a list of specific navigation nodes that must be avoided.

4. **Reliability (BLE Mesh Fallback):**
   - Use `flutter_blue_plus` to implement a local sync protocol.
   - If the cloud is unreachable, staff devices must broadcast incident updates via BLE to ensure the 'bridge' between personnel remains intact even without internet.

5. **UI Requirements:**
   - **Guest Web:** Interactive map overlaying the floor plan with the safe route.
   - **Staff Mobile:** Heatmap of guest SOS signals and assigned rescue tasks.

**PROMPT END**

---

## 5. Implementation Roadmap
- [ ] Initialize Firebase & Cloud Functions environment.
- [ ] Create the Indoor Navigation Graph (Nodes & Edges).
- [ ] Connect Gemini 1.5 Flash for automated situational awareness reports.
- [ ] Build the Flutter Web 'SOS' trigger and real-time routing UI.
