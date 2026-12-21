# Card War 🃏 — iOS

A simple "War" card game for iPhone, written in **Swift + UIKit with a Storyboard** (landscape only).
All three screens, their layout (Auto Layout), the segues and the outlets/actions are built in `Main.storyboard`.

## Demo video
▶️ **[Watch the demo video](demo/CardWar_demo.mp4)** (`demo/CardWar_demo.mp4`)

## Screens

### 1. Menu
- First launch shows an **Insert name** button. The name is saved (UserDefaults), and from then on the screen just shows **"Hi &lt;name&gt;"**.
- On every app opening the device location is sampled once (Core Location). After the first location arrives, location updates are stopped.
- Longitude east of **34.817549168324334** → you play on the **East Side**, otherwise on the **West Side**. Your side is highlighted.
- The **START** button appears only when both a name and a location exist.

### 2. Game
- No buttons — the game starts automatically.
- The player sits on the side found by the location (West = left, East = right), the PC on the other side.
- Every **5 seconds** both cards flip and show new cards, stay open **3 seconds**, then flip back.
- Each card's strength is its rank (2 … 10, J, Q, K, A). The stronger card gets a point; equal cards are ignored.
- After **10 rounds** the game moves to the result page.

### 3. Result
- Shows the winner and the score. On a tie, **the house (PC) wins**.
- **BACK TO MENU** returns to the first page.

## Project structure
```
CardWar/
├── Main.storyboard  Navigation Controller -> Menu -> Game -> Result
│                    segues: "showGame", "showResult", unwind "unwindToMenu"
├── App/             AppDelegate, SceneDelegate (loads Main.storyboard)
├── Models/          Card, Deck, PlayerSide
├── Managers/        GameManager (game logic), LocationManager (Core Location), NameStorage (UserDefaults)
├── Controllers/     MenuViewController, GameViewController, ResultViewController (@IBOutlet / @IBAction)
└── Assets.xcassets  52 card images + card back, globe images, app icon
```

## Running
1. Open `CardWar.xcodeproj` in Xcode (16 or newer).
2. Pick an iPhone simulator and press **Run** (⌘R).
3. Allow location access.
4. To test both sides, set a fake location in the simulator: **Features → Location → Custom Location…**
   - East example: latitude `31.77`, longitude `35.21` (Jerusalem)
   - West example: latitude `32.08`, longitude `34.78` (Tel Aviv)
