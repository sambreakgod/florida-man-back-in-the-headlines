extends RefCounted
# Archive IDs are save keys. Most specific lead story wins the front page.
# A single run may still collect several different editions.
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


static func matches(tags):
	var found = []
	for id in STORIES:
		if tags.has_all(STORIES[id][0]):
			found.append(id)
	return found


static func headline(id, tags):
	if id == "annulment" and tags.has_all(["mower_wedding", "On fire", "suite"]):
		return "Florida Man in flaming dress jumps wedding cake on leopard mower, gets divorced for free parking"
	return STORIES[id][3]
