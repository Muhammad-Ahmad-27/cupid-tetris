local bag = {
  items = {}
}

function bag.shuffle()
  bag.items = {1, 2, 3, 4, 5, 6, 7}
  for i = 7, 2, -1 do
    j = love.math.random(i)
    bag.items[i], bag.items[j] = bag.items[j], bag.items[i]
  end
end

function bag.next()
  if (#bag.items == 0) then
    bag.shuffle()
  end

  temp = bag.items[1]
  table.remove(bag.items, 1)
  return temp
end

function bag.init()
  bag.shuffle()
end

return bag
