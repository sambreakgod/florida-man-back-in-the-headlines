extends RefCounted
# Archive IDs are save keys. Most specific lead story wins the front page.
# A single run may still collect several different editions.
const REAL = preload("res://news_desk.gd").STORIES
const RIDE_STORIES = {
	"royal_flush":
	[
		["royal_flush"],
		"Royal flush",
		"King on a throne. Flush three linked stalls.",
		"Florida Man flushes three businesses from his throne, declares himself king of the county",
		"The council voted to recognise Jimmy’s seat but refused to lift the lid."
	],
	"chicken_cake":
	[
		["chicken_clear", "boost_ramp"],
		"Poultry in motion",
		"Chicken suit. Boost off the ramp and clear the cake.",
		"Florida Man crosses road in chicken suit, flies over wedding cake in rocket trolley",
		"Asked why he crossed, Jimmy pointed out that the parking was free on the other side."
	],
	"express":
	[
		["express"],
		"Express checkout",
		"Boost the trolley straight into a stand.",
		"Florida Man returns shopping trolley at speed, takes entire produce section with him",
		"The cashier confirmed Jimmy had fewer than ten items when he started."
	],
	"waterfront":
	[
		["boost_launch"],
		"Pier pressure",
		"Fire the trolley boosters off the pier.",
		"Florida Man puts shopping trolley into orbit, still wants his deposit back",
		"The tracking number currently puts the delivery somewhere over the swamp."
	],
	"crown":
	[
		["royal_chain"],
		"Royal decree",
		"As king, break three stands in one reaction.",
		"Florida Man crowns himself king, immediately abolishes local commerce",
		"“I thought I was cutting a ribbon,” said Jimmy."
	],
	"chicken_throw":
	[
		["chicken_airthrow"],
		"Fowl play",
		"Throw a prop in mid-air as a chicken.",
		"Florida Man in chicken suit lays first airborne littering charge",
		"The sheriff declined to speculate on which came first."
	],
	"flush":
	[
		["flush"],
		"Plumbing emergency",
		"Hit a stall with the throne’s water jet.",
		"Florida Man installs outdoor plumbing at market without permission",
		"“Technically it is a public convenience,” the owner conceded."
	]
}
const CHAIN_STORIES = {
	"spare":
	[
		["spare"],
		"Spare no expense",
		"Hit stand six with a tyre. Try the gold ring.",
		"Florida Man flattens six shops with one spare tyre, claims roadside assistance",
		"“We said change the tyre,” said Moe. “He changed the entire business district.”"
	],
	"market_day":
	[
		["market_day"],
		"Going out of business",
		"Break five stands in one chain reaction.",
		"Florida Man closes five businesses in two seconds, wins local efficiency award",
		"The Chamber of Commerce asked Jimmy to stop helping."
	],
	"pink_chain":
	[
		["pink_chain"],
		"Bird of prey",
		"Start a chain with a thrown plastic flamingo.",
		"Florida Man’s flamingo destroys roadside market, still standing on one leg",
		"“It was pink, it was fast and it left no fingerprints,” said the sheriff."
	],
	"motor_show":
	[
		["motor_show"],
		"Drive-in cinema",
		"Set off fireworks in a vehicle chain.",
		"Florida Man invents drive-through fireworks show, forgets to sell tickets",
		"The insurance company would like to know which way the audience was facing."
	],
	"kick_chain":
	[
		["kick_chain"],
		"Foot traffic",
		"Start a chain with a kick.",
		"Florida Man brings foot traffic to struggling stores, leaves one shoe",
		"Business was booming for almost a full second."
	],
	"airmail":
	[
		["airmail"],
		"Air mail",
		"Launch a mailbox with fizz or fireworks.",
		"Florida Man upgrades entire mailbox to express delivery",
		"Burt’s bills arrived three lots early."
	],
	"hot_sale":
	[
		["hot_sale"],
		"Fire sale",
		"Stay close to bursting fireworks.",
		"Florida Man asks for a light, gets entire Fourth of July",
		"Witnesses report that Jimmy is now visible from both ends of the county."
	],
	"fruit_punch":
	[
		["fruit_punch"],
		"Fruit punch",
		"Send a whole melon into another stand.",
		"Florida Man successfully delivers watermelon, customer still inside other shop",
		"“Free delivery,” said Jimmy. “Didn’t promise it would be seedless.”"
	]
}
const STORIES = {
	"annulment":
	[
		["wedding", "clear", "divorce", "Dress"],
		"Till tow do us part",
		"In a dress, wed, clear the cake and get divorced.",
		"Florida Man clears wedding cake in a dress, files for divorce before the icing sets",
		"“I only stepped outside to move the car,” said the photographer. “I missed the marriage.”"
	],
	"parking":
	[
		["divorce", "suite"],
		"Room for one",
		"Bust the papers, then stop in the honeymoon bay.",
		"Florida Man takes half the parking lot in divorce settlement",
		"The court awarded Jimmy the painted rectangle. His former spouse kept the shade."
	],
	"coldfeet":
	[
		["backwards", "wedding"],
		"Cold feet",
		"Reverse through the wedding arch at speed.",
		"Florida Man backs out of wedding, accidentally gets married",
		"The officiant heard three beeps, which is legally binding in Gator Creek."
	],
	"icing":
	[
		["wedding", "frosting"],
		"Cut the cake",
		"Wed, then hit the cake at ground level.",
		"Florida Man cuts wedding cake with front axle, serves sixty",
		"Guests were encouraged to collect their slice from the windscreen."
	],
	"mowed":
	[
		["mower_wedding"],
		"Just mowed",
		"Drive the leopard mower through the arch.",
		"Florida Man marries lawn mower, lists entire trailer park as dependents",
		"Jimmy promised to love, honour and change the oil every fifty hours."
	],
	"bouquet":
	[
		["pink_bouquet"],
		"The bouquet",
		"Throw a flamingo through the chapel arch.",
		"Florida Man tosses plastic flamingo at wedding, bird catches bouquet",
		"“That makes him next,” said June. “I hope he finds somebody with a nice lawn.”"
	],
	"valet":
	[
		["air_dent"],
		"Valet parking",
		"Jump and hit a parked vehicle with your throw.",
		"Florida Man invents airborne valet service, returns car with extra dent",
		"The first customer left a one-star review and a forwarding address for the bill."
	],
	"poolside":
	[
		["air_pool"],
		"High dive",
		"Jump and throw the pool cone into its ring.",
		"Florida Man enters traffic cone in diving trials, appeals perfect score",
		"One judge praised the entry. Two others were waiting for the road to reopen."
	],
	"birdshot":
	[
		["air_bird"],
		"Early bird",
		"Jump and throw Jimmy’s flamingo into Burt’s yard.",
		"Florida Man teaches lawn ornament to fly, neighbour demands landing fee",
		"Burt has painted a runway down the driveway and started charging for baggage."
	],
	"reptile":
	[
		["mower_gator", "Dress", "On fire", "launch"],
		"Close shave",
		"Dress, burning mower, pier jump and gator landing.",
		"Florida Man in flaming dress lands mower on gator, calls it a close shave",
		"“He said he was taking a little off the top,” said Burt. “I thought he meant the lawn.”"
	]
}


