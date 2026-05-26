awake = awake or {}
awake.maps = awake.maps or {}

local BASE_URL = "https://awakemud.com/dokuwiki/lib/exe/fetch.php?media="
local MAP_DIR  = getMudletHomeDir() .. "/awake-ui/maps/"

local ROW_H   = 22
local PANEL_W = 200

local ZOOM_STEPS = { 25, 40, 60, 80, 95, 110, 130 }
local BASE_W_PCT = 80
local BASE_H_PCT = 84
local zoomIdx    = 4

local TRANSPARENT = "background-color: rgba(0,0,0,0%); border: none;"

local MAP_LIST = {
  { name = "Seattle Overview",   file = "seattle.svg" },
  { name = "Seattle NE",         file = "seattle_northeast.svg" },
  { name = "Seattle NW",         file = "seattle_northwest.svg" },
  { name = "Seattle SE",         file = "seattle_southeast.svg" },
  { name = "Seattle SW",         file = "seattle_southwest.svg" },
  { name = "Seattle Docks",      file = "seattle_docks.svg" },
  { name = "Little Chiba",       file = "seattle_little_chiba.svg" },
  { name = "Auburn",             file = "auburn.svg" },
  { name = "Council Island",     file = "council_island.svg" },
  { name = "Portland",           file = "portland.svg" },
  { name = "Puyallup Overview",  file = "puyallup.svg" },
  { name = "Puyallup West",      file = "puyallup_west.svg" },
  { name = "Puyallup East",      file = "puyallup_east.svg" },
  { name = "Redmond",            file = "redmond.svg" },
  { name = "Renton",             file = "renton.svg" },
  { name = "Tacoma Overview",    file = "tacoma.svg" },
  { name = "Tacoma West",        file = "tacoma_west.svg" },
  { name = "Tacoma East",        file = "tacoma_east.svg" },
  { name = "Tacoma Chinatown",   file = "tacoma_chinatown.svg" },
  { name = "Tarislar",           file = "tarislar.svg" },
  { name = "Touristville",       file = "touristville.svg" },
}

local PANEL_H = #MAP_LIST * ROW_H + 8

-- Tracked children for explicit hide/show since Mudlet doesn't propagate
local viewerChildren = {}

local function showAllChildren()
  for _, el in ipairs(viewerChildren) do el:show() end
end

local function hideAllChildren()
  for _, el in ipairs(viewerChildren) do el:hide() end
end

-- ── teardown (called on package uninstall/reinstall) ─────────────────────────

function awake.maps.teardown()
  -- Explicitly hide everything so stale labels from old installs don't persist
  if awake.maps.viewer    then awake.maps.viewer:hide()    end
  if awake.maps.listPanel then awake.maps.listPanel:hide() end
  hideAllChildren()
end

-- ── zoom ─────────────────────────────────────────────────────────────────────

local function applyZoom()
  local scale = ZOOM_STEPS[zoomIdx] / 100
  local w = math.min(BASE_W_PCT * scale, 98)
  local h = math.min(BASE_H_PCT * scale, 97)
  local x = (100 - w) / 2
  local y = (100 - h) / 2
  awake.maps.viewer:resize(
    string.format("%.1f%%", w), string.format("%.1f%%", h)
  )
  awake.maps.viewer:move(
    string.format("%.1f%%", x), string.format("%.1f%%", y)
  )
end

function awake.maps.zoomIn()
  if zoomIdx < #ZOOM_STEPS then
    zoomIdx = zoomIdx + 1
    applyZoom()
  end
end

function awake.maps.zoomOut()
  if zoomIdx > 1 then
    zoomIdx = zoomIdx - 1
    applyZoom()
  end
end

-- ── viewer open / close ───────────────────────────────────────────────────────

function awake.maps.closeViewer()
  awake.maps.viewer:hide()
  hideAllChildren()
  awake.maps.viewerImg:setStyleSheet(TRANSPARENT)
end

