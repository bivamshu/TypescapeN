class_name WordManager
extends Node
## Picks the words to type.

const WORDS_FILE_PATH := "res://data/jump_words.txt"

var words: PackedStringArray = []


func load_words() -> void:
	var file := FileAccess.open(WORDS_FILE_PATH, FileAccess.READ)
	if file == null:
		push_error("Words file not found at: " + WORDS_FILE_PATH)
		return
	for line in file.get_as_text().split("\n"):
		var word := line.strip_edges().to_lower()
		if word and not words.has(word):
			words.append(word)


## A random word, different from the ones already on screen.
func pick_random_word(showing: Array = []) -> String:
	var word := ""
	while word == "" or word in showing:
		word = words[randi() % words.size()]
	return word
