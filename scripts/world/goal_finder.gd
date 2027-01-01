class_name GoalFinder
extends RefCounted
## Gdzie jest teraz cel: wynika ze znaczników rozmów (Talk.marker). Zadania („!”, „?”) są ważniejsze
## niż rzeczy do wzięcia (błysk), potem liczy się bliższa mapa. Zadania poboczne (TalkRule.side)
## liczą się tylko na bieżącej mapie i nie zasłaniają głównych. Cel na innej mapie = przejście, które
## do niego prowadzi.


## Cele na mapie `current`. `info_of`: (ścieżka mapy) -> MapInfo.
static func find(current: String, info_of: Callable, context: TalkContext) -> Array[MapGoal]:
	var best: Array[MapGoal] = []
	var best_rank := 0
	var best_distance := 0
	## ścieżka mapy -> [odległość w przejściach, kratki pierwszego przejścia na `current`]
	var reached := {current: [0, []]}
	var queue: Array[String] = [current]
	while not queue.is_empty():
		var path: String = queue.pop_front()
		var info: MapInfo = info_of.call(path)
		var distance: int = reached[path][0]
		var first_exits: Array = reached[path][1]
		for spot in info.spots:
			if not spot.is_present(context.has_flag):
				continue
			var rule := spot.talk.pick(context)
			var marker := TalkRule.Marker.NONE if rule == null else rule.marker
			var rank := _rank(marker)
			if rank > 0 and rule.side:
				rank = 1 if distance == 0 else 0
			if rank == 0 or rank < best_rank or (rank == best_rank and distance > best_distance):
				continue
			if rank > best_rank:
				best.clear()
				best_rank = rank
				best_distance = distance
			if distance == 0:
				best.append(MapGoal.new(Rect2i(spot.place(context.has_flag), Vector2i.ONE), marker, spot.talk))
				continue
			for cells: Rect2i in first_exits:
				if not best.any(func(goal: MapGoal) -> bool: return goal.cells == cells):
					best.append(MapGoal.new(cells, marker))
		for exit in info.exits:
			if exit.is_open(context.has_flag) and not reached.has(exit.target):
				reached[exit.target] = [distance + 1, [exit.cells] if distance == 0 else first_exits]
				queue.append(exit.target)
	return best


static func _rank(marker: TalkRule.Marker) -> int:
	match marker:
		TalkRule.Marker.QUEST, TalkRule.Marker.TURN_IN:
			return 2
		TalkRule.Marker.PICKUP:
			return 1
		_:
			return 0
