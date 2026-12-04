# JS 自訂與替換元素完整說明

本遊戲是以原生 ES Modules、Three.js 與 Canvas API 製作。以下說明專案中可以直接替換或自行調整的角色、服裝、滑板、場景、敵人、道具、貼圖、音效與音樂。

## 1. 開始之前

1. 不要直接雙擊 `index.html`。瀏覽器載入 ES Modules、glTF/FBX 模型或文字檔時可能因跨來源規則而失敗。
2. 從專案根目錄啟動本機伺服器，例如：
   ```bash
   npx serve .
   ```
   然後開啟終端機顯示的網址。
3. 替換檔案後，通常需要重新整理瀏覽器；若瀏覽器使用舊快取，可使用 `Ctrl + F5` 強制重新載入。
4. 程式內的資產路徑大多從專案根目錄開始，例如 `./assets/...`、`./example_models/...`。
5. 最後請保留檔案授權資訊，特別是模型、音樂、字型與貼圖的授權條款。

---

## 2. 快速替換總覽

| 想替換的元素 | 修改位置 | 建議格式／型態 |
| :--- | :--- | :--- |
| 玩家角色模型 | `js/player.js` 的 `PLAYER_MODEL_URL` | GLB / glTF |
| 玩家動作與骨架設定 | `js/character-rigs.js`、`js/player.js` | 修改骨架座標與綁定規則 |
| 玩家追逐者／死神騎士 | `js/player.js` 的 `MONSTER_MODEL_URL` 和 `MONSTER_TEXTURE_DIR` | FBX |
| Boss 橘色鐵骸機兵 | `js/bosses.js` 的 `robot-expressive.glb` 路徑 | GLB / glTF |
| 天眼／無人機與小怪 | `js/bosses.js` 的 `enemy-flying.glb` 路徑 | GLB / glTF |
| 玩家服裝外觀 | `js/outfits.js` 的 `OUTFITS` | 程序化產生的 3D 部件 |
| 玩家服裝選單與售價 | `js/config.js` 的 `CHARACTER_LOOKS` | JavaScript 陣列物件 |
| 滑板實體模型 | `js/skateboard.js` 的 `BOARD_URL` | GLB / glTF |
| 滑板板底圖案 | `js/skateboard.js` 的 `DECK_ART` | Canvas 2D 程序繪製 |
| 滑板選項與售價 | `js/config.js` 的 `BOARD_LOOKS` | JavaScript 陣列物件 |
| 場景配色主題 | `js/config.js` 的 `SCENE_LOOKS` | JavaScript 陣列物件 |
| 場景建築、招牌與植栽 | `js/japan-scene.js`、`js/japan-textures.js` | Three.js 程序化物件 |
| 軌道、地面、列車貼圖 | `js/textures.js`、`js/scene.js` | CanvasTexture 或修改材質參數 |
| 障礙物與列車造型 | `js/world.js`、`js/scene.js` | Three.js 稍改幾何或材質 |
| 路邊道具造型 | `js/world.js` 的 `buildPowerupModel()` | Three.js 程序化幾何 |
| 玩家裝備特效 | `js/player.js` 的 `powerupGear` | Three.js 程序化幾何／材質 |
| 背景音樂 | `js/music.js` 的 `TRACKS` | MP3、OGG 或瀏覽器可播放格式 |
| 戰鬥與太刀取樣 | `js/audio.js` 的 `SAMPLE_URLS` | MP3 或 OGG |
| 女聲／男聲配音 | `js/audio.js` 的 `VOICE_LINES` | MP3 |
| 換裝縮圖 | `assets/ui/wardrobe/` | PNG，建議透明背景 |
| 身體貼圖（遊戲內上傳） | 換裝面板「進階：自訂身體貼圖」 | PNG 或 JPG |
| 遊戲速度、車道與難度 | `js/config.js` | JavaScript 常數／物件 |

---

## 3. 替換玩家角色

玩家模型目前由 `js/player.js` 載入：

```js
export const PLAYER_MODEL_URL = './example_models/player/player.glb';
export const PLAYER_HEIGHT = 1.9;
```

### 替換步驟

1. 將新模型放入 `example_models/player/` 或任何其他資料夾。
2. 修改 `PLAYER_MODEL_URL` 指向模型檔案。
3. 確認模型正面朝向 `+Z`。若角色面向方向相反，可在讀取後修改模型或調整 `characterModel.rotation.y`。
4. 保持角色腳底約位於 `y = 0`；`normalizeModel()` 會自動縮放到 `PLAYER_HEIGHT`，並校正水平與腳底位置。
5. 模型需要足夠清楚的材質與頂點資訊，以便遊戲自動產生骨架綁定。

