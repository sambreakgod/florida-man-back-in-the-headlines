extends RefCounted
# Only the title, publication, date and URL in SOURCES belong to the real report.
# Each Gator Creek front page and witness line is fictional.
const SOURCES = {
	"takeout": [
		"Florida man accused of throwing gator through drive-thru window",
		"CBS News / AP", "9 FEB 2016",
		"https://www.cbsnews.com/news/joshua-james-florida-man-accused-of-throwing-gator-through-drive-thru-window/",
		"Creek Mart",
		"Pick up the rubber gator. Line up the dotted arc and throw it through the open serving window. A drop or a hit on the wall won’t count."
	],
	"recycle": [
		"CRAZY VIDEO: Florida man captures large alligator with trash can",
		"News 6 / WKMG", "29 SEP 2021",
		"https://www.clickorlando.com/news/local/2021/09/29/crazy-video-florida-man-captures-large-alligator-with-trash-can/",
		"Marsh bank",
		"Collect the green bin. Face the wandering gator and scoop it up when the prompt appears. Carry it to the gold ring and release it in the marsh."
	],
	"crossing": [
		"Florida man riding human-sized hamster wheel in Atlantic Ocean faces federal charges",
		"Associated Press", "7 SEP 2023",
		"https://apnews.com/article/e2c6f5fb62fa642cf0b43eb18d11644b",
		"Gator Creek channel",
		"Jimmy’s London trip starts in the swamp. Run inside the floating wheel and steer between three pairs of buoys before the clock runs out."
	],
	"street_bass": [
		"‘That’s America:’ Florida man catches fish IN STREET day after Hurricane Milton",
		"News 6 / WKMG", "10 OCT 2024",
		"https://www.clickorlando.com/news/local/2024/10/10/thats-america-florida-man-catches-fish-in-street-day-after-hurricane-milton/",
		"Flooded highway",
		"Cast into the middle zone on the flooded road. Hook a largemouth bass and keep the line tension in the green until you land it."
	],
	"slow_lane": [
		"Drunk Florida man arrested for driving lawn mower on highway",
		"Fox News", "11 NOV 2017",
		"https://www.foxnews.com/us/drunk-florida-man-arrested-for-driving-lawn-mower-on-highway",
		"County highway",
		"Jimmy’s carrying a case of soda. Ride the mower south through three highway gates in order, then brake inside the sheriff’s gold inspection bay."
	]
}
const STORIES = {
	"takeout": [
		["takeout"], "Extra snappy", "Throw the rubber gator through the window.",
		"Florida Man returns rubber gator to drive-thru, says he ordered a small",
		"“We asked if he wanted anything on the side,” said the cashier. “He said a pond.”"
	],
	"recycle": [
		["recycle"], "Bin there", "Take the wandering gator back to the marsh.",
		"Florida Man takes the bins out, comes back with one less alligator",
		"“He’s on the collection calendar now,” said June. “Every other Tuesday.”"
	],
	"crossing": [
		["crossing"], "London calling", "Clear three buoy gates in the water wheel.",
		"Florida Man sets off for England in hamster wheel, reaches opposite bank",
		"Jimmy’s passport was dry. His socks had applied for permanent residency."
	],
	"street_bass": [
		["street_bass"], "Rush hour bass", "Reel in a bass on the flooded highway.",
		"Florida Man catches dinner in passing lane, asks if there’s a limit on the road",
		"“Thirty-five,” said the sheriff. Jimmy reached for a bigger bucket."
	],
	"slow_lane": [
		["slow_lane"], "The grass lane", "Drive the mower through three gates and stop.",
		"Florida Man pulled over on highway mower, offers to do the central reservation",
		"“He handed me a coupon for the second lawn,” the sheriff reported."
	]
}


static func wrap_label(ui, parent, words, x, y, width, height, size, tint, face = null):
	var l = ui.label(parent, "", x, y, size, tint, face)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size = Vector2(width, height)
	l.text = words
	return l


static func duration(ms):
	return "%d.%03d s" % [ms / 1000, ms % 1000]


static func next_story(editions, selected):
	var ids = SOURCES.keys()
	var start = ids.find(selected)
	for offset in range(1, ids.size() + 1):
		var id = ids[(start + offset) % ids.size()]
		if not id in editions:
			return id
	return ""


