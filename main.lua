local board = require("src.board")
local bag = require("src.bag")
local block = require("src.peices")

function love.load()
  board.init()
  block.init()
end

function love.update(dt)
  block.upd(dt)
end

function love.draw()
  board.draw()
  block.drawc()

  if block.lost then
    love.graphics.setColor(1, 0.2, 0.2, 1)
    love.graphics.printf(
      "GAME OVER",
      0,
      320,
      1280,
      "center"
    )

    love.graphics.setColor(1, 1, 1, 1)
  end
end

function love.keypressed(key)

  if (key == "r") then
    love.load()
  end

  if block.lost then
    return
  end

  if key == "left" then
    block.rotCC()
  end
  if (key == "right") then
    block.rotC()
  end

  if (key == "down") then
    block.rot180()
  end

  if (key == "s") then
    block.mvg()
  end

  if (key == "a") then
    block.move(-1)
  end

  if (key == "r") then
    love.load()
  end

  if (key == "d") then
    block.move(1)
  end
  if (key == "space") then
    block.drop()
  end
end