推薦使用 GLB：

- 單一檔案較容易載入。
- 儘量內嵌貼圖，不要只保留外部相對貼圖參照。
- 建議先保留最簡單的角色網格，確認載入後再加入配件、髮型與武器。
- 若模型超過數萬頂點，應先於 Blender 等工具降面與最佳化材質。

### 重新綁定骨架

本專案不是純動畫播放器，而會使用程序化骨架控制跑步、跳躍、下滑與特技。因此替換模型後可能需要調整：

- `js/character-rigs.js` 中的 `PLAYER_RIG`
- `js/player.js` 中的 `PLAYER_HEIGHT` 與 `CHARACTER_PIVOT`
- `js/player.js` 中的武器分割邏輯
- `js/outfits.js` 中的身體遮蔽與服裝掛點

若新模型骨架位置與現有模型差異很大，只替換檔案不一定會維持正確姿勢。最可靠的方式是讓新模型的相對關節高度與目前的 `PLAYER_RIG` 接近。

---

## 4. 自訂玩家貼圖

遊戲已內建玩家貼圖上傳功能：

1. 開啟「換裝」面板。
2. 展開「進階：自訂身體貼圖」。
3. 選擇 PNG 或 JPG。
4. 圖片會透過 `THREE.CanvasTexture` 即時套用到角色的身體網格。

程式位置是 `js/ui.js`：

```js
const texture = new THREE.CanvasTexture(img);
texture.flipY = false;
material.map = texture;
```

實際限制：

- 只套用到角色身體網格，不取代服裝的自訂 3D 部件。
- 圖片會套用到現有 UV；貼圖方向與內容取決於原始角色模型的 UV 排列。
- 若貼圖上下顛倒，可把 `texture.flipY` 改成 `true` 測試。
- 上傳內容只在目前瀏覽器工作階段使用，不會自動寫成專案資產。
- 若要永久變更所有玩家，可以替換原始 GLB 內的貼圖，或在載入時修改材質。

若貼圖經常出現無法套用，請確認：

- 圖片是否為有效 PNG／JPG。
- 模型網格是否已載入完成。
- 原始材質是否被服裝模型的 index override 或額外網格遮蔽。

---

## 5. 新增或替換服裝

服裝不是單純的貼圖顏色，而是由 `js/outfits.js` 程序化建立的立體部件，例如：

- 上衣、袖子與領口
- 袴／裙擺／護甲
- 頭巾、斗笠、面罩
- 圍巾、腰帶與蝴蝶結
- 鎧甲與鍬形兜

服裝清單在 `js/config.js`：

```js
export const CHARACTER_LOOKS = [
    { id: 'runner', name: '夜叉戰衣', cost: 0, desc: '原本的漆黑緊身戰衣。' },
    { id: 'ronin', name: '浪人羽織', cost: 150, desc: '藍染麻葉紋和風服裝。' }
];
```

實際服裝定義在 `js/outfits.js` 的 `OUTFITS`：

```js
{
    id: 'runner',
    name: '夜叉戰衣',
    cost: 0,
    desc: '原本的漆黑緊身戰衣。',
    build: () => []
}
```

新增服裝時，至少要同步修改：

1. `CHARACTER_LOOKS` 中的選項、名稱、售價與描述。
2. `OUTFITS` 中的 `id`、遮蔽規則與立體部件。
3. `assets/ui/wardrobe/` 中的縮圖，例如 `outfit-newid.png`。

縮圖名稱由 `js/ui.js` 自動組成：

```js
character: (id) => `./assets/ui/wardrobe/outfit-${id}.png`
```

因此縮圖檔名必須與服裝 `id` 一致。

### 隱藏被服裝遮住的身體

`OUTFITS` 可使用 `hide` 規則，避免身體緊身衣或皮膚從服裝縫隙中穿出：

- `bones`：要處理的骨骼名稱。
- `yMin`／`yMax`：局部 Y 坐標範圍。
- `outer`：限制只處理身體外側。

`bodyIndexFor()` 已負責移除完全被服裝遮住的三角形，新增新服裝時應套用現有的 `HIDE_*` 常數或新增對應規則。

---

## 6. 替換追逐者與 Boss 模型

