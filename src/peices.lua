local board = require("src.board")
local bag = require("src.bag")

block = {
  cur = nil,
  lost = false,
  g = 0,
  tdone = 0,
}

block.diff = {
  -- I
  [1] = {
    {{-1, 0}, {0, 0}, {1, 0}, {2, 0}},
    {{0, -1}, {0, 0}, {0, 1}, {0, 2}},
    {{2, 0}, {1, 0}, {0, 0}, {-1, 0}},
    {{0, 2}, {0, 1}, {0, 0}, {0, -1}}
  },
  -- O
  [2] = {
    {{-1, 0}, {0, 0}, {-1, 1}, {0, 1}},
    {{-1, 0}, {0, 0}, {-1, 1}, {0, 1}},
    {{-1, 0}, {0, 0}, {-1, 1}, {0, 1}},
    {{-1, 0}, {0, 0}, {-1, 1}, {0, 1}}
  },
  -- T
  [3] = {
    {{-1, 0}, {0, 0}, {1, 0}, {0, -1}},
    {{0, -1}, {0, 0}, {0, 1}, {1, 0}},
    {{1, 0}, {0, 0}, {-1, 0}, {0, 1}},
    {{0, 1}, {0, 0}, {0, -1}, {-1, 0}}
  },
  -- S
  [4] = {
    {{0, 0}, {1, 0}, {-1, 1}, {0, 1}},
    {{0, 0}, {0, 1}, {-1, -1}, {-1, 0}},
    {{0, 0}, {-1, 0}, {1, -1}, {0, -1}},
    {{0, 0}, {0, -1}, {1, 1}, {1, 0}}
  },
  -- Z
  [5] = {
    {{-1, 0}, {0, 0}, {0, 1}, {1, 1}},
    {{0, -1}, {0, 0}, {-1, 0}, {-1, 1}},
    {{1, 0}, {0, 0}, {0, -1}, {-1, -1}},
    {{0, 1}, {0, 0}, {1, 0}, {1, -1}}
  },
  -- J
  [6] = {
    {{-1, 0}, {0, 0}, {1, 0}, {-1, 1}},
    {{0, -1}, {0, 0}, {0, 1}, {-1, -1}},
    {{1, 0}, {0, 0}, {-1, 0}, {1, -1}},
    {{0, 1}, {0, 0}, {0, -1}, {1, 1}}
  },
  -- L
  [7] = {
    {{-1, 0}, {0, 0}, {1, 0}, {1, 1}},
    {{0, -1}, {0, 0}, {0, 1}, {-1, 1}},
    {{1, 0}, {0, 0}, {-1, 0}, {-1, -1}},
    {{0, 1}, {0, 0}, {0, -1}, {1, -1}}
  }
}

block.pivotC = {{0, 0}, {0, 1}, {0, 0}, {0, -1}}
block.pivotCC = {{0, 1}, {0, 0}, {0, -1}, {0, 0}}

function block.pos(x, y, typ, rot)
  for i = 1, 4 do
    local cx = x + block.diff[typ][rot][i][1]
    local cy = y + block.diff[typ][rot][i][2]

    if (cx < 1 or board.cols < cx) then
      return false
    end
    if (cy < 1 or board.rows < cy) then
      return false
    end
    if board.grid[cy][cx] > 0 then
      return false
    end
  end
  return true
end

function block.posC(x, y, typ, rot)
  crot = rot % 4
  crot = crot + 1

  local cx = x
  local cy = y

  if typ == 1 then
    cx = cx + block.pivotC[rot][1]
    cy = cy + block.pivotC[rot][2]
  end

  if block.pos(cx, cy, typ, crot) then
    return true, cx, cy
  end

  return false
end

function block.posCC(x, y, typ, rot)
  crot = rot + 2
  crot = crot % 4
  crot = crot + 1

  local cx = x
  local cy = y

  if typ == 1 then
    cx = cx + block.pivotCC[rot][1]
    cy = cy + block.pivotCC[rot][2]
  end

  if block.pos(cx, cy, typ, crot) then
    return true, cx, cy
  end

  return false
end

function block.pos180(x, y, typ, rot)
  crot = rot + 1
  crot = crot % 4
  crot = crot + 1

  local cx = x
  local cy = y

  if typ == 1 then
    local mid = rot % 4 + 1
    cx = cx + block.pivotC[rot][1] + block.pivotC[mid][1]
    cy = cy + block.pivotC[rot][2] + block.pivotC[mid][2]
  end

  if block.pos(cx, cy, typ, crot) then
    return true, cx, cy
  end

  return false