static func draw(ui, selected):
	var c = ui.game.crazy
	var job = ui.game.news
	var count = 0
	for id in SOURCES:
		if id in c.editions:
			count += 1
	var panel = ui.panel
	ui.label(panel, "THE GATOR CREEK GAZETTE    /    FLORIDA FILES", 66, 35, 15, ui.AMBER)
	ui.label(panel, "Real headlines", 62, 56, 56, ui.CREAM, ui.serif)
	ui.label(panel, "%d / %d   •   Sunday edition" % [count, SOURCES.size()], 66, 139, 18)
	if count == SOURCES.size():
		var sunday = ui.button("Read Sunday edition", 690, 59, ui.sunday, 267)
		sunday.get_theme_stylebox("normal").bg_color = Color("97472c")
	else:
		ui.label(panel, "Collect all five to unlock Sunday’s front page.", 469, 69, 17, ui.AMBER)
	ui.button("Back to scores", 976, 59, ui.book, 232)
	var y = 193
	for id in SOURCES:
		var marker = "In print" if id in c.editions else "Play"
		if job.active == id:
			marker = "Active"
		var b = ui.button(STORIES[id][1] + "    /    " + marker, 66, y, ui.headlines.bind(id), 355)
		b.custom_minimum_size.y = 65
		if id == selected:
			b.get_theme_stylebox("normal").bg_color = Color("97472c")
			b.grab_focus()
		y += 77
	if job.active != "":
		ui.button("End challenge", 66, 596, job.abandon, 355)
	else:
		ui.button("Return to park", 66, 596, ui.resume, 355)
	var row = SOURCES[selected]
	var page = ui.rect(panel, 450, 139, 758, 426, ui.CREAM)
	var ink = ui.INK
	var rust = Color("8e3525")
	ui.rect(page, 32, 26, 694, 3, ink)
	ui.label(page, "ORIGINAL REPORT     /     " + row[1] + "     •     " + row[2], 32, 41, 15, rust)
	wrap_label(ui, page, row[0], 31, 76, 690, 123, 31, ink, ui.serif)
	ui.rect(page, 32, 204, 694, 2, ink)
	ui.label(page, "JIMMY’S VERSION     /     " + row[4].to_upper(), 32, 222, 16, rust)
	wrap_label(ui, page, row[5], 32, 259, 692, 113, 18, ink)
	var note = "Complete the challenge to print Jimmy’s front page."
	if selected in c.editions:
		note = "Best score   %d" % c.editions[selected].score
		if selected in job.best_ms:
			note += "      /      Fastest   " + duration(job.best_ms[selected])
	ui.label(page, note, 32, 380, 16, rust)
	var start = ui.button("Replay" if selected in c.editions else "Play headline",
		450, 596, job.start.bind(selected), 228)
	start.disabled = not job.can_start(selected)
	start.get_theme_stylebox("normal").bg_color = Color("97472c")
	var link = ui.button("Original article ↗", 692, 596, open_source.bind(ui, selected), 230)
	link.tooltip_text = row[3]
	if job.active == selected:
		ui.button("Resume challenge", 936, 596, ui.resume, 272)
		start.text = "Restart"
	elif selected in c.editions:
		ui.button("Read your edition", 936, 596, ui.read_real.bind(selected), 272)
	var tip = "Play files your current run. Only Original article opens a browser."
	if job.active != "":
		tip = "Restarting or playing another story ends the current attempt."
	if start.disabled:
		tip = job.block_reason(selected)
	ui.label(panel, tip, 66, 665, 15, ui.AMBER).name = "DeskHint"


static func open_source(ui, id):
	# Only the hard-coded publisher URL can be opened, never a saved value.
	var url = SOURCES[id][3]
	if OS.shell_open(url) != OK:
		ui.panel.get_node("DeskHint").text = "Couldn’t open the browser. Hover over Original article to see the link."


static func sunday(ui):
	var job = ui.game.news
	var copies = ui.game.crazy.editions
	var total = 0
	var timed = 0
	for id in SOURCES:
		total += copies[id].score
		timed += job.best_ms.get(id, 0)
	var ink = ui.INK
	var rust = Color("913524")
	var paper = ui.rect(ui.panel, 94, 30, 1092, 566, ui.CREAM)
	ui.label(paper, "The Gator Creek Gazette", 44, 15, 49, ink, ui.serif)
	ui.label(paper, "SUNDAY SPECIAL     /     5 OF 5", 748, 43, 16, rust)
	ui.rect(paper, 46, 86, 1000, 4, ink)
	ui.label(paper, "Florida Man runs out of Florida", 44, 103, 43, ink, ui.serif)
	ui.label(paper, "Editor sends Jimmy home for the weekend. He asks if he can take the mower.", 46, 170, 20, ink, ui.serif)
	ui.rect(paper, 46, 211, 1000, 2, ink)
	ui.label(paper, "THE WEEK IN GATOR CREEK", 46, 227, 15, rust)
	ui.label(paper, "BEST SCORE", 616, 227, 15, rust)
	ui.label(paper, "FASTEST", 871, 227, 15, rust)
	var y = 263
	for id in SOURCES:
		ui.label(paper, STORIES[id][1], 46, y, 19, ink)
		ui.label(paper, SOURCES[id][4], 307, y, 16, rust)
		ui.label(paper, str(copies[id].score), 616, y, 18, ink)
		var best = duration(job.best_ms[id]) if id in job.best_ms else "Untimed"
		ui.label(paper, best, 871, y, 18, ink)
		y += 43
	ui.rect(paper, 46, 481, 1000, 3, ink)
	ui.label(paper, "COMBINED PERSONAL BESTS", 46, 504, 16, rust)
	ui.label(paper, str(total), 616, 503, 19, ink)
	var combined = duration(timed) if job.best_ms.size() == SOURCES.size() else "Untimed"
	ui.label(paper, combined, 871, 503, 19, ink)
	ui.button("Real headlines", 94, 625, ui.headlines, 348).grab_focus()
	ui.button("Crazy scores", 466, 625, ui.book, 348)
	ui.button("Return to park", 838, 625, ui.resume, 348)