### 玩家後方追逐者

追逐者的主要模型設定位於 `js/player.js`：

```js
const MONSTER_MODEL_URL =
    './example_models/death/source/Horsemen_Sketchfab_1.fbx';
const MONSTER_TEXTURE_DIR =
    './example_models/death/textures/';
```

貼圖目前依網格材質名稱對應：

```js
const partTextures = {
    Binky_Mat: 'Horse',
    Death_Mat: 'Hunter',
    Sickle_Mat1: 'Sickle'
};
```

即對應：

- `Horse_Color.png`
- `Horse_Normal.png`
- `Horse_Emmisive.png`
- `Hunter_Color.png`
- `Hunter_Normal.png`
- `Hunter_Emmisive.png`
- `Sickle_Color.png`
- `Sickle_Normal.png`
- `Sickle_Emmisive.png`

貼圖檔名或材質名稱若不相符，該部位會改用預設發光材質。若替換成新 FBX，也請確認骨架與 `MONSTER_RIG` 規則相容。

若模型載入失敗，遊戲會保留內建的追逐者剪影，避免整局崩潰。

### Boss 模型

`js/bosses.js` 預設載入：

```js
loader.loadAsync('./assets/models/robot-expressive.glb');
loader.loadAsync('./assets/models/enemy-flying.glb');
```

- `robot-expressive.glb` 作為鐵骸機兵／巨像。
- `enemy-flying.glb` 作為天眼母艦、護衛與無人機小怪。

替換前請先確認：

- 模型為 glTF 2.0 GLB。
- `prepareMaterials()` 能找到或複製材質。
- 鐵骸機兵若保留動畫，`actions` 的動畫 clip 名稱應包含 `Jump`、`Punch`、`Death` 等，否則可由遊戲選擇其他現有動畫。
- 天眼母艦與無人機不一定需要動畫，程式也能直接旋轉、縮放與移動整個 Group。

兩個模型載入失敗時，遊戲會分別退回已內建的程序化模型或鐵骸 Boss。

---

## 7. 替換滑板與滑板板底

滑板實體模型位於：

```js
const BOARD_URL = './assets/models/skateboard/board.glb';
```

預設模型長軸沿 `Z` 軸、輪子底部約為 `y = 0`。載入後會旋轉 `Y` 軸並套用縮放，因此替換模型時應先用 0.81 公尺左右的原始尺寸測試。

`js/skateboard.js` 會依物件名稱識別：

- `Deck_Graphic`：套用板底圖案。
- `Wheels`：套用輪子顏色。

若替換 GLB 使用了不同物件名稱，可修改這兩個字串。

板底圖案在 `DECK_ART`，每個方法接收：

```js
g       // CanvasRenderingContext2D
w, h    // 1024 × 256 畫布
```

新增樣式時需要：

1. 在 `DECK_ART` 增加方法，例如 `ocean(g, w, h)`。
2. 在 `WHEEL_TINT` 增加輪子顏色。
3. 在 `BOARD_LOOKS` 增加選項。
4. 在 `assets/ui/wardrobe/` 增加 `board-${id}.png` 縮圖。

縮圖由 `js/ui.js` 自動組成：

```js
board: (id) => `./assets/ui/wardrobe/board-${id}.png`
```

---

## 8. 自訂場景配色

場景主題設定在 `js/config.js` 的 `SCENE_LOOKS`：

```js
palette: {
    sky: 0xcfe9ff,
    fog: 0xcfe9ff,
    ground: 0xc7d3a0,
    road: 0xf1ebe2,
    rail: 0xc5ced3,
    foliage: [0x3c985b, 0x70b74d, 0x2d7950],
    buildings: [0xd9785f, 0xe3b07c, 0x6f97ab]
}
```

每個場景至少應包含：

- `sky`、`skyTop`
- `fog`、`fogNear`、`fogFar`
- `ground`、`road`、`marking`、`edge`
- `rail`、`sleeper`
- `trunk`、`planter`、`foliage`
- `lamp`、`lampGlow`、`lampIntensity`
- `window`、`windowGlow`、`windowIntensity`
- `buildings`
- `train`、`trainTrim`、`trainFront`

修改後的配色會套用到場景、列車、燈光與部分貼圖；仍會依距離與不同區段產生漸層或變化。

新增場景時，同時新增：

1. `SCENE_LOOKS` 中的場景物件與 `id`。
2. 場景選單所需的解鎖／價格資料。
3. `savedData.unlockedScenes` 可容許的新場景 `id`。

