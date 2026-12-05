# Notes for App Review

Text of `appStoreReviewDetail.notes` for Stowa 1.0. The demo account e-mail and code live in the "Sign-in information" fields, not here: `tool/store/fill_asc_listing.py` takes them from `~/keys/stowa-review.env` and never commits them. Seconds `[0:00]` point to the video attached to this submission (App Review attachment only: the demo account shows in it, so it is not published anywhere).

---

Stowa is a notes app: you type a thought into one bar, and it saves the note in a split second, files it into a folder, adds tags and finds the reminder in the text. Notes are plain Markdown files in the app's Documents folder.

SIGN-IN (only needed for Stowa Sync)
1. Settings → Sign in.
2. Enter the e-mail from "User name", tap Get code, enter the code from "Password". No e-mail is sent to this address: the code is fixed for review.
3. The account has an active Stowa Sync subscription, so demo notes arrive from the cloud within seconds [0:06].
Everything except syncing works without an account.

IN-APP PURCHASE
Stowa Sync is the only paid feature: auto-renewable subscriptions for 1 month, 3 months and 1 year (group "Stowa"): sync between devices, cloud storage for files, version history. Settings → Get a subscription shows the plans, Restore purchase, Terms and Privacy. The review account already has a subscription granted by us, so on it this screen shows the active subscription; to buy with a Sandbox Apple ID, sign out (Settings → account → Sign out) or use the app without signing in.

AI SORTING (optional, the user's own key)
Stowa has no built-in AI and no AI server of its own. In Settings → AI sorting the user pastes their own API key (OpenRouter, Anthropic, OpenAI and others). Before the first note is sent, Stowa names the provider and its address, lists what is sent (note text, voice note transcripts, text of linked pages, images if the model can see them) and waits for Allow (guideline 5.1.2(i)). Choosing another provider asks again. "Not now" keeps the key and turns AI sorting off. Without a key, notes are sorted by on-device rules.
We don't attach an AI key: AI sorting runs only on the user's own key, and the app is fully usable without one. Any provider key you have (for example OpenRouter or Anthropic) works if you want to see it.

PERMISSIONS: when each is asked and what stops working without it
• Location, While Using: asked when you tap Remind → "Remind me here" on a note, "I'm here now" when saving a place, or turn on "Remember where it was saved". Without it you can't set a place reminder [0:10].
• Location, Always: asked only after a place reminder exists. Stowa first explains in a banner ("To remind you at a place, Stowa uses your location in the background, even when the app is closed"), then iOS asks. Used for region monitoring of the places the user chose, so the reminder arrives when they get there with the app closed [0:48]. Without it the reminder only works while Stowa is open. The video shows the reminder arriving with the app closed [2:04–2:22].
• Notifications: asked right after the first reminder is set [0:32]. Without it reminders stay silent.
• Microphone: asked when you record a voice note (the mic button in the bar) [1:02].
• Photos: asked when you open the + tray, which shows recent photos to attach [1:26]. Without it you can still pick photos with the system picker.
• Save to Photos: asked when you tap Save on a photo inside a note.
• Camera: the camera button in the + tray. Not in the video: the Simulator has no camera.
• Face ID: Settings → Privacy → Create a code → Face ID. Unlocks the app and hidden folders instead of the code.
• Background fetch and processing: the evening "look later" reminder and finishing AI sorting of notes saved while the app was closed. No location is read in the background except the region monitoring above.

ELSEWHERE IN THE APP
• Share from other apps: Safari → Share → Stowa saves the link or photo as a note.
• Widgets: a quick-capture bar and a note widget for the Home Screen.
• iPad: from 744 points wide, Stowa shows a workspace with tabs, split windows and side panels; files dragged from Files land on a canvas.
• Delete account: Settings → account → Delete account [1:42]. Please don't confirm it on the review account: the demo notes would be erased.