static func story(id):
	if id in REAL:
		return REAL[id]
	return (
		RIDE_STORIES[id]
		if id in RIDE_STORIES
		else (CHAIN_STORIES[id] if id in CHAIN_STORIES else STORIES[id])
	)


static func total():
	return REAL.size() + STORIES.size() + CHAIN_STORIES.size() + RIDE_STORIES.size()


static func matches(tags):
	var found = []
	for section in [REAL, RIDE_STORIES, CHAIN_STORIES, STORIES]:
		for id in section:
			if tags.has_all(section[id][0]):
				found.append(id)
	return found


static func headline(id, tags):
	if id == "royal_flush" and "On fire" in tags:
		return "Florida Man on fire flushes three businesses from his throne, forgets to put himself out"
	if id == "chicken_cake" and "suite" in tags:
		return "Florida Man flies over wedding cake in chicken suit, parks shopping trolley in honeymoon suite"
	if id == "market_day" and "flamingo_market" in tags:
		return "Florida Man shuts down five businesses with one plastic flamingo, wins efficiency award"
	if id == "market_day" and "kick_market" in tags:
		return "Florida Man closes five businesses with one kick, calls it economic reform"
	if id == "annulment" and tags.has_all(["mower_wedding", "On fire", "suite"]):
		return "Florida Man in flaming dress jumps wedding cake on leopard mower, gets divorced for free parking"
	return story(id)[3]
