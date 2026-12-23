extends RefCounted
## The words of the ending. {me} is the character you played, {them} the partner
## who followed. "friend" poses show Tashi; "all" shows the three together.

const PAGES := [
	{"scene": "peaks", "pose": "friend",
		"text": "Tosh, at last. A door opens, a kettle sings, and there stands Tashi.\n\"{me}! You look like you walked all the way from Una.\""},
	{"scene": "peaks", "pose": "friend",
		"text": "{me}: \"I did. I needed somewhere quiet.\"\nTashi: \"Quiet? Then why is someone calling your name down the path?\""},
	{"scene": "peaks", "pose": "arrive",
		"text": "Out of the snow comes {them}, muddy to the knees and out of breath.\n{them}: \"You left your chai.\""},
	{"scene": "peaks", "pose": "all",
		"text": "{them}: \"I followed you past every ghost and every flame. A roof I can mend. An empty house, I can't.\""},
	{"scene": "peaks", "pose": "all",
		"text": "{me}: \"And the man from the city?\"\n{them}: \"He can keep his paper. The field stays ours.\""},
	{"scene": "peaks", "pose": "all",
		"text": "Tashi: \"Good. Now that that's settled, the momos are getting cold.\""},
	{"scene": "night", "pose": "all",
		"text": "They would go home and grow corn, and grow old, just as promised.\nBut not yet. The mountains could have them for one more week."},
	{"scene": "peaks", "pose": "all", "title": "The End",
		"text": "Thank you for making the journey."},
]
