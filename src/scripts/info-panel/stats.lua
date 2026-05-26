awake = awake or {}
awake.infoPanel = awake.infoPanel or {}
awake.infoPanel.stats = awake.infoPanel.stats or {}

function awake.infoPanel.stats.setup()
  local panel = awake.layout.lowerInfoPanel
  local rowY = getFontSize() * 6 + 6
  local transparent = [[background-color: rgba(0,0,0,0%);]]

  local function makeStatWidget(x, header)
    local bg = Geyser.Label:new({
      x = x, y = rowY .. "px",
      width = "112px", height = "20px",
    }, panel)
    bg:setStyleSheet(transparent)
    bg:raiseAll()

    local hdr = Geyser.Label:new({
      x = "0px", y = "0px", width = "32px", height = "20px",
    }, bg)
    hdr:setStyleSheet(transparent)
    hdr:setFontSize(9)
    hdr:setAlignment("left")
    hdr:echo("<font color='#888888'>" .. header .. "</font>")
    hdr:raiseAll()

    local val = Geyser.Label:new({
      x = "34px", y = "0px", width = "78px", height = "20px",
    }, bg)
    val:setStyleSheet(transparent)
    val:setFontSize(10)
    val:setAlignment("left")
    val:echo("<font color='#555555'>--</font>")
    val:raiseAll()

    return val
  end

  awake.infoPanel.stats.armorVal  = makeStatWidget("22px",  "ARM")
  awake.infoPanel.stats.ammoVal   = makeStatWidget("148px", "AMO")
  awake.infoPanel.stats.weightVal = makeStatWidget("274px", "WT")

  local poolsBtn = Geyser.Label:new({
    x = "400px", y = rowY .. "px",
    width = "60px", height = "20px",
  }, panel)
  poolsBtn:setStyleSheet([[
    background-color: rgba(0, 80, 80, 80%);
    border: 1px solid #00aaaa;
    font-family: "Bitstream Vera Sans Mono";
  ]])
  poolsBtn:setFontSize(9)
  poolsBtn:setAlignment("center")
  poolsBtn:echo("<center>POOLS</center>")
  poolsBtn:setClickCallback("awake.infoPanel.pools.toggle")
  poolsBtn:raiseAll()

  local function onVitals()
    if not gmcp or not gmcp.Char or not gmcp.Char.Vitals then return end
    local v = gmcp.Char.Vitals

    if v.armor then
      awake.infoPanel.stats.armorVal:echo(
        "<font color='white'>" .. tostring(v.armor.ballistic) ..
        "</font><font color='#666666'>/</font>" ..
        "<font color='#aaaaaa'>" .. tostring(v.armor.impact) .. "</font>"
      )
    end

    if v.max_ammo and v.max_ammo > 0 then
      local pct = (v.ammo or 0) / v.max_ammo
      local color = pct <= 0.25 and "#ff4444" or (pct <= 0.5 and "#ffaa00" or "white")
      awake.infoPanel.stats.ammoVal:echo(
        "<font color='" .. color .. "'>" .. tostring(v.ammo or 0) ..
        "</font><font color='#666666'>/</font>" ..
        "<font color='#aaaaaa'>" .. tostring(v.max_ammo) .. "</font>"
      )
    else
      awake.infoPanel.stats.ammoVal:echo("<font color='#555555'>--</font>")
    end

    if v.max_carry_weight and v.max_carry_weight > 0 then
      local wt = v.carrying_weight or 0
      local maxWt = v.max_carry_weight
      local pct = wt / maxWt
      local color = pct >= 1.0 and "#ff4444" or (pct >= 0.75 and "#ffaa00" or "white")
      awake.infoPanel.stats.weightVal:echo(
        "<font color='" .. color .. "'>" .. tostring(wt) ..
        "</font><font color='#666666'>/</font>" ..
        "<font color='#aaaaaa'>" .. tostring(maxWt) .. "</font>"
      )
    end
  end

  awake.setup.registerEventHandler("gmcp.Char.Vitals", onVitals)
end
