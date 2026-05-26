awake = awake or {}
awake.infoPanel = awake.infoPanel or {}
awake.infoPanel.pools = awake.infoPanel.pools or {}
awake.infoPanel.pools.visible = false

local PANEL_HEIGHT = 110

local function poolRow(label, tbl)
  if not tbl then return "" end
  local parts = {}
  for k, v in pairs(tbl) do
    if type(v) == "number" and v > 0 then
      table.insert(parts,
        "<font color='#888888'>" .. k:sub(1,4):upper() .. ":</font>" ..
        "<font color='white'>" .. tostring(v) .. "</font>"
      )
    end
  end
  if #parts == 0 then return "" end
  table.sort(parts)
  return
    "<font color='#00cccc'><b>" .. label .. "</b></font>&nbsp;&nbsp;" ..
    table.concat(parts, "&nbsp;&nbsp;") .. "<br/>"
end

local function poolVal(label, v)
  if not v or v == 0 then return "" end
  return
    "<font color='#00cccc'><b>" .. label .. "</b></font>&nbsp;&nbsp;" ..
    "<font color='white'>" .. tostring(v) .. "</font><br/>"
end

function awake.infoPanel.pools.setup()
  if awake.infoPanel.pools.panel then
    awake.infoPanel.pools.panel:hide()
  end

  awake.infoPanel.pools.panel = Geyser.Label:new({
    x = 0,
    y = -(awake.layout.lowerInfoPanelHeight + PANEL_HEIGHT),
    width = (100 - 35) .. "%",
    height = PANEL_HEIGHT,
  })
  awake.infoPanel.pools.panel:setStyleSheet([[
    background-color: qlineargradient(spread:pad, x1:0, y1:0, x2:0.681, y2:0.778,
      stop:0 rgba(40, 55, 70, 230), stop:1 rgba(28, 38, 52, 230));
    border: 1px solid #00aaaa;
    border-bottom: none;
  ]])
  awake.infoPanel.pools.panel:hide()

  awake.infoPanel.pools.content = Geyser.Label:new({
    x = "10px", y = "8px",
    width = "98%", height = "96%",
  }, awake.infoPanel.pools.panel)
  awake.infoPanel.pools.content:setStyleSheet([[background-color: rgba(0,0,0,0%);]])
  awake.infoPanel.pools.content:setFontSize(9)
  awake.infoPanel.pools.content:setAlignment("left")
  awake.infoPanel.pools.content:echo("<font color='#555555'>No pool data yet.</font>")

  local function onPools()
    if awake.infoPanel.pools.visible then
      awake.infoPanel.pools.render()
    end
  end
  awake.setup.registerEventHandler("gmcp.Char.Pools", onPools)
end

function awake.infoPanel.pools.render()
  if not gmcp or not gmcp.Char or not gmcp.Char.Pools then
    awake.infoPanel.pools.content:echo("<font color='#555555'>No pool data yet.</font>")
    return
  end

  local p = gmcp.Char.Pools.pools or {}
  local tp = gmcp.Char.Pools.task_pools or {}
  local html = ""

  if p.combat then
    html = html .. poolRow("COMBAT", p.combat)
  end

  -- Task pools: only show non-zero ones
  local nonZeroTask = {}
  for k, v in pairs(tp) do
    if v and v > 0 then nonZeroTask[k] = v end
  end
  html = html .. poolRow("TASK", nonZeroTask)

  if p.magic then
    html = html .. poolRow("MAGIC", p.magic)
  end

  -- Single-value pools on one line
  local specials = {}
  if p.hacking  and p.hacking  > 0 then specials["Hacking"]  = p.hacking  end
  if p.astral   and p.astral   > 0 then specials["Astral"]   = p.astral   end
  if p.control  and p.control  > 0 then specials["Control"]  = p.control  end
  html = html .. poolRow("OTHER", specials)

  if html == "" then
    html = "<font color='#555555'>No active pools.</font>"
  end

  awake.infoPanel.pools.content:echo(html)
end

function awake.infoPanel.pools.toggle()
  if awake.infoPanel.pools.visible then
    awake.infoPanel.pools.panel:hide()
    awake.infoPanel.pools.visible = false
  else
    awake.infoPanel.pools.render()
    awake.infoPanel.pools.panel:show()
    awake.infoPanel.pools.panel:raiseAll()
    awake.infoPanel.pools.visible = true
  end
end
