# 旅遊行程（多國版）

靜態網站首頁分類各個國家，點選國家進入各自獨立的行程頁；公開頁面保留行程、景點、娛樂、美食與地圖，右上角登入後可編輯並儲存到 Cloudflare D1。

## 架構

- `index.html`：首頁。國家卡片（預設越南河內、韓國首爾），可新增國家（名稱、旗幟、日期，存瀏覽器 localStorage）與刪除卡片（預設國家可用「還原預設」加回；刪除只移除首頁入口，不刪已儲存行程）。
- `hanoi/index.html`：原河內行程頁，功能與排版不變。
- `korea/index.html`：韓國首爾行程頁（2027/01/07-01/12），以河內版為模板帶入首爾景點、汗蒸幕／SPA、必吃美食與地圖座標。
- `trip/index.html`：新增國家的通用模板，依 `?id=<slug>&name=<名稱>&flag=<旗幟>` 設定行程代碼與標題，空白種子行程，登入後即可編輯。
- `editor.js`：共用編輯器。依 `window.TRIP_ID` 決定 API 與瀏覽器儲存 key。
- `worker/`：Cloudflare Worker API 與 D1 schema。

## 每個國家獨立、不覆蓋

- 內容：`GET/POST /api/content?trip=<id>`，D1 `trip_content.section` 河內沿用 `editor-v1`，其他國家用 `editor-v1:<trip>`（例如 `editor-v1:korea`）。
- 收藏：`GET/POST /api/favorites?trip=<id>`，河內沿用舊 `place_id` 格式，其他國家加上 `<trip>:` 前綴。
- 瀏覽器：河內保留舊 token／收藏 key，其他國家 key 加上 trip 後綴。
- `trip` 代碼格式：`^[a-z0-9-]{1,40}$`，不合法回傳 400。

## 編輯內容

登入後可修改旅程名稱、日期、天數與旗幟；新增或刪除每日行程，新增日期會接續前一天，刪除日期後後續日期會順延。日期與每日行程項目都可拖曳排序。管理景點、娛樂、美食的名稱、標籤、描述、連結及選填地圖座標。儲存後，該國家的訪客會看到 D1 中最新的行程，其他國家不受影響。

## Cloudflare 元件與部署

- D1 資料庫：`hanoi-trip-db`
- Worker API：`hanoi-trip-editor-api`
- Worker 原始碼與設定：`worker/`
- 網頁編輯器：`editor.js`

登入密碼與簽章金鑰使用 Cloudflare Worker Secrets 設定，不放在公開的網頁原始碼中。更新密碼請在 Worker 設定新的 `ADMIN_PASSWORD` secret；`AUTH_SECRET` 用於登入嘗試限制，請保留為隨機機密值。Worker 僅接受來自本 GitHub Pages 網站的瀏覽器來源。

**重要：多國隔離需要重新部署 Worker 才生效。** 在 `worker/` 目錄使用 Wrangler 部署（`wrangler deploy`），並先套用 `schema.sql` 中尚未套用的 D1 結構。未重新部署前，舊 Worker 會忽略 `trip` 參數，所有國家會讀寫同一個 `editor-v1` section，可能互相覆蓋；部署完成前請勿在韓國／新國家頁面儲存編輯。

## 貨幣設定（公版）

- 每個國家行程有自己的 `currency` 欄位（河內 VND、韓國 KRW、新國家預設 KRW），登入編輯 → 基本資料 → 貨幣代碼可改（KRW/VND/JPY/THB/USD/TWD/EUR/HKD/SGD/CNY 等），儲存後該國匯率列自動換幣別換算台幣。
- 預估花費支援多幣別自動辨識（₩/韓元、VND/700K、NT$、¥、฿、US$），依行程項目或店家卡片價格加總。

## 注意（2026-12-12）
- 從 trip/ 公版複製新國家頁時，必須移除模板的 URL id 覆寫 script（window.TRIP_ID=id），否則所有頁面共用 trip 資料互相覆蓋（曾導致沖繩/馬尼拉載入宮古島資料）。
- 系統：hanoi/korea/miyako/okinawa/manila 預設卡片；沖繩933地點、宮古島898、馬尼拉682，Sheet 在各自 workspace 目錄 sheet_id.txt。
