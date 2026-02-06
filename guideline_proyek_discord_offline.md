# Offline P2P Intercom & Music Share App Guideline

## 1. Project Overview
**Goal:** Build a Premium Offline P2P Intercom & Music Share app (Host/Client model) where a Host broadcasts music and voice to connected Clients via Bluetooth/Wi-Fi Direct.
**Target Platform:** **Android Only** (Due to `nearby_connections` offline cross-platform constraints).
**Architecture:** Clean Architecture (Uncle Bob).
**State Management:** Provider (ChangeNotifier).

**Key Features:**
*   **Music Broadcasting:** Host plays local MP3s; Clients connect and listen in sync.
*   **Smart Sync:** Host broadcasts timestamp every 3s. Clients auto-correct playback.
*   **PTT Intercom:** Push-to-Talk with "Ducking" (Music volume fades to 20% when voice is active).
*   **Background Protection:** App runs in background (Screen Off) using Foreground Service + Notification.
*   **Identity:** Users set a Nickname/Avatar.
*   **Modes:** **Manual PTT** (Hold-to-Talk) & **Hands-Free** (Voice Activity Detection).
*   **Security:** Host must manually accept/reject incoming connection requests.
*   **Moderation:** Host can **Mute/Kick** disruptive Clients (Stop relaying their voice).
*   **Auto-Reconnect:** Clients attempt to rejoin automatically if disconnected.
*   **Visualizer:** Real-time audio waveform visualization.
*   **Theme:** Auto-detect System Dark/Light Mode.

---

## 2. Technical Stack
*   **Core:** Flutter (Clean Architecture).
*   **Networking:** `nearby_connections` (Strategy: **P2P_STAR**).
*   **Audio:** `audioplayers` (Music), `record` (Mic Input).
*   **Background:** `flutter_background_service`, `flutter_local_notifications`.
*   **UI/UX:** `flutter_animate`, `google_fonts`, `provider`.
*   **Utils:** `permission_handler`, `phone_state`, `file_picker`, `shared_preferences`, `device_info_plus`, `get_it`.

---

## 3. Architecture Layers
The project is strictly divided into 3 layers:

### A. Data Layer (Outer)
*   **Data Sources:**
    *   `NearbyService`: Raw `nearby_connections` API calls.
    *   `AudioService`: Raw `audioplayers` & `record` API calls.
*   **DTOs:** `PayloadDTO` (Serialization logic).
*   **Repositories:** `NearbyRepositoryImpl`, `AudioRepositoryImpl`.

### B. Domain Layer (Core)
*   **Entities:** `Device` (Host/Client), `MusicTrack`, `Peer`.
*   **Contracts:** Interfaces for Repositories (See Section 7).
*   **Use Cases:** `StartHosting`, `ConnectToHost`, `BroadcastVoice`, `SyncMusic`.

### C. Presentation Layer (UI)
*   **Providers:**
    *   `ConnectionProvider`: Manages P2P lifecycle.
    *   `MusicProvider`: Manages Player & Sync logic.
    *   `PttProvider`: Manages Recorder & Ducking.
*   **Screens:** `SetupScreen`, `DashboardScreen`.

---

## 4. Business Process & User Flows

### A. Host Flow (The Broadcaster)
1.  **Setup:** User permits Bluetooth/Location -> Enters Nickname -> Taps "Create Room".
2.  **Advertising:** App starts `P2P_STAR` Advertising. Background Service Starts.
3.  **Security Handshake:**
    *   *Event:* Client requests connection.
    *   *Action:* Host sees dialog "Accept [Nickname]?".
    *   *Decision:* If Accepted, connection is established. If Rejected, connection closed.
4.  **Moderation (Mute):** 
    *   *Action:* Host taps "Mute" Icon on a Client's avatar.
    *   *System:* Host ignores incoming voice bytes from that ID and does NOT relay them.
5.  **Music:** User picks MP3 -> Plays.
    *   *System Action:* App broadcasts `MUSIC_SYNC` payload every 3s.
6.  **Intercom Modes:**
    *   **Manual (Default):** User Holds Button -> Transmit.
    *   **Hands-Free (Auto):** User Toggles "Vox Mode" ON.
        *   *Logic:* App listens to Mic Amplitude.
        *   *Trigger:* If amplitude > Threshold (e.g. -40dB) for > 200ms -> Start Streaming.
        *   *Stop:* If silence for > 1s -> Stop Streaming.

