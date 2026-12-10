import Toybox.Lang;

// The 4-day program from the "Pro Workout" sheet, the power block, and the IT band knee nights.
// Pure data and math only (no UI, no storage) so it can be unit tested.
// Media numbers index tools/moves.py (-1 = no animation).
module Program {

    const KIND_BAR = 0;   // barbell: warm-ups start at the empty bar
    const KIND_KB  = 1;   // kettlebell: weight is per bell
    const KIND_BW  = 2;   // bodyweight: reps only

    const WORK_SETS = 3;
    const REST_SECS = 120;   // rest after working sets only

    // Each day: name, gym lift, home lift, warm-up moves, aux pairs, finisher.
    // Lift = [name, kind, start weight, reps, step (+lb per completed session), note]
    // Aux  = [name, target, media]
    const DAYS = [
        {
            :name => "D1 Squat",
            :gym  => ["Front Squat", KIND_BAR, 135, 5, 10, "Power clean: bar to 95"],
            :home => ["Double-KB Front Squat", KIND_KB, 35, 5, 0, "Knees over toes"],
            :warm => ["Split stance Palloff press", "Knee + hip circles, pinch",
                      "Thoracic glides, back rolls", "Deep squat stretch",
                      "Spinal twist + open books", "Thread the needle"],
            :aux  => [["KB Top Press", "8 / arm", -1], ["2-Arm KB Swings", "15", -1],
                      ["SA Anti-Rotation", "10 / side", -1], ["Pull-ups", "5-8", -1]],
            :fin  => "Bike 30 min or swim 15 min"
        },
        {
            :name => "D2 Bench",
            :gym  => ["Bench Press", KIND_BAR, 135, 5, 5, "Snatch balance 3x3"],
            :home => ["Ring Push-ups", KIND_BW, 0, 10, 0, "Then dips 2 x max"],
            :warm => ["Split stance Palloff press", "Spinal twist + open books",
                      "Band press primer", "Knee + hip circles, pinch",
                      "Prone IYTO", "Dowel scap lift + squeeze"],
            :aux  => [["SL Deadlift (slow)", "6 / leg", 25], ["Two-Arm Row", "10", -1],
                      ["Hip Thrusts", "10", -1], ["SL Stair Steps", "8 / leg", -1]],
            :fin  => "Hip thrusts 10, KB windmill 8, hurricane press 8"
        },
        {
            :name => "D3 Deadlift",
            :gym  => ["Trap Bar Deadlift", KIND_BAR, 205, 5, 10, "RPE 7 max"],
            :home => ["Double-KB Deadlift", KIND_KB, 60, 5, 0, "Flat back, push floor"],
            :warm => ["Deep squat stretch", "Knee + hip circles, pinch",
                      "Split stance Palloff press", "Spinal twist + open books",
                      "Thoracic glides, back rolls", "Windmills"],
            :aux  => [["Reverse Step-down", "8 / leg", 6], ["Pull-ups", "5-8", -1],
                      ["Suitcase Carry", "40 m / side", -1], ["Toes to Bar", "8", -1]],
            :fin  => "Stairs 10 min or run 1-2 mi"
        },
        {
            :name => "D4 Press",
            :gym  => ["Overhead Press", KIND_BAR, 85, 5, 5, "Glutes tight, no lean"],
            :home => ["Double-KB Press", KIND_KB, 25, 5, 0, "Ribs down"],
            :warm => ["Thread the needle", "Spinal twist + open books",
                      "Band press primer", "Thoracic glides, back rolls",
                      "Prone IYTO", "Split stance Palloff press"],
            :aux  => [["Bulgarian Split Squat", "8 / leg", 26], ["Low Row", "10", -1],
                      ["Farmers Carry", "40 m", -1], ["2-Arm KB Swings", "15", -1]],
            :fin  => "Easy bike 15 min or mobility 5 min"
        }
    ];

    // Power block: after warm-up, before strength. Locked until Jan 1 2027 (knee first).
    // Broad + multi-direction jumps join from Jan 15 (after 2 weeks of easier jumps).
    // Power = [name, sets, target, media]
    const POWER_START_DAY = 20819;   // 2027-01-01
    const POWER_PHASE2_DAY = 20833;  // 2027-01-15
    const POWER_EASY = [
        ["Box Jumps", 3, "3 reps, step down", 22],
        ["Lateral Pogos", 2, "30 s, quick feet", 21],
        ["Box Jumps", 3, "3 reps, step down", 22],
        ["Lateral Pogos", 2, "30 s, quick feet", 21]
    ];
    const POWER_FULL = [
        ["Box Jumps", 3, "3 reps, step down", 22],
        ["Lateral Pogos", 2, "30 s, quick feet", 21],
        ["Broad Jumps", 3, "3 reps, stick it", 23],
        ["Multi-dir Jumps", 3, "3 / direction", 24]
    ];

