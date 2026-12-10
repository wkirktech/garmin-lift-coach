# Lift Coach

A Connect IQ watch app for a 4-day strength program (3 build weeks + 1 dead week), with IT band knee rehab nights built in. Made for the Garmin Instinct 3 AMOLED.

![Today, warm-up, strength set, rest timer](docs/screens.png)

## What it does

- **Today screen:** day (D1 Squat, D2 Bench, D3 Deadlift, D4 Press), week of the cycle, gym or home, and a check for each part: warm-up, strength, aux circuit, finisher, knee night.
- **Warm-up checklist:** 6 mobility moves for the day. START ticks one.
- **Strength block:** one set per screen with weight and reps filled in. START = done as shown, UP/DOWN = ±5 lb, hold UP = one rep less. Warm-up sets go straight to the next set; a **2:00 rest timer runs only between working sets** and buzzes when it ends.
- **Aux circuit:** two pairs, 3 rounds each, no timer.
- **Knee night A/B/C:** tonight's IT band moves with a looping animation. The nights rotate every day (A = Dec 10, 2026).
- **Saves a Strength Training activity** with heart rate. Each set is a lap with developer fields `set_weight`, `set_reps`, `set_kind` (0 warm-up, 1 working, 2 aux, 3 knee, 4 warm-up done). The session gets `lift_day`, `lift_week`, `done_flags`, `at_home`.
- **Progression:** all working sets at full reps adds 10 lb (squat, deadlift) or 5 lb (bench, press) next time. Lower the weight and it starts there next time. Dead week uses 60% and changes nothing.

Buttons: UP/DOWN move, START selects, BACK opens Save / Keep going / Discard.

## Animations (kept out of git)

The knee animations are cut from an Instagram reel that belongs to its creator, so they are not in this repo. Make them from your own video, or use drawn placeholder cards:

```
python tools/make_media.py --video "C:/path/reel.mp4"   # 7 moves x 6 frames, plus the app icon
python tools/make_media.py                              # placeholders, no video needed
```

This writes `resources-media/` and `source-media/Media.mc` (both git-ignored). Run it once before the first build. Needs Python with Pillow, plus ffmpeg for `--video`.

## Build and test

```
monkeyc -f monkey.jungle -d instinct3amoled45mm -o bin/LiftCoach-instinct3amoled45mm.prg -y developer_key.der
monkeyc -f monkey.jungle -d instinct3amoled45mm -o bin/test.prg -y developer_key.der -t
monkeydo bin/test.prg instinct3amoled45mm /t
```

In Git Bash, set `MSYS_NO_PATHCONV=1` for the `/t` flag.

## Install

Copy `bin/LiftCoach-instinct3amoled45mm.prg` to the watch's `GARMIN\Apps` folder and unplug. It shows up in the apps list as **Lift Coach**.

## Program

Weights, exercises and knee nights live in `source/Program.mc`. Starting weights are for a comeback after time off: front squat 135, bench 135, trap bar deadlift 205, press 85. Home days swap in kettlebell and bodyweight lifts.
