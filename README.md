# 🎮 Flutter Real-Time Multiplayer Tic-Tac-Toe Frontend

[![Flutter Version](https://img.shields.io/badge/Flutter-^3.12.2-02569B?logo=flutter)](https://flutter.dev)
[![Dart Version](https://img.shields.io/badge/Dart-^3.12.2-0175C2?logo=dart)](https://dart.dev)
[![Socket.IO Client](https://img.shields.io/badge/Socket.IO_Client-^3.1.6-010101?logo=socketdotio)](https://pub.dev/packages/socket_io_client)
[![State Management](https://img.shields.io/badge/State_Management-Provider-blue)](https://pub.dev/packages/provider)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A production-grade, highly responsive real-time multiplayer **Tic-Tac-Toe** mobile application built using **Flutter**, **Provider**, and **Socket.IO Client**. This application allows users to create private game rooms, share room codes, join existing rooms, play against remote opponents with zero-latency grid synchronization, track scores dynamically across multiple rounds, and enjoy a dark-themed UI with neon glow accents.

---

## 📌 Table of Contents

1. [Executive Summary & Features](#-executive-summary--features)
2. [Architectural Overview & Design Patterns](#-architectural-overview--design-patterns)
3. [System Data Flow & Real-Time Sequence Diagram](#-system-data-flow--real-time-sequence-diagram)
4. [Package & Dependency Guide](#-package--dependency-guide)
5. [Directory & Project Structure](#-directory--project-structure)
6. [Comprehensive Codebase & File-by-File Breakdown](#-comprehensive-codebase--file-by-file-breakdown)
   - [Core Entrypoint (`lib/main.dart`)](#-core-entrypoint-libmaindart)
   - [Data Models (`lib/models/player.dart`)](#-data-models-libmodelsplayerdart)
   - [State Management (`lib/provider/room_data_provider.dart`)](#-state-management-libproviderroom_data_providerdart)
   - [Socket Network Layer (`lib/resources/socket_client.dart` & `socket_methods.dart`)](#-socket-network-layer)
   - [Game Mechanics & Rules (`lib/resources/game_methods.dart`)](#-game-mechanics--rules-libresourcesgame_methodsdart)
   - [Responsive Engine (`lib/responsive/responsive.dart`)](#-responsive-engine-libresponsiveresponsivedart)
   - [Screen Controllers (`lib/screens/`)](#-screen-controllers-libscreens)
   - [Game Component Views (`lib/views/`)](#-game-component-views-libviews)
   - [Custom UI Widgets & Design Primitives (`lib/widgets/` & `lib/utils/`)](#-custom-ui-widgets--design-primitives)
7. [Socket.IO Event & Protocol Specification](#-socketio-event--protocol-specification)
8. [Win Condition Algorithm & Turn Control Matrix](#-win-condition-algorithm--turn-control-matrix)
9. [Setup, Installation & Running Locally](#-setup-installation--running-locally)
10. [Best Practices & Quality Assurance](#-best-practices--quality-assurance)

---

## 🚀 Executive Summary & Features

### 🌟 Key Highlights

- **Real-Time WebSockets Engine**: Low-latency bidirectional communication powered by `socket_io_client`.
- **Room Lifecycle Management**:
  - **Create Room**: Generate a unique room session backed by Node.js/MongoDB on the server.
  - **Join Room**: Connect via shareable Room ID string.
  - **Waiting Lobby**: Live state transition screen that automatically updates when Player 2 joins.
- **Turn-Based Input Locking**: Utilizes `AbsorbPointer` tied to the player's socket ID to block out-of-turn taps on the game board.
- **Client-Side Win & Draw Evaluation**: Immediate evaluation of 8 winning combinations across rows, columns, and diagonals, plus draw detection.
- **Dynamic Score Tracking**: Persistent point tracking across consecutive games within the same room session.
- **Responsive Layout Constraint**: Implements a maximum width constraint (`600px`) using `ConstrainedBox` so the app scales across Mobile, Tablet, Web, and Desktop windows.
- **Neon Dark Aesthetics**: Styled with a dark palette (`#100D22`), neon blue glows, and vibrant red ('X') and blue ('O') grid symbols with `AnimatedSize` transitions.

---

## 🏗 Architectural Overview & Design Patterns

The frontend follows a **Clean Layered Architecture** coupled with the **Provider (Pub/Sub) Pattern** and **Singleton Pattern**:

```
+-----------------------------------------------------------------------+
|                            PRESENTATION LAYER                         |
|   Screens: MainMenuScreen | CreateRoomScreen | JoinRoomScreen | GameScreen |
|   Views: Scoreboard | TicTacToeBoard | WaitingLobby                  |
|   Widgets: CustomButton | CustomTextField | CustomText                 |
+-----------------------------------+-----------------------------------+
                                    | Taps / Renders
                                    v
+-----------------------------------------------------------------------+
|                             STATE LAYER                               |
|                     RoomDataProvider (ChangeNotifier)                |
|   - Room Data State (Map)           - Board State (List<String>)      |
|   - Player 1 & Player 2 Models       - Filled Boxes Counter (int)      |
+-----------------------------------+-----------------------------------+
                                    | Listens / Notifies
                                    v
+-----------------------------------------------------------------------+
|                    SERVICES & RESOURCES LAYER                         |
|   - SocketClient (Singleton connection to Node.js WebSocket backend)  |
|   - SocketMethods (Emits events & attaches stream listeners)           |
|   - GameMethods (Evaluates win matrices & emits winner payload)       |
+-----------------------------------+-----------------------------------+
                                    | WebSockets (TCP)
                                    v
+-----------------------------------------------------------------------+
|                      NODE.JS / SOCKET.IO BACKEND                      |
+-----------------------------------------------------------------------+
```

### Key Design Patterns Used

1. **Singleton Pattern (`SocketClient`)**: Guarantees only one active WebSocket connection exists throughout the app lifetime, avoiding duplicate socket creation and memory leaks.
2. **Provider Pattern (`RoomDataProvider`)**: Uses `ChangeNotifier` to broadcast state changes across the widget tree without standard prop-drilling.
3. **Repository / Resource Pattern (`SocketMethods`, `GameMethods`)**: Isolates socket calls and game logic calculations into separate helper classes, keeping UI widgets clean and declarative.
4. **Declarative Routing**: Employs Flutter named routes (`/main-menu`, `/create-room`, `/join-room`, `/game`) for clean navigation state management.

---

## 🔄 System Data Flow & Real-Time Sequence Diagram

The diagram below details the real-time event pipeline between Player 1 (Host), Player 2 (Guest), the Flutter State Provider, and the Socket.IO Backend Server:

```mermaid
sequenceDiagram
    autonumber
    actor P1 as Player 1 (Host)
    participant FS1 as Flutter App (P1)
    participant SVR as Socket.IO Backend Server
    participant FS2 as Flutter App (P2)
    actor P2 as Player 2 (Guest)

    Note over P1, SVR: 1. Room Creation Flow
    P1->>FS1: Inputs Nickname & Taps "Create Room"
    FS1->>SVR: emit('createRoom', { nickname })
    SVR-->>FS1: on('createRoomSuccess', roomData)
    FS1->>FS1: RoomDataProvider.updateRoomData(roomData)
    FS1->>FS1: Navigator.pushNamed('/game') -> Displays WaitingLobby

    Note over P2, SVR: 2. Room Join Flow
    P2->>FS2: Inputs Nickname & Room ID -> Taps "Join Room"
    FS2->>SVR: emit('joinRoom', { nickname, roomId })
    SVR-->>FS2: on('joinRoomSuccess', roomData)
    FS2->>FS2: Navigator.pushNamed('/game')
    SVR-->>FS1: on('updateRoom', roomData) [isJoin = false]
    SVR-->>FS1: on('updatePlayers', [Player1, Player2])
    SVR-->>FS2: on('updatePlayers', [Player1, Player2])
    Note over FS1, FS2: UI updates automatically from WaitingLobby to TicTacToeBoard!

    Note over P1, P2: 3. Gameplay & Turn Synchronization
    P1->>FS1: Taps Grid Box at index 4 ('X')
    FS1->>SVR: emit('tap', { index: 4, roomId })
    SVR-->>FS1: on('tapped', { index: 4, choice: 'X', room })
    SVR-->>FS2: on('tapped', { index: 4, choice: 'X', room })
    FS1->>FS1: RoomDataProvider.updateDisplayElements(4, 'X')
    FS2->>FS2: RoomDataProvider.updateDisplayElements(4, 'X')
    FS1->>FS1: GameMethods.checkWinner()
    FS2->>FS2: GameMethods.checkWinner()

    Note over FS1, SVR: 4. Victory Evaluation
    FS1->>FS1: Winner Detected ('X')!
    FS1->>SVR: emit('winner', { winnerSocketId, roomId })
    SVR-->>FS1: on('pointIncrease', updatedPlayer1)
    SVR-->>FS2: on('pointIncrease', updatedPlayer1)
    FS1->>P1: Displays "Player 1 won!" Dialog
    FS2->>P2: Displays "Player 1 won!" Dialog
```

---

## 📦 Package & Dependency Guide

The project dependencies defined in [`pubspec.yaml`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/pubspec.yaml) were deliberately selected for specific architectural advantages:

| Package | Version Constraint | Why Used? | How Used in Code? |
|---|---|---|---|
| **`flutter`** | `SDK: flutter` | Core framework providing UI rendering engine, widget library, and reactive framework. | Inherited throughout `lib/`. Root entrypoint initialized in [`main.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/main.dart). |
| **`socket_io_client`** | `^3.1.6` | Provides full WebSocket transport support compatible with Node.js `socket.io` server. | Implemented as a Singleton in [`socket_client.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/resources/socket_client.dart) and consumed in [`socket_methods.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/resources/socket_methods.dart). |
| **`provider`** | `^6.1.5+1` | Light-weight, efficient state management recommended by the Flutter team. | Wraps application root (`ChangeNotifierProvider`) managing [`RoomDataProvider`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/provider/room_data_provider.dart). |
| **`cupertino_icons`** | `^1.0.8` | Supplies iOS SF-style default icon assets for cross-platform visual consistency. | Included as default asset dependency. |
| **`flutter_lints`** | `^6.0.0` | Enforces standard Dart static code quality and formatting rules during compilation. | Activated in `analysis_options.yaml`. |

---

## 📂 Directory & Project Structure

```
frontend/
├── .gitignore                      # Git exclusion specs
├── analysis_options.yaml           # Linter rules & analyzer options
├── frontend.iml                    # IntelliJ / Android Studio module metadata
├── pubspec.yaml                    # Package manifest & assets setup
├── pubspec.lock                    # Locked dependency version tree
├── README.md                       # 10000X Comprehensive Documentation
├── android/                        # Android native project files
├── ios/                            # iOS native project files
├── web/                            # Web platform entry files
├── macos/                          # macOS native platform wrapper
├── linux/                          # Linux native platform wrapper
├── windows/                        # Windows native platform wrapper
├── test/
│   └── widget_test.dart            # Basic widget sanity tests
└── lib/                            # Application Source Code
    ├── main.dart                   # Main application entry point
    ├── models/
    │   └── player.dart             # Player data model with serialization
    ├── provider/
    │   └── room_data_provider.dart # Centralized state provider (ChangeNotifier)
    ├── resources/
    │   ├── game_methods.dart       # Win condition algorithm & board reset
    │   ├── socket_client.dart      # Singleton Socket.IO connection manager
    │   └── socket_methods.dart     # Socket listener & emitter methods
    ├── responsive/
    │   └── responsive.dart         # Responsive layout wrapper (ConstrainedBox)
    ├── screens/
    │   ├── create_room_screen.dart # Screen for creating a game room
    │   ├── game_screen.dart        # Active game screen (Lobby / Board / Scoreboard)
    │   ├── join_room_screen.dart   # Screen for joining a game room
    │   └── main_menu_screen.dart   # Landing main menu screen
    ├── utils/
    │   ├── color.dart              # Global design color constants
    │   └── utils.dart              # UI helper dialogs & SnackBars
    ├── views/
    │   ├── scoreboard.dart         # Live scoreboard widget
    │   ├── tictactoeboard.dart     # Interactive 3x3 grid widget
    │   └── waiting_lobby.dart      # Shareable Room ID waiting screen
    └── widgets/
        ├── custom_button.dart      # Custom full-width rounded button
        ├── custom_text.dart        # Custom text with glowing shadows
        └── custom_textfield.dart   # Custom text input with glowing border
```

---

## 🔬 Comprehensive Codebase & File-by-File Breakdown

### 🚀 Core Entrypoint (`lib/main.dart`)

**File Path**: [`lib/main.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/main.dart)

#### Purpose & Explanation
The main entry point initializes the Flutter binding context, eagerly instantiates the single WebSocket client instance via `SocketClient.instance`, wraps the application with a `ChangeNotifierProvider<RoomDataProvider>`, sets the dark theme with custom `bgColor`, and registers the app's route table.

#### Code Snippet Highlight:
```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SocketClient.instance; // Instantiates Singleton socket connection early

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => RoomDataProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: bgColor),
        home: const MainMenuScreen(),
        routes: {
          MainMenuScreen.routeName: (context) => const MainMenuScreen(),
          CreateRoomScreen.routeName: (context) => const CreateRoomScreen(),
          JoinRoomScreen.routeName: (context) => const JoinRoomScreen(),
          GameScreen.routeName: (context) => const GameScreen(),
        },
      ),
    );
  }
}
```

---

### 👤 Data Models (`lib/models/player.dart`)

**File Path**: [`lib/models/player.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/models/player.dart)

#### Purpose & Explanation
Represents a player in a game room. Tracks their nickname, unique WebSocket ID (`socketID`), accumulated match points (`points`), and assigned symbol (`playerType`: `'X'` for Player 1, `'O'` for Player 2). Includes JSON serialization methods (`toMap`, `fromMap`, `toJson`, `fromJson`) and immutability helper `copyWith`.

#### Properties:
- `nickname` (`String`): Display name entered by user.
- `socketID` (`String`): Socket ID assigned by the backend.
- `points` (`double`): Total match score.
- `playerType` (`String`): Grid symbol (`'X'` or `'O'`).

---

### 🧠 State Management (`lib/provider/room_data_provider.dart`)

**File Path**: [`lib/provider/room_data_provider.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/provider/room_data_provider.dart)

#### Purpose & Explanation
Acts as the single source of truth for the active game session state. Extends `ChangeNotifier` to reactively notify UI consumers whenever room details, player scores, or board grid choices update.

#### Key State Variables:
- `_roomData` (`Map<String, dynamic>`): Contains backend room metadata (e.g. `_id`, `turn`, `isJoin`, `occupancy`).
- `_player1` & `_player2` (`Player`): Instances of `Player` representing participants.
- `_displayElements` (`List<String>`): 9-element list initialized to `['', '', '', '', '', '', '', '', '']`.
- `_filledBoxes` (`int`): Count of played grid positions (0 to 9).

#### Key Mutator Methods:
- `updateRoomData(Map<String, dynamic> data)`: Overwrites room map and calls `notifyListeners()`.
- `updatePlayer1(Map<String, dynamic> player1Data)`: Parses map into `Player` model and notifies listeners.
- `updatePlayer2(Map<String, dynamic> player2Data)`: Parses map into `Player` model and notifies listeners.
- `updateDisplayElements(int index, String choice)`: Sets grid symbol at index and increments `_filledBoxes`.
- `setFilledBoxesTo0()`: Resets box counter on new round.

---

### 🔌 Socket Network Layer

#### 1. Singleton Socket Client ([`lib/resources/socket_client.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/resources/socket_client.dart))
Ensures only one Socket.IO connection is initialized.
```dart
class SocketClient {
  IO.Socket? socket;
  static SocketClient? _instance;

  SocketClient._internal() {
    socket = IO.io('http://localhost:3000', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });
    socket!.connect();
  }

  static SocketClient get instance {
    _instance ??= SocketClient._internal();
    return _instance!;
  }
}
```

#### 2. Socket Event Dispatcher ([`lib/resources/socket_methods.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/resources/socket_methods.dart))
Encapsulates all WebSocket emits and incoming event listeners:
- **`createRoom(nickname)`**: Emits `createRoom` event to server.
- **`joinRoom(nickname, roomId)`**: Emits `joinRoom` with game ID.
- **`createRoomSuccessListener(context)`**: Listens for `createRoomSuccess`, updates provider room data, and navigates to `/game`.
- **`joinRoomSuccessListener(context)`**: Listens for `joinRoomSuccess`, updates provider, and navigates to `/game`.
- **`updatePlayersStateListener(context)`**: Listens for `updatePlayers` broadcast and updates `Player 1` & `Player 2` in state.
- **`tapGrid(index, roomId, displayElements)`**: Checks if selected box is empty before emitting `tap`.
- **`tappedListener(context)`**: Listens for `tapped` event, updates display array, room turn state, and triggers `GameMethods().checkWinner()`.
- **`pointIncreaseListener(context)`**: Updates player points on win event.
- **`endGameListener(context)`**: Displays match winner dialog and resets navigation stack.

---

### 🧮 Game Mechanics & Rules (`lib/resources/game_methods.dart`)

**File Path**: [`lib/resources/game_methods.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/resources/game_methods.dart)

#### Purpose & Explanation
Contains client-side validation logic to check victory or draw status after each move. When a winning line is detected, it triggers a game dialog and emits the `winner` event to the backend server to record points.

---

### 📐 Responsive Engine (`lib/responsive/responsive.dart`)

**File Path**: [`lib/responsive/responsive.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/responsive/responsive.dart)

#### Purpose & Explanation
Provides cross-platform responsiveness by wrapping screen layouts in a centered `ConstrainedBox` with `maxWidth: 600`. This prevents UI elements from stretching awkwardly on widescreen displays, desktop monitors, or tablets.

---

### 🖥 Screen Controllers (`lib/screens/`)

1. **[`main_menu_screen.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/screens/main_menu_screen.dart)**: Initial landing screen offering options to either "Create Room" or "Join Room".
2. **[`create_room_screen.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/screens/create_room_screen.dart)**: Input screen for host nickname. Attaches `createRoomSuccessListener` in `initState`.
3. **[`join_room_screen.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/screens/join_room_screen.dart)**: Form accepting Nickname & Game Room ID. Attaches `joinRoomSuccessListener`, `ErrorOccuredListener`, and `updatePlayersStateListener`.
4. **[`game_screen.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/screens/game_screen.dart)**: Dynamic root game screen. If `roomData['isJoin']` is `true` (waiting for Player 2), it renders `WaitingLobby()`. Once Player 2 joins (`isJoin == false`), it switches to `SafeArea` displaying `Scoreboard()`, `TicTacToeBoard()`, and active turn status text.

---

### 👁 Game Component Views (`lib/views/`)

1. **[`scoreboard.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/views/scoreboard.dart)**: Displays player nicknames and live scores side-by-side using `RoomDataProvider`.
2. **[`tictactoeboard.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/views/tictactoeboard.dart)**:
   - Renders a 3x3 grid using `GridView.builder`.
   - Wraps board in an `AbsorbPointer` where `absorbing = roomData['turn']['socketID'] != socketClient.id`. This enforces turn-locking by ignoring tap inputs when it's not the user's turn.
   - Applies glowing box shadows: Red glow for `'X'`, Blue glow for `'O'`.
3. **[`waiting_lobby.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/views/waiting_lobby.dart)**: Shown to room creator while waiting for Player 2. Displays the generated Room ID in a read-only `CustomTextField` for easy copying.

---

### 🎨 Custom UI Widgets & Design Primitives

- **[`lib/utils/color.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/utils/color.dart)**: Defines global background color constant `bgColor = Color.fromRGBO(16, 13, 34, 1)`.
- **[`lib/utils/utils.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/utils/utils.dart)**: Helper functions `ShowSnackBar()` and `showGameDialog()` (Alert dialog with "Play Again" button that clears the board).
- **[`lib/widgets/custom_button.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/widgets/custom_button.dart)**: Reusable full-width `ElevatedButton` with blue background, elevation, and rounded borders.
- **[`lib/widgets/custom_text.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/widgets/custom_text.dart)**: Reusable `Text` widget supporting custom font sizes and shadow arrays.
- **[`lib/widgets/custom_textfield.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/widgets/custom_textfield.dart)**: Reusable `TextField` styled with container box shadows and `bgColor` fill.

---

## 📡 Socket.IO Event & Protocol Specification

The frontend interacts with the Node.js backend using the following WebSocket event specifications:

| Event Name | Direction | Payload Example | Description |
|---|---|---|---|
| `createRoom` | Client $\rightarrow$ Server | `{"nickname": "Alice"}` | Sent by host to create a room session. |
| `createRoomSuccess` | Server $\rightarrow$ Client | `{ "_id": "60d5ec...", "occupancy": 1, ... }` | Confirms room creation and sends room data. |
| `joinRoom` | Client $\rightarrow$ Server | `{"nickname": "Bob", "roomId": "60d5ec..."}` | Sent by guest to join an existing room. |
| `joinRoomSuccess` | Server $\rightarrow$ Client | `{ "_id": "60d5ec...", "occupancy": 2, ... }` | Confirms guest join success. |
| `updatePlayers` | Server $\rightarrow$ Client | `[ { "nickname": "Alice", ... }, { "nickname": "Bob", ... } ]` | Broadcasts updated player list to room. |
| `updateRoom` | Server $\rightarrow$ Client | `{ "_id": "60d5ec...", "isJoin": false, ... }` | Broadcasts updated room state (e.g. `isJoin` status). |
| `tap` | Client $\rightarrow$ Server | `{"index": 4, "roomId": "60d5ec..."}` | Transmits grid tap index to server. |
| `tapped` | Server $\rightarrow$ Client | `{"index": 4, "choice": "X", "room": {...}}` | Broadcasts confirmed grid move & updated turn. |
| `winner` | Client $\rightarrow$ Server | `{"winnerSocketId": "socket_123", "roomId": "..."}` | Emitted by client when win condition met. |
| `pointIncrease` | Server $\rightarrow$ Client | `{"nickname": "Alice", "points": 1.0, ...}` | Broadcasts updated score for winning player. |
| `endGame` | Server $\rightarrow$ Client | `{"nickname": "Alice", ...}` | Broadcasts match win & game termination. |
| `errorOccurred` | Server $\rightarrow$ Client | `"Room not found!"` | Transmits error message string. |

---

## ⚡ Win Condition Algorithm & Turn Control Matrix

### Grid Representation & Indexing

The 3x3 Tic-Tac-Toe grid is mapped into a 1D array of 9 string elements:

```
 Grid Representation          Index Mapping
     |     |                     0 | 1 | 2
-----+-----+-----               ---+---+---
     |     |                     3 | 4 | 5
-----+-----+-----               ---+---+---
     |     |                     6 | 7 | 8
```

### Win Validation Logic (`lib/resources/game_methods.dart`)

`checkWinner()` evaluates 8 linear winning vectors:

```dart
// 1. Horizontal Rows: (0,1,2), (3,4,5), (6,7,8)
if (display[0] == display[1] && display[0] == display[2] && display[0] != '') winner = display[0];
if (display[3] == display[4] && display[3] == display[5] && display[3] != '') winner = display[3];
if (display[6] == display[7] && display[6] == display[8] && display[6] != '') winner = display[6];

// 2. Vertical Columns: (0,3,6), (1,4,7), (2,5,8)
if (display[0] == display[3] && display[0] == display[6] && display[0] != '') winner = display[0];
if (display[1] == display[4] && display[1] == display[7] && display[1] != '') winner = display[1];
if (display[2] == display[5] && display[2] == display[8] && display[2] != '') winner = display[2];

// 3. Diagonals: (0,4,8), (2,4,6)
if (display[0] == display[4] && display[0] == display[8] && display[0] != '') winner = display[0];
if (display[2] == display[4] && display[2] == display[6] && display[2] != '') winner = display[2];

// 4. Draw Check:
else if (filledBoxes == 9) {
  showGameDialog(context, 'Draw');
}
```

### Client-Side Turn Locking Mechanism

In [`tictactoeboard.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/views/tictactoeboard.dart), out-of-turn interactions are blocked using Flutter's `AbsorbPointer`:

```dart
AbsorbPointer(
  absorbing: roomDataProvider.roomData['turn']['socketID'] != socketmethods.socketClient.id,
  child: GridView.builder( ... ),
)
```
When `absorbing` is `true`, user touch gestures on the board grid are ignored.

---

## 🛠 Setup, Installation & Running Locally

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.12.2`)
- [Dart SDK](https://dart.dev/get-started) (`>= 3.12.2`)
- Active Socket.IO Server running locally (default: `http://localhost:3000`)

### 1. Clone & Install Dependencies

```bash
cd frontend
flutter pub get
```

### 2. Configure Backend Connection URL

If running on physical devices or emulators, update the WebSocket server URL in [`lib/resources/socket_client.dart`](file:///Users/macbook/FlutterProjects/2-TicTacToe/frontend/lib/resources/socket_client.dart):

- **iOS Simulator / Desktop**: `http://localhost:3000`
- **Android Emulator**: `http://10.0.2.2:3000`
- **Physical Device**: `http://<YOUR_LOCAL_IP>:3000` (e.g., `http://192.168.1.50:3000`)

```dart
socket = IO.io('http://YOUR_SERVER_IP:3000', <String, dynamic>{
  'transports': ['websocket'],
  'autoConnect': false,
});
```

### 3. Run Application

#### Desktop / macOS:
```bash
flutter run -d macos
```

#### Chrome / Web:
```bash
flutter run -d chrome
```

#### Android / iOS Emulator:
```bash
flutter run
```

---

## 🛡 Best Practices & Quality Assurance

- **State Separation**: Business logic and network listeners are completely separated from UI render methods using `Provider`.
- **Resource Management**: Controllers (`TextEditingController`) are properly disposed in screen `dispose()` routines to avoid memory leaks.
- **Null Safety**: Implements standard Dart 3 sound null safety with explicit model parsing.
- **Static Analysis**: Verified clean using `flutter analyze`.

---

<p align="center">
  Crafted with ❤️ for high-performance real-time multiplayer gaming in Flutter.
</p>
