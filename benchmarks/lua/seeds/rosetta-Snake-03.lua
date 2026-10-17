function drawHead () -- position, length, width and angle
	love.graphics.push()
	love.graphics.translate(Head.x, Head.y)
	love.graphics.rotate((Head.iDirection-2)*math.pi/2)
	love.graphics.polygon("fill",
		-GridSize/3, -GridSize /3,
		-GridSize/3,  GridSize /3,
		 GridSize/3, 0)
	love.graphics.pop()
end
