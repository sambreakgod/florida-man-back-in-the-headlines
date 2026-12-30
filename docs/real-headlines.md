# The Florida files

In free roam, press **Tab → Real headlines** or **Esc → Real headlines**. Pick a story, read the original headline and choose **Play headline**. Starting a challenge files your current run. Put down other objects, leave other vehicles and lose the sheriff before travelling.

The original reports are listed with their publisher and date. The five challenges are fictional adaptations. The newspaper quotes, scores and Jimmy’s exploits are invented. Each original article opens in your browser only when you choose it. You can play all five offline.

## Five front pages to collect

| Challenge | How to play with default controls | Original report |
| --- | --- | --- |
| Extra snappy | At Snap Shack, press **E** to lift the rubber gator. Let it settle. Aim the dotted arc through the serving window and press **Q**. A miss returns the toy to the start. | [CBS News / AP, 9 Feb 2016](https://www.cbsnews.com/news/joshua-james-florida-man-accused-of-throwing-gator-through-drive-thru-window/) |
| Bin there | Press **E** to pick up the green bin. Walk towards the wandering gator, face it and press **E** at the prompt. Carry it into the gold ring and press **E** again to let it go. | [News 6, 29 Sep 2021](https://www.clickorlando.com/news/local/2021/09/29/crazy-video-florida-man-captures-large-alligator-with-trash-can/) |
| London calling | Hold **W** to run in the floating wheel. Steer with **A** and **D**. You have 23 seconds from your first step to clear all three gates. Watch the current. Press **Space** to retry after a miss. | [Associated Press, 7 Sep 2023](https://apnews.com/article/e2c6f5fb62fa642cf0b43eb18d11644b) |
| Rush hour bass | Cast into the middle zone with **Space**. Press it again on the bite. Hold and release to keep the tension in the green. The boot and catfish give you another try. Street fish have no effect on pier records. | [News 6, 10 Oct 2024](https://www.clickorlando.com/news/local/2024/10/10/thats-america-florida-man-catches-fish-in-street-day-after-hurricane-milton/) |
| The grass lane | Drive the mower through three pairs of posts with **W**. Hold **Space** to brake and stop inside the gold inspection bay. Use **S** to reverse if you miss a gate or overshoot. | [Fox News, 11 Nov 2017](https://www.foxnews.com/us/drunk-florida-man-arrested-for-driving-lawn-mower-on-highway) |

On an Xbox-style pad use **Back** for the scrapbook, **Y** to interact, **RB** to throw, the **left stick** to move or steer and **A** for the fishing line, wheel retry and brake.

Win to print a Gator Creek Gazette front page. Try an outfit multiplier to improve the score. **Read your edition** shows your highest scoring copy, even if it drops out of the top five. These five pages bring the special edition collection to 30.

Use **Esc** to leave the wheel or fishing. For a free-roam challenge, choose **Tab → Real headlines → End challenge**. Continue keeps completed pages and scores. Unfinished challenges restart from the desk.

## Testing in Godot 4.3

Run both commands from the repository root. Each test uses a separate save.

```sh
godot --headless --fixed-fps 60 --path pc --script "$PWD/tools/headlines_test.gd"
godot --headless --fixed-fps 60 --path pc smoke.tscn -- --park-test
```

On a desktop, check window aiming and the throw preview, bin pickup and release, the wheel camera with each outfit, the flooded road, the brake cue, controller focus and switching back to the park. Check that selecting a story leaves the browser closed until you choose **Original article**.

Use stable IDs in `pc/news_desk.gd` for publisher information and fictional editions. The triggers live in `pc/real_challenges.gd`, `pc/atlantic.gd` and `pc/fishing.gd`. The challenge props use the existing park materials. Scores and best editions use the normal local save.