---

## 9. 自訂場景建築與貼圖

場景目前主要是程序化內容，不是外部場景檔：

- `js/japan-scene.js`：町家、雜居大樓、鳥居、塔、燈籠、招牌、樹木與霓虹物件。
- `js/japan-textures.js`：外牆、瓦片、招牌、紙燈籠、販賣機與橫幅的 Canvas貼圖。
- `js/textures.js`：砂石、軌道、磚牆、屋頂、列車塗裝、條紋與廣告牌貼圖。
- `js/scene.js`：相機、燈光、霧、軌道循環、場景區段與共享幾何／材質。

常用替換方式：

- 修改 `japan-textures.js` 中的 `create*Texture()` 來替換程式繪製的貼圖。
- 修改 `japan-scene.js` 中的 `SIGN_WORDS`、`BANNER_WORDS` 或建築顏色陣列。
- 修改 `textures.js` 中的 `TRAIN_LIVERIES` 來新增列車塗裝。
- 修改 `scene.js` 中的共享幾何與材質來快速調整整體列車、金幣或障礙物外觀。

`TRAIN_LIVERIES` 範例：

```js
export const TRAIN_LIVERIES = [
    { side: 0x278b98, trim: 0xd7e9e9, front: 0x164f5b },
    { side: 0xe44e45, trim: 0xffe3cf, front: 0x74333a }
];
```

新增塗裝後會由列車產生器隨機選用。

不要把貼圖檔直接放進資料夾後就期待自動載入；除非程式增加了載入器，否則必須在對應的 `create*Texture()` 或 `TextureLoader` 中明確指定。

---

## 10. 自訂障礙物、列車、金幣與道具

### 障礙物

障礙物在 `js/world.js` 的 `createObstacle(type, lane, worldDistance)` 建立。

支援或可調整的類型包括：

- `low`：矮障礙物，需要跳躍或彈跳。
- `block`：完整方塊。
- `overhead`：需下滑避開的橫桿。
- `sign`：招牌。
- `arch`：拱門或高架結構。

調整幾何、顏色與碰撞尺寸時，請同時檢查：

- `world.js` 中碰撞判定的高度／深度／寬度。
- `scene.js` 中共同障礙物材質。
- `textures.js` 中條紋、警示燈與貼圖。

只改外觀但保留碰撞範圍相同，風險較低。

### 列車

列車由 `js/world.js` 建立並使用 `js/scene.js` 的共享幾何與材質。

可調整項目包括：

- 車身、車頂、車窗與車輪幾何。
- 兩側塗裝與前臉顏色。
- 車頂坡道與警示條紋。
- 移動速度、生成頻率與掃道邏輯。

建議先調整材質與比例，再調整碰撞長度；長度不匹配會導致角色提前或延後撞上列車。

### 金幣

金幣幾何與材質由 `js/scene.js` 定義，主要可改：

- 外環形狀與厚度。
- 顏色、金屬度與發光感。
- 遊戲內旋轉速度。
- 生成高度與軌跡。

### 路邊道具

拾取道具由 `js/world.js` 的 `buildPowerupModel(type)` 建立：

- `jetpack`
- `shoes`
- `board`
- `magnet`
- `surfboard`

可以替換每個分支內的幾何、顏色、縮放與發光圓環。但若改變道具 `type` 字串，請同步更新商店、庫存、鍵盤或觸控按鍵與 `config.js` 的相關設定。

裝備到角色身上的噴射背包、彈跳鞋、盾牌與磁鐵則在 `js/player.js` 的 `powerupGear` 區塊。

---

## 11. 自訂特效與戰鬥元素

以下檔案可調整視覺與戰鬥效果：

- `js/combat.js`：攻擊判定、敵人生成、Boss 狀態與技能效果。
- `js/combat-fx.js`：揮刀、受擊、墨痕、死亡印章等特效。
- `js/particles.js`：粒子數量、速度、生命時間與顏色。
- `js/comic.js`：漫畫後製濾鏡與螢幕效果。
- `js/stunt-ui.js`：特技桿、提示與比賽 UI。
- `js/combat-ui.js`：Boss 血條、警告、HUD 與技能選擇。

替換視覺特效時應先從材質／顏色／粒子參數修改，再調整碰撞或攻擊判定。

---

## 12. 自訂遊戲數值

`js/config.js` 集中管理許多重要參數：

