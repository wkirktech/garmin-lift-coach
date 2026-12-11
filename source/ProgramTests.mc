import Toybox.Lang;
import Toybox.Test;

// Build with -t, run with monkeydo /t.

(:test)
function warmupsForHeavyBar(logger as Logger) as Boolean {
    var w = Program.warmupSets(Program.KIND_BAR, 205);   // 45x5, 125x5, 165x3
    return w.size() == 3 && w[0][0] == 45 && w[1][0] == 125 && w[2][0] == 165 && w[2][1] == 3;
}

(:test)
function warmupsForLightBar(logger as Logger) as Boolean {
    var w = Program.warmupSets(Program.KIND_BAR, 85);    // 45x5 only (60% = 50 is too close)
    return w.size() == 1 && w[0][0] == 45;
}

(:test)
function warmupsForKettlebellAndBodyweight(logger as Logger) as Boolean {
    var kb = Program.warmupSets(Program.KIND_KB, 35);    // one set at 20
    var bw = Program.warmupSets(Program.KIND_BW, 0);
    return kb.size() == 1 && kb[0][0] == 20 && bw.size() == 0;
}

(:test)
function weekCycleHasDeadWeek(logger as Logger) as Boolean {
    return Program.weekOf(0) == 1 && Program.weekOf(4) == 2 && Program.weekOf(11) == 3
        && Program.weekOf(12) == 4 && Program.weekOf(16) == 1
        && Program.suggestedDay(0) == 2 && Program.suggestedDay(1) == 3 && Program.suggestedDay(2) == 0;
}

(:test)
function deadWeekIsLighter(logger as Logger) as Boolean {
    return Program.plannedWeight(Program.KIND_BAR, 135, 4) == 80
        && Program.plannedWeight(Program.KIND_BAR, 65, 4) == 45
        && Program.plannedWeight(Program.KIND_BAR, 135, 2) == 135;
}

(:test)
function progression(logger as Logger) as Boolean {
    var up = Program.nextBase(135, 10, 1, 135, true) == 145;      // all sets hit
    var hold = Program.nextBase(135, 10, 1, 135, false) == 135;   // missed reps
    var drop = Program.nextBase(135, 10, 2, 125, true) == 125;    // lowered the weight
    var dead = Program.nextBase(135, 10, 4, 80, true) == 135;     // dead week: no change
    return up && hold && drop && dead;
}

(:test)
function kneeNightsMatchCalendar(logger as Logger) as Boolean {
    // Dec 10 = A, Dec 11 = B, Dec 12 = C, Dec 13 = A, Dec 30 = C
    var e = Program.KNEE_EPOCH_DAY;
    return Program.kneeNight(e) == 0 && Program.kneeNight(e + 1) == 1
        && Program.kneeNight(e + 2) == 2 && Program.kneeNight(e + 3) == 0
        && Program.kneeNight(e + 20) == 2 && Program.kneeNight(e - 1) == 2;
}

(:test)
function kneeLevelsAndPowerGate(logger as Logger) as Boolean {
    var baseA = Program.kneeMoves(0, false);
    var advC = Program.kneeMoves(2, true);
    var locked = Program.powerMove(0, Program.POWER_START_DAY - 1) == null;
    var easy = Program.powerMove(2, Program.POWER_START_DAY) as Array;
    var full = Program.powerMove(2, Program.POWER_PHASE2_DAY) as Array;
    return baseA.size() == 4 && advC.size() == 7 && locked
        && (easy[0] as String).equals("Box Jumps") && (full[0] as String).equals("Broad Jumps");
}

(:test)
function mediaIndexesExist(logger as Logger) as Boolean {
    // every animated move must point at a real media entry
    for (var adv = 0; adv < 2; adv++) {
        for (var n = 0; n < 3; n++) {
            var ms = Program.kneeMoves(n, adv == 1);
            for (var i = 0; i < ms.size(); i++) {
                if (((ms[i] as Array)[2] as Number) >= Media.COUNT) { return false; }
            }
        }
    }
    return true;
}
