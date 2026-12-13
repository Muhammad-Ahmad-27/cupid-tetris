local board = require("src.board")

function love.load()
  board.init()
end

function love.update(dt)

end

function love.draw()
  board.draw()
end