```js
LANE_SPACING          // 三條軌道間距
SEGMENT_LENGTH        // 道路片段長度
RUN_SPEED             // 初始跑速
MAX_RUN_SPEED         // 最大跑速
RUN_ACCELERATION      // 加速量
SPAWN_LOOKAHEAD       // 道具／障礙物提前生成距離
DESPAWN_BEHIND        // 背後多少距離後回收物件
DIFFICULTY_RAMP_DISTANCE // 難度升到最高所需距離
CAMERA_FOLLOW         // 第三人稱鏡頭距離與高度
JETPACK_*             // 噴射背包高度與過渡時間
ITEM_COSTS            // 商店價格
UPGRADE_DEFINITIONS   // 永久升級
ACHIEVEMENTS          // 成就
MYSTERY_REWARDS       // 神秘盲盒獎勵
TRICKS                // 空中特技分數與時間
GRIND_TRICKS          // 特技桿招式與關卡
GRIND_QTE             // 特技判定難度
```

這些數值會直接影響平衡與碰撞，建議一次只調整一組，並在桌面與手機兩種解析度下測試。

---

## 13. 替換背景音樂

背景音樂設定在 `js/music.js`：

```js
export const TRACKS = [
    {
        file: './assets/music/plus-vibe.mp3',
        title: 'PLUS VIBE',
        artist: 'LXNGVX, DJ FKU, Skorde'
    }
];
```

新增音樂：

1. 將檔案放進 `assets/music/`。
2. 在 `TRACKS` 最後新增一個物件。
3. 填寫檔案路徑、曲名與藝術家。
4. 確保瀏覽器支援檔案格式，`.mp3` 相容性最高。

清除整個 `TRACKS` 陣列後，遊戲會改為使用 `audio.js` 的內建合成 BGM。若有一首音樂載入失敗，程式會嘗試下一首。

---

## 14. 替換戰鬥與太刀音效

外部音效由 `js/audio.js` 的 `SAMPLE_URLS` 載入：

```js
const SAMPLE_URLS = {
    droneShot: './assets/sounds/enemy_attack.ogg',
    droneDie: './assets/sounds/enemy_destroy.ogg',
    metalHit: './assets/sounds/enemy_hurt.ogg',
    blaster: './assets/sounds/blaster.ogg',
    swing1: './assets/sounds/katana/swing1.mp3'
};
```

替換相同檔名即可保留事件連結。若改成不同檔名，要同步更新：

- `SAMPLE_URLS` 的 key。
- `playSample()` 呼叫該 key 的位置。

現有取樣分成：

- 無人機與 Blaster 音效：`assets/sounds/*.ogg`
- 太刀揮擊、命中、擊殺與收刀：`assets/sounds/katana/*.mp3`
- 日文配音：`assets/sounds/voice/f/*.mp3` 或 `assets/sounds/voice/m/*.mp3`

若取樣解碼失敗，遊戲會透過 Web Audio API 自動合成後備音效。

配音檔案名稱由 `VOICE_LINES` 定義：

```js
const VOICE_LINES = {
    iaiCharge: ['iai_charge'],
    iaiDraw: ['iai_draw1', 'iai_draw2', 'iai_draw3'],
    iaiFinish: ['iai_finish1', 'iai_finish2'],
    kiai: ['kiai1', 'kiai2', 'kiai3']
};
```

若只替換實際錄音而保留檔名，程式無須修改。新增新語音必須同步修改常數與呼叫函式。

---

## 15. 替換換裝 UI 縮圖

預設縮圖位於：

```text
assets/ui/wardrobe/
├── outfit-runner.png
├── outfit-ronin.png
├── ...
├── board-metro.png
├── board-neon.png
└── ...
```

建議：

- PNG 格式。
- 透明背景。
- 正方形或接近正方形尺寸，例如 512×512。
- 檔名完全符合服裝／滑板的 `id`。
- 圖片不要依賴特殊字型，除非字型已隨網頁載入。

場景沒有額外縮圖，目前場景以文字卡片和即時預覽配色顯示。

---

## 16. 儲存與重置自訂狀態

本地進度與目前選取使用瀏覽器 `localStorage`。存檔鍵名由 `js/config.js` 定義：

```js
export const SAVE_KEY = 'city-dash-save-v1';
```

若改過服裝、場景或滑板的舊 `id`，舊存檔可能繼續儲存不存在的 `id`；程式通常會退回預設項目。

開發階段若要從乾淨狀態測試：