    // Knee nights rotate A, B, C starting Dec 10 2026 (matches Google Calendar).
    // Move = [name, sets, media, cue for moves without animation]
    const ROLL = ["Roll + Flex/Extend", "2 min, around the ITB", 7, ""];
    const KNEE_BASE = [
        [["RFE Split Squat", "2x8 / leg, slow down", 0, ""],
         ["Glute Med Band", "2x10 / leg", 8, ""],
         ["Copenhagen Short", "2x20 s / side", 9, ""],
         ["Clamshells", "2x15 / side", -1, "Band above knees. Heels together, lift the knee, pause, lower slowly."],
         ["Thomas Stretch", "2x30 s / leg", 1, ""],
         ROLL],
        [["Hip Ext to Abd", "2x8 / leg, band", 2, ""],
         ["Bridge + Squeeze", "2x10", 4, ""],
         ["Band TKE", "2x15 / leg", 10, ""],
         ["Slider Lunge", "2x8 / side", 5, ""],
         ["Hamstring Stretch", "30 s / leg", 11, ""],
         ROLL],
        [["Foot-Wall RDL", "2x8 / leg, KB", 3, ""],
         ["Reverse Step-down", "2x8 / leg, slow", 6, ""],
         ["Tib Raises", "2x12", 18, ""],
         ["Wall Calf Raise", "2x12 / leg", 19, ""],
         ["Bent-Knee Calf", "2x10", 20, ""],
         ROLL]
    ];
    // Advanced: after 2 weeks with no knee pain.
    const KNEE_ADV = [
        [["RFE Split Squat", "3x8 / leg, slow down", 0, ""],
         ["Glute Med Band", "3x10 / leg", 8, ""],
         ["Copenhagen Bridge", "2x8 / side", 16, ""],
         ["Reverse Copenhagen", "2x8 / side", 17, ""],
         ["Thomas Stretch", "2x30 s / leg", 1, ""],
         ROLL],
        [["Hip Ext to Abd", "3x8 / leg, band", 2, ""],
         ["SL Hamstring Bridge", "2x8 / leg", 12, ""],
         ["Spanish Squat", "2x10, slow down", 13, ""],
         ["Band TKE", "2x15 / leg", 10, ""],
         ["Slider Lunge", "2x8 / side", 5, ""],
         ["Hamstring Stretch", "30 s / leg", 11, ""],
         ROLL],
        [["Foot-Wall RDL", "3x8 / leg, KB", 3, ""],
         ["SL Box Lowers", "2x6 / leg", 14, ""],
         ["Nordic Curl", "2x4, slow", 15, ""],
         ["Tib Raises", "2x12", 18, ""],
         ["Wall Calf Raise", "2x12 / leg", 19, ""],
         ["Bent-Knee Calf", "2x10", 20, ""],
         ROLL]
    ];
    const KNEE_EPOCH_DAY = 20797;   // 2026-12-10 = night A

    function round5(x as Float) as Number {
        return (((x / 5.0) + 0.5).toNumber()) * 5;
    }

    // Warm-up sets before the working sets: [[weight, reps], ...]. No rest timer on these.
    function warmupSets(kind as Number, work as Number) as Array<Array<Number> > {
        var out = [] as Array<Array<Number> >;
        if (kind == KIND_BW) {
            return out;
        }
        if (kind == KIND_KB) {
            if (work >= 20) {
                out.add([round5(work * 0.6), 5]);
            }
            return out;
        }
        out.add([45, 5]);
        var mid = round5(work * 0.6);
        if (mid >= 65 && mid < work) {
            out.add([mid, 5]);
        }
        var top = round5(work * 0.8);
        if (work >= 135 && top > mid && top < work) {
            out.add([top, 3]);
        }
        return out;
    }

    // Week of the 4-week cycle from completed strength sessions: 1-3 = build, 4 = dead week.
    function weekOf(done as Number) as Number {
        return (done / 4) % 4 + 1;
    }

    // Rotation D1 > D2 > D3 > D4, starting where you left off (D3 Deadlift, Dec 2026).
    // Run it backwards or out of order any time with START on the day row.
    const START_DAY = 2;

    function suggestedDay(done as Number) as Number {
        return (done + START_DAY) % 4;
    }

    // Dead week: 60% of the working weight, no increase afterwards.
    function plannedWeight(kind as Number, base as Number, week as Number) as Number {
        if (week == 4 && kind != KIND_BW) {
            var w = round5(base * 0.6);
            return (kind == KIND_BAR && w < 45) ? 45 : w;
        }
        return base;
    }

    // Next base weight after a session. lowest = lightest working set actually done,
    // allHit = every working set done at full reps.
    function nextBase(base as Number, step as Number, week as Number,
            lowest as Number, allHit as Boolean) as Number {
        if (week == 4) {
            return base;
        }
        if (lowest < base) {
            return lowest;          // you dropped the weight: start there next time
        }
        return allHit ? base + step : base;
    }

    function kneeNight(epochDay as Number) as Number {
        var d = (epochDay - KNEE_EPOCH_DAY) % 3;
        return d < 0 ? d + 3 : d;
    }

    function nightLetter(n as Number) as String {
        return ["A", "B", "C"][n] as String;
    }

    function kneeMoves(night as Number, advanced as Boolean) as Array {
        return (advanced ? KNEE_ADV : KNEE_BASE)[night] as Array;
    }

    // Power move for a day, or null while locked.
    function powerMove(day as Number, epochDay as Number) as Array? {
        if (epochDay < POWER_START_DAY) {
            return null;
        }
        return (epochDay < POWER_PHASE2_DAY ? POWER_EASY : POWER_FULL)[day] as Array;
    }
}