### B. Client Flow (The Listener)
1.  **Setup:** User permits Bluetooth/Location -> Enters Nickname -> Taps "Join Room".
2.  **Discovery:** App scans for Hosts -> User taps a Host to connect.
3.  **Connected:** Waiting for Host to accept.
4.  **Auto-Reconnect:** If connection drops unexpectedly, Client retries connection to last Host ID for 30s.
5.  **Syncing:**
    *   *Receive Music Sync:* Compare Host timestamp. If diff > 200ms, Seek & Play.
    *   *Receive Voice:* Music Ducks (20%) -> Voice Audio Plays -> Music Restores (100%).

### C. Interruption Handling
*   **Phone Call:** If `PhoneState` is Incoming/In-Call -> Pause Music -> Send `CMD_PAUSE` (if Host).

---

### D. Volume Management & Mixing
*   **Master Volume:** Controlled by the Receiver's physical phone buttons (Media Volume).
*   **Relative Mixing (The "Ducking" Logic):**
    *   *Idle State:* Music = 100% | Voice = 0%
    *   *Talking State:* Music = **20%** (Background) | Voice = **100%** (Foreground).
*   **Input Level:** Voice loudness depends on how close the Sender is to the Mic (Hardware). We do not apply digital gain by default to avoid noise (clipping).

---

## 5. Required Android Permissions (Manifest)
Must include these in `AndroidManifest.xml` for Android 12+ support:
*   `BLUETOOTH_SCAN`
*   `BLUETOOTH_ADVERTISE`
*   `BLUETOOTH_CONNECT`
*   `ACCESS_FINE_LOCATION` (Required for Nearby)
*   `NEARBY_WIFI_DEVICES` (Android 13+)
*   `RECORD_AUDIO`
*   `FOREGROUND_SERVICE`
*   `WAKE_LOCK` (Keep CPU running)
*   `READ_EXTERNAL_STORAGE` / `READ_MEDIA_AUDIO` (For MP3s)

---

## 6. Communication Protocol (Payloads)
All data sent via `nearby_connections` bytes payload MUST follow this JSON structure (encoded to Utf8):

```json
{
  "type": "MUSIC_SYNC", // | "VOICE_STREAM" | "CMD_PAUSE" | "CMD_PLAY"
  "payload": {
    "timestamp": 1234567890,
    "position_ms": 45000,
    "is_playing": true,
    "track_id": "song_abc.mp3"
  }
}
```
*Note: `VOICE_STREAM` is sent as raw bytes with a `0xFF` header for low latency.*

---

## 7. Core Interfaces (Contracts)
These interfaces define the blueprint for the Data Layer.

```dart
/// Core Networking Repository
abstract class NearbyRepository {
  Future<void> startAdvertising(String nickname);
  Future<void> startDiscovery();
  Future<void> stopAllEndpoints();
  Future<void> acceptConnection(String endpointId); // Security Handshake
  Future<void> rejectConnection(String endpointId);
  Future<void> disconnectPeer(String endpointId); // Kick
  Stream<List<Peer>> get connectedPeers;
  Future<void> sendBytes(List<String> receiverIds, Uint8List data);
}

/// Core Audio Repository
abstract class AudioRepository {
  // Music
  Future<void> playMusic(String path);
  Future<void> pauseMusic();
  Future<void> seekMusic(Duration position);
  Stream<Duration> get positionStream;
  
  // PTT & Ducking
  Future<void> startRecording();
  Future<String?> stopRecording();
  Future<void> playVoiceData(Uint8List bytes);
  Future<void> setMusicVolume(double volume); // 0.2 (Duck) or 1.0 (Normal)
}
```

---

## 8. Detailed Implementation Sequence
1.  **Foundation (Task 1):**
    *   Setup `pubspec.yaml` (All dependencies).
    *   Configure `AndroidManifest.xml` (Permissions & Service definition).
    *   Implement `PermissionHandlerService` class.
2.  **Core Domain (Task 2):**
    *   Create Entities (`Peer`, `MusicState`).
    *   Create Repository Interfaces (Contracts).
3.  **Data Layer (Task 3):**
    *   Implement `NearbyService` (Connection Logic).
    *   Implement `AudioService` (Player & Recorder).
    *   Implement Repositories.
4.  **DI Setup (Task 4):**
    *   Create `injection_container.dart`.
5.  **Presentation Logic (Task 5):**
    *   Implement `ConnectionProvider`, `MusicProvider`, `PttProvider`.
6.  **UI & Polish (Task 6):**
    *   Build `DashboardScreen` (Visualizer, Animations).
    *   Integrate Background Service.