function awake.maps.showViewer(file)
  local path  = MAP_DIR .. file
  local title = file:gsub("_", " "):gsub("%.svg$", ""):upper()

  -- No dark background on the container — just the image itself
  awake.maps.viewerImg:setStyleSheet("image: url(" .. path .. ");")
  awake.maps.viewerTitle:echo(
    "&nbsp;<font color='#00cccc'><b>" .. title .. "</b></font>"
  )

  applyZoom()
  showAllChildren()
  awake.maps.viewer:show()
  awake.maps.viewer:raiseAll()
end

-- ── list toggle ───────────────────────────────────────────────────────────────

function awake.maps.toggle()
  if awake.maps.visible then
    awake.maps.listPanel:hide()
    awake.maps.visible = false
  else
    awake.maps.listPanel:show()
    awake.maps.listPanel:raiseAll()
    awake.maps.visible = true
  end
end

-- ── map open ─────────────────────────────────────────────────────────────────

function awake.maps.openMap(file)
  awake.maps.listPanel:hide()
  awake.maps.visible = false
  zoomIdx = 4

  local path = MAP_DIR .. file
  if not io.exists(path) then
    cecho("[<cyan>Maps<reset>] Downloading " .. file .. "...\n")
    downloadFile(path, BASE_URL .. file)
    awake.maps.pendingShow = file
    return
  end
  awake.maps.showViewer(file)
end

-- ── setup ─────────────────────────────────────────────────────────────────────