1. 開啟瀏覽器開發者工具。
2. 找到 Application／儲存空間／Local Storage。
3. 刪除 `city-dash-save-v1`。
4. 重新整理。

正式版若更換存檔結構，建議修改 `SAVE_KEY` 的版本後綴，避免舊資料格式造成錯誤。

---

## 17. 建議替換流程

### 最安全的流程

1. 備份原始檔案。
2. 每次只替換一個元素。
3. 保持原檔名與副檔名。
4. 使用本機伺服器重新載入。
5. 開啟瀏覽器 Console 檢查紅字與 404。
6. 確認桌面與手機操作。
7. 再替換下一個元素。

### 新增完整角色套組

1. 替換玩家 GLB。
2. 調整 `PLAYER_HEIGHT`、`CHARACTER_PIVOT`。
3. 調整 `PLAYER_RIG` 的骨骼座標。
4. 在 `OUTFITS` 新增服裝或先保留 `runner` 空服裝測試。
5. 新增縮圖。
6. 測試跑步、跳躍、下滑、飛行與斬擊姿勢。

### 新增完整場景套組

1. 在 `SCENE_LOOKS` 新增配色。
2. 調整 `japan-textures.js` 中的貼圖。
3. 調整 `japan-scene.js` 中建築與招牌。
4. 調整列車塗裝。
5. 測試霧、白天／夜晚亮度與手機效能。

---

## 18. 效能與相容性注意事項

- 避免一次載入超高解析貼圖；每張 2K 或以下通常較適合遊戲。
- glTF、FBX 模型最好使用壓縮貼圖與合理面數。
- JavaScript 稱序化貼圖會佔用記憶體；重複貼圖應使用快取或共用材質。
- `CanvasTexture` 不應在每幀建立。
- 避免在動畫迴圈中建立幾何、材質、Canvas 或物件。
- 模型可能包含大量子網格；載入後會逐一複製或綁定骨架。
- 部分瀏覽器只支援特定音訊與 GLB 壓縮格式；若模型含 KTX2 或外部貼圖，需確認轉碼與相關檔案正確。
- 手機裝置的 GPU 對透明材質、陰影、粒子與高解析貼圖較敏感。

---

## 19. 常見錯誤

### 模型不出現

檢查：

- 路徑是否正確且大小寫一致。
- 是否透過本機伺服器開啟。
- Console 是否有 404 或 CORS 錯誤。
- 模型是否朝向正確。
- 模型是否因縮放過小或過大而看不到。

### 模型載入但姿勢錯亂

檢查：

- `PLAYER_RIG`／`MONSTER_RIG` 是否與實際關節對應。
- 模型單位是否太大／太小。
- 腳底是否沒有校正到 `y = 0`。
- 模型是否包住錯誤的前後方向。
- 武器或長髮是否被模型切分成錯誤網格。

### 圖片或貼圖無反應

檢查：

- 程式是否正在使用該貼圖或該材質。
- 是否有服裝程序化網格蓋住原角色。
- `.png` 或 `.jpg` 路徑是否拼字正確。
- 是否需要設定 `flipY`。
- 瀏覽器快取是否需要強制重新整理。

### 音效找不到

檢查：

- 檔名與副檔名是否和 `SAMPLE_URLS` 相符。
- 配音目錄是否有完整的 `/f/` 或 `/m/` 子資料夾。
- HTTP 伺服器是否允許下載 `.mp3`／`.ogg`。
- 部分瀏覽器不允許音訊在第一次互動前自動播放。

### 場景太暗、太亮或元素顏色不對

檢查：

- `SCENE_LOOKS.palette`
- `ambientLight`、`dirLight`
- 材質是否含 `emissive`
- `nightLevel`
- 建築與貼圖是否另外使用固定 Canvas 顏色

---

## 20. 修改優先順序建議

建議依下列順序客製化：

1. `config.js`：數值、清單、配色與商品。
2. `outfits.js`：服裝外觀。
3. `skateboard.js`：滑板樣式。
4. `japan-textures.js`／`textures.js`：貼圖與招牌。
5. `japan-scene.js`：場景物件與建築。
6. `world.js`：障礙物、列車、道具與生成邏輯。
7. `player.js`：角色模型與裝備。
8. `bosses.js`：敵人與 Boss。
9. `audio.js`／`music.js`：音效與配樂。
10. `combat.js`／`combat-fx.js`：戰鬥玩法與特效。
