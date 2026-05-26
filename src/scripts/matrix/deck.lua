awake = awake or {}
awake.deck = awake.deck or {}

local DECK_HEIGHT = 160
local DECK_WIDTH_PCT = 22
local RIGHT_PANEL_PCT = 35

function awake.deck.setup()
  local x = (100 - RIGHT_PANEL_PCT) .. "%"
  local y = -(awake.layout.lowerInfoPanelHeight + DECK_HEIGHT)

  awake.deck.panel = Geyser.Label:new({
    x = x, y = y,
    width = DECK_WIDTH_PCT .. "%",
    height = DECK_HEIGHT,
  })
  awake.deck.panel:setStyleSheet([[
    background-color: qlineargradient(spread:pad, x1:0, y1:0, x2:0.681, y2:0.778,
      stop:0 rgba(20, 50, 40, 235), stop:1 rgba(10, 35, 30, 235));
    border: 1px solid #00aaaa;
    border-bottom: none;
  ]])
  awake.deck.panel:hide()

  awake.deck.content = Geyser.Label:new({
    x = "8px", y = "6px",
    width = "96%", height = "96%",
  }, awake.deck.panel)
  awake.deck.content:setStyleSheet([[background-color: rgba(0,0,0,0%);]])
  awake.deck.content:setFontSize(9)
  awake.deck.content:setAlignment("left")

  local function onDeck()
    if not gmcp or not gmcp.Matrix then return end
    local raw = gmcp.Matrix.Deck

    -- Leaving the matrix sends an empty/null deck
    if not raw or not raw.deck or not raw.deck.name then
      awake.deck.panel:hide()
      return
    end

    awake.deck.render(raw)
    awake.deck.panel:show()
    awake.deck.panel:raiseAll()
  end

  local function onMatrixInfo()
    if not gmcp or not gmcp.Matrix or tostring(gmcp.Matrix.Info) == "null" then
      awake.deck.panel:hide()
    end
  end

  awake.setup.registerEventHandler("gmcp.Matrix.Deck", onDeck)
  awake.setup.registerEventHandler("gmcp.Matrix.Info", onMatrixInfo)
end

local function dim(s)
  return "<font color='#888888'>" .. s .. "</font>"
end

local function val(v)
  return "<font color='white'>" .. tostring(v or "?") .. "</font>"
end

local function cyan(s)
  return "<font color='#00cccc'>" .. s .. "</font>"
end

function awake.deck.render(data)
  local d = data.deck
  local p = data.persona
  local html = ""

  -- Deck name header
  html = html ..
    cyan("<b>" .. (d.name or "Unknown Deck") .. "</b>") .. "<br/>"

  -- Stats row 1: MPCP / BOD / MSK
  html = html ..
    dim("MPCP:") .. val(d.mpcp) .. "&nbsp;" ..
    dim("BOD:")  .. val(d.bod)  .. "&nbsp;" ..
    dim("MSK:")  .. val(d.masking) .. "<br/>"

  -- Stats row 2: EVA / SEN / I/O
  html = html ..
    dim("EVA:")  .. val(d.evasion) .. "&nbsp;" ..
    dim("SEN:")  .. val(d.sensor)  .. "&nbsp;" ..
    dim("I/O:")  .. val(d.io) .. "<br/>"

  -- Programs
  if d.programs and #d.programs > 0 then
    html = html .. dim("── programs ──") .. "<br/>"
    for _, prog in ipairs(d.programs) do
      html = html ..
        "<font color='#aaffaa'>" .. (prog.name or "?") .. "</font>" ..
        dim("/") .. val(prog.rating) .. "&nbsp;&nbsp;"
    end
    html = html .. "<br/>"
  end

  -- Persona
  if p and p.name then
    html = html .. dim("── persona ──") .. "<br/>"
    html = html ..
      "<font color='#aaaaff'>" .. p.name .. "</font>&nbsp;&nbsp;" ..
      dim("COND:") .. val(p.condition)
  end

  awake.deck.content:echo(html)
end