function awake.maps.setup()
  if not io.exists(MAP_DIR) then
    lfs.mkdir(MAP_DIR)
  end

  local panel = awake.layout.lowerInfoPanel
  local rowY  = getFontSize() * 6 + 6

  -- MAPS button
  awake.maps.btn = Geyser.Label:new({
    x = "470px", y = rowY .. "px",
    width = "60px", height = "20px",
  }, panel)
  awake.maps.btn:setStyleSheet([[
    background-color: rgba(0, 80, 80, 80%);
    border: 1px solid #00aaaa;
    font-family: "Bitstream Vera Sans Mono";
  ]])
  awake.maps.btn:setFontSize(9)
  awake.maps.btn:echo("<center>MAPS</center>")
  awake.maps.btn:setClickCallback("awake.maps.toggle")
  awake.maps.btn:raiseAll()

  -- Floating list panel
  awake.maps.listPanel = Geyser.Label:new({
    x = "470px",
    y = -(awake.layout.lowerInfoPanelHeight + PANEL_H),
    width = PANEL_W .. "px",
    height = PANEL_H,
  })
  awake.maps.listPanel:setStyleSheet([[
    background-color: qlineargradient(spread:pad, x1:0, y1:0, x2:0, y2:1,
      stop:0 rgba(30, 55, 65, 245), stop:1 rgba(18, 38, 48, 245));
    border: 1px solid #00aaaa;
    border-bottom: none;
  ]])

  for i, entry in ipairs(MAP_LIST) do
    local row = Geyser.Label:new({
      x = "4px",
      y = ((i - 1) * ROW_H + 4) .. "px",
      width = (PANEL_W - 8) .. "px",
      height = ROW_H .. "px",
    }, awake.maps.listPanel)
    row:setStyleSheet([[
      background-color: rgba(0,0,0,0%);
      border-bottom: 1px solid rgba(0,170,170,25%);
    ]])
    row:setFontSize(9)
    row:echo("&nbsp;<font color='#aaaaaa'>" .. entry.name .. "</font>")
    row:setClickCallback("awake.maps.openMap", entry.file)
  end

  awake.maps.listPanel:hide()
  awake.maps.visible = false

  -- ── Viewer — fully transparent container, no background ─────────────────────

  -- Reset child tracking (in case of re-setup)
  viewerChildren = {}

  awake.maps.viewer = Geyser.Label:new({
    x = "10%", y = "8%",
    width = "80%", height = "84%",
  })
  awake.maps.viewer:setStyleSheet(TRANSPARENT)
  awake.maps.viewer:hide()

  -- Dark background — first child so it sits behind title/buttons/image
  awake.maps.viewerBg = Geyser.Label:new({
    x = 0, y = 0,
    width = "100%", height = "100%",
  }, awake.maps.viewer)
  awake.maps.viewerBg:setStyleSheet([[
    background-color: rgba(8, 18, 26, 215);
    border: 1px solid #00aaaa;
  ]])
  awake.maps.viewerBg:hide()
  table.insert(viewerChildren, awake.maps.viewerBg)

  -- Slim title bar (has its own background so it's readable)
  awake.maps.viewerTitle = Geyser.Label:new({
    x = 0, y = 0,
    width = "75%", height = "26px",
  }, awake.maps.viewer)
  awake.maps.viewerTitle:setStyleSheet([[
    background-color: rgba(0, 40, 50, 200%);
    border: 1px solid #00aaaa;
    font-family: "Bitstream Vera Sans Mono";
  ]])
  awake.maps.viewerTitle:setFontSize(9)
  awake.maps.viewerTitle:hide()
  table.insert(viewerChildren, awake.maps.viewerTitle)

  local btnStyle = [[
    background-color: rgba(0, 80, 80, 80%);
    border: 1px solid #00aaaa;
    font-family: "Bitstream Vera Sans Mono";
  ]]

  awake.maps.zoomOutBtn = Geyser.Label:new({
    x = "75%", y = "1px", width = "7%", height = "24px",
  }, awake.maps.viewer)
  awake.maps.zoomOutBtn:setStyleSheet(btnStyle)
  awake.maps.zoomOutBtn:setFontSize(12)
  awake.maps.zoomOutBtn:echo("<center>-</center>")
  awake.maps.zoomOutBtn:setClickCallback("awake.maps.zoomOut")
  awake.maps.zoomOutBtn:hide()
  table.insert(viewerChildren, awake.maps.zoomOutBtn)

  awake.maps.zoomInBtn = Geyser.Label:new({
    x = "83%", y = "1px", width = "7%", height = "24px",
  }, awake.maps.viewer)
  awake.maps.zoomInBtn:setStyleSheet(btnStyle)
  awake.maps.zoomInBtn:setFontSize(12)
  awake.maps.zoomInBtn:echo("<center>+</center>")
  awake.maps.zoomInBtn:setClickCallback("awake.maps.zoomIn")
  awake.maps.zoomInBtn:hide()
  table.insert(viewerChildren, awake.maps.zoomInBtn)

  awake.maps.closeBtn = Geyser.Label:new({
    x = "91%", y = "1px", width = "8%", height = "24px",
  }, awake.maps.viewer)
  awake.maps.closeBtn:setStyleSheet(btnStyle)
  awake.maps.closeBtn:setFontSize(12)
  awake.maps.closeBtn:echo("<center>x</center>")
  awake.maps.closeBtn:setClickCallback("awake.maps.closeViewer")
  awake.maps.closeBtn:hide()
  table.insert(viewerChildren, awake.maps.closeBtn)

  -- Image fills the viewer — no background, just the SVG
  awake.maps.viewerImg = Geyser.Label:new({
    x = 0, y = "27px",
    width = "100%", height = "96%",
  }, awake.maps.viewer)
  awake.maps.viewerImg:setStyleSheet(TRANSPARENT)
  awake.maps.viewerImg:hide()
  table.insert(viewerChildren, awake.maps.viewerImg)

  -- Download handlers
  awake.setup.registerEventHandler("sysDownloadDone", function(_, path)
    if awake.maps.pendingShow and path == MAP_DIR .. awake.maps.pendingShow then
      local f = awake.maps.pendingShow
      awake.maps.pendingShow = nil
      awake.maps.showViewer(f)
    end
  end)

  awake.setup.registerEventHandler("sysDownloadError", function(_, path, err)
    if awake.maps.pendingShow and path == MAP_DIR .. awake.maps.pendingShow then
      cecho("[<cyan>Maps<reset>] <red>Download failed:<reset> " .. (err or path) .. "\n")
      awake.maps.pendingShow = nil
    end
  end)
end
