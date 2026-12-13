local board = require("src.board")
local bag = require("src.bag")
local block = require("src.peices")

function love.load()
  board.init()
end

function love.update(dt)

end

function love.draw()
  board.draw()
end
