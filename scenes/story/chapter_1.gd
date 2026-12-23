extends RefCounted
## The words of chapter one. {me} is the character you picked and runs away,
## {them} is the one left at home. "scene" picks the backdrop and "pose" who is
## on screen: "together", "apart", "leaving", "alone" or "none".

const NAMES := ["Rohan", "Tara"]

const PAGES := [
	{"scene": "home", "pose": "together",
		"text": "Una. A little house at the edge of the cornfields, where Rohan and Tara had lived in peace for seven summers."},
	{"scene": "home", "pose": "together",
		"text": "Morning chai on the doorstep. Momos on Sundays. Hills on every side.\nNobody thought anything could break it."},
	{"scene": "dusk", "pose": "apart",
		"text": "Then a man from the city came with a paper and a price. He wanted their field, the one Dadi had left to them both."},
	{"scene": "dusk", "pose": "apart",
		"text": "{them}: \"One signature, and we never worry about money again.\"\n{me}: \"That field is where you promised we would grow old.\""},
	{"scene": "dusk", "pose": "apart",
		"text": "{them}: \"Promises don't mend a leaking roof!\"\n{me}: \"Then keep your roof.\""},
	{"scene": "night", "pose": "leaving",
		"text": "That night the lamp burned low. {me} packed a small bag and slipped out without a note. Behind the door, two cups of chai went cold."},
	{"scene": "peaks", "pose": "none",
		"text": "Far above the clouds, in Kibber, lives an old friend. Tashi once said:\n\"When your heart is too loud, come up. The mountains will quiet it.\""},
	{"scene": "night", "pose": "alone",
		"text": "But the way up is long. The old people say Pahadia wakes after dark, and flames walk the paths out of Una..."},
	{"scene": "peaks", "pose": "alone", "title": "Chapter 1: Una",
		"text": "Cross the fields. Leave home behind.\nIf you can."},
]
