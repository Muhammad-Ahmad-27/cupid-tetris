board = {
  x = 490,
  y = 60,
  cell = 30,
  rows = 20,
  cols = 10
}

-- I, O, T, S, Z, J, L

board.peicecol = {
  [1] = {0, 1, 1, 1},
  [2] = {1, 1, 0, 1},
  [3] = {0.502, 0, 0.502, 1},
  [4] = {0, 1, 0, 1},
  [5] = {1, 0, 0, 1},
  [6] = {0, 0, 1, 1},
  [7] = {1, 0.647, 0}
}

board.grid = {}

function board.clean()
  local i = board.rows
  while (i >= 1) do
    local flg = true
    for j = 1, board.cols do
      if (board.grid[i][j] == 0) then
        flg = false
      end
    end

    if flg then
      table.remove(board.grid, i)
      local temp = {}
      for j = 1, board.cols do
        temp[j] = 0
      end
      table.insert(board.grid, 1, temp)
    else
      i = i - 1
    end
  end
end

function board.init()
  for i = 1, board.rows do
    board.grid[i] = {}
    for j = 1, board.cols do
      board.grid[i][j] = 0
    end
  end
end

board.w = board.cols * board.cell
board.h = board.rows * board.cell

board.gridbg = {0.08, 0.09, 0.12, 1}
board.linecol = {0.18, 0.20, 0.24, 1}

function board.draw()
  love.graphics.setColor(board.gridbg)
  love.graphics.rectangle("fill", board.x, board.y, board.w, board.h)

  for i = 1, board.rows do
    for j = 1, board.cols do
      if board.grid[i][j] ~= 0 then
        love.graphics.setColor(board.peicecol[board.grid[i][j]])
        love.graphics.rectangle("fill", board.x + (j - 1) * board.cell, board.y + (i - 1) * board.cell, board.cell, board.cell)
      end
    end
  end

  love.graphics.setColor(board.linecol)
  love.graphics.setLineWidth(0.25)

  for i = 1, board.cols - 1 do
    love.graphics.line(
      board.x + board.cell * i,
      board.y,
      board.x + board.cell * i,
      board.y + board.h
    )
  end

  for i = 0, board.rows - 1 do
    love.graphics.line(
      board.x,
      board.y + board.cell * i,
      board.x + board.w,
      board.y + board.cell * i
    )
  end


  love.graphics.setLineWidth(3)
  love.graphics.line(
    board.x,
    board.y,
    board.x,
    board.y + board.h
  )
  love.graphics.line(
    board.x + board.w,
    board.y,
    board.x + board.w,
    board.y + board.h
  )
  love.graphics.line(
    board.x,
    board.y + board.h,
    board.x + board.w,
    board.y + board.h
  )

  love.graphics.setLineWidth(1)
  love.graphics.setColor({1, 1, 1, 1})
end

return board