end

function block.draw(x, y, typ, rot)
  love.graphics.setColor(board.peicecol[typ])

  for i = 1, 4 do
    cx = x + block.diff[typ][rot][i][1]
    cy = y + block.diff[typ][rot][i][2]
    love.graphics.rectangle(
      "fill",
      board.x + (cx - 1) * board.cell + 1,
      board.y + (cy - 1) * board.cell + 1,
      board.cell - 2,
      board.cell - 2
    )
  end

  love.graphics.setColor(1, 1, 1, 1)
end

function block.drop()
  local C = block.cur
  if not C or block.lost then
    return
  end

  while block.posg() do
    C.y = C.y + 1
  end
  block.perm()
end

function block.drawC(x, y, typ, rot)
  F, cx, cy = block.posC(x, y, typ, rot)

  if F then
    block.draw(cx, cy, typ, rot % 4 + 1)
  end
end

function block.draw180(x, y, typ, rot)
  F, cx, cy = block.pos180(x, y, typ, rot)

  if F then
    block.draw(cx, cy, typ, (rot + 1) % 4 + 1)
  end
end

function block.drawCC(x, y, typ, rot)
  F, cx, cy = block.posCC(x, y, typ, rot)

  if F then
    block.draw(cx, cy, typ, (rot + 2) % 4 + 1)
  end
end

function block.nxt()
  typ = bag.next()
  block.cur = {
    typ = typ,
    x = 5, y = 2,
    rot = 1
  }

  block.tdone = 0
  block.g = 0

  if not block.pos(5, 2, typ, 1) then
    block.lost = true
  end
end

function block.rotC()
  local C = block.cur
  if not C or block.lost then
    return false
  end

  F, cx, cy = block.posC(C.x, C.y, C.typ, C.rot)
  if F then
    C.x = cx
    C.y = cy
    C.rot = C.rot % 4 + 1
    block.tdone = 0
    return true
  end
  return false
end



function block.rotCC()
  local C = block.cur
  if not C or block.lost then
    return false
  end

  F, cx, cy = block.posCC(C.x, C.y, C.typ, C.rot)
  if F then
    C.x = cx
    C.y = cy
    C.rot = (C.rot + 2) % 4 + 1
    block.tdone = 0
    return true
  end
  return false
end

function block.rot180()
  local C = block.cur
  if not C or block.lost then
    return false
  end

  F, cx, cy = block.pos180(C.x, C.y, C.typ, C.rot)
  if F then
    C.x = cx
    C.y = cy
    C.rot = (C.rot + 1) % 4 + 1
    block.tdone = 0
    return true
  end
  return false
end

function block.move(dist)
  local C = block.cur
  if not C or block.lost then
    return false
  end

  cx = C.x + dist

  if block.pos(cx, C.y, C.typ, C.rot) then
    C.x = cx
    block.tdone = 0
    return true
  end
  return false
end

function block.posg()
  local C = block.cur
  if not C then
    return false
  end

  return block.pos(C.x, C.y + 1, C.typ, C.rot)
end


function block.mvg()
  local C = block.cur

  if (block.posg()) then
    C.y = C.y + 1
    block.tdone = 0
    return true
  end
  return false
end

function block.perm()
  local C = block.cur
  if not C then
    return
  end

  for i = 1, 4 do
    board.grid[C.y + block.diff[C.typ][C.rot][i][2]][C.x + block.diff[C.typ][C.rot][i][1]] = C.typ
  end
  board.clean()
  block.nxt()
end

function block.drawc()
  local C = block.cur
  if not C then
    return
  end

  block.draw(C.x, C.y, C.typ, C.rot)
end

function block.upd(dt)
  if not block.cur or block.lost then
    return
  end

  if (key == "down") then
    block.g = block.g + dt * 16
  else
    block.g = block.g + dt
  end

  block.g = block.g + dt
  while block.g >= 0.8 do
    block.g = block.g - 0.8
    if block.posg() then
      block.mvg()
    else
      block.g = 0
      break
    end
  end

  if not block.posg() then
    block.tdone = block.tdone + dt
    if block.tdone >= 1 then
      block.perm()
    end
  else
    block.tdone = 0
  end
end

function block.init()
  bag.init()
  block.lost = false
  block.g = 0
  block.tdone = 0

  block.nxt()
end

return block

