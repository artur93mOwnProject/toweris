class_name IntroSequence
extends Resource
## Całe intro: kadry po kolei (dane w data/intro/*.tres) i dialog po ostatnim kadrze (np. głos mamy).

@export var slides: Array[IntroSlide] = []
@export var outro_dialogue: Dialogue  ## dialog na czarnym ekranie po intro


func durations() -> Array[float]:
	var result: Array[float] = []
	for slide in slides:
		result.append(slide.duration)
	return result
