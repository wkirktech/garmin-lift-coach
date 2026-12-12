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

// ---- shape checks: every list a clip can be attached to ----
// Moves are positional arrays, so one missing value shifts every field after it and the
// app crashes on that screen. These checks catch that, and a media number past the end of
// the media list, before anything goes on the watch. When a new list gets clips, add it here.

function okMedia(m as Object?) as Boolean {
    return (m instanceof Number) && (m as Number) >= -1 && (m as Number) < Media.COUNT;
}

function okRow(row as Object?, size as Number, logger as Logger, where as String) as Boolean {
    if (!(row instanceof Array) || (row as Array).size() != size) {
        logger.debug("wrong size: " + where);
        return false;
    }
    return true;
}

(:test)
function liftDaysAreWellFormed(logger as Logger) as Boolean {
    for (var d = 0; d < Program.DAYS.size(); d++) {
        var day = Program.DAYS[d] as Dictionary;
        var syms = [:gym, :home] as Array<Symbol>;
        for (var k = 0; k < 2; k++) {
            var l = day[syms[k]];   // [name, kind, weight, reps, step, note]
            if (!okRow(l, 6, logger, "day " + d + " lift " + k)) { return false; }
            var a = l as Array;
            if (!(a[0] instanceof String) || !(a[1] instanceof Number) || !(a[2] instanceof Number)
                    || !(a[3] instanceof Number) || !(a[4] instanceof Number) || !(a[5] instanceof String)) {
                logger.debug("bad lift day " + d + " / " + k); return false;
            }
        }
        var aux = day[:aux] as Array;   // [name, target, media]
        if (aux.size() % 2 != 0) { logger.debug("aux must be pairs, day " + d); return false; }
        for (var i = 0; i < aux.size(); i++) {
            if (!okRow(aux[i], 3, logger, "day " + d + " aux " + i)) { return false; }
            var x = aux[i] as Array;
            if (!(x[0] instanceof String) || !(x[1] instanceof String) || !okMedia(x[2])) {
                logger.debug("bad aux day " + d + " / " + i); return false;
            }
        }
        var warm = day[:warm] as Array;
        for (var i = 0; i < warm.size(); i++) {
            if (!(warm[i] instanceof String)) { logger.debug("bad warm-up day " + d + " / " + i); return false; }
        }
        if (!(day[:name] instanceof String) || !(day[:fin] instanceof String)) { return false; }
    }
    return true;
}

(:test)
function powerAndKneeAreWellFormed(logger as Logger) as Boolean {
    var power = [Program.POWER_EASY, Program.POWER_FULL] as Array<Array>;
    for (var p = 0; p < 2; p++) {
        if (power[p].size() != Program.DAYS.size()) { logger.debug("power needs one move per day"); return false; }
        for (var i = 0; i < power[p].size(); i++) {   // [name, sets, target, media]
            if (!okRow(power[p][i], 4, logger, "power " + p + " / " + i)) { return false; }
            var x = power[p][i] as Array;
            if (!(x[0] instanceof String) || !(x[1] instanceof Number) || !(x[2] instanceof String) || !okMedia(x[3])) {
                logger.debug("bad power " + p + " / " + i); return false;
            }
        }
    }
    for (var adv = 0; adv < 2; adv++) {
        for (var n = 0; n < 3; n++) {
            var ms = Program.kneeMoves(n, adv == 1);   // [name, sets, media, cue]
            for (var i = 0; i < ms.size(); i++) {
                if (!okRow(ms[i], 4, logger, "knee " + adv + "/" + n + "/" + i)) { return false; }
                var x = ms[i] as Array;
                if (!(x[0] instanceof String) || !(x[1] instanceof String) || !okMedia(x[2]) || !(x[3] instanceof String)) {
                    logger.debug("bad knee move " + adv + "/" + n + "/" + i); return false;
                }
            }
        }
    }
    return true;
}

(:test)
function yogaIsWellFormed(logger as Logger) as Boolean {
    var poses = Program.YOGA_POSES;   // [name, cue, media]
    for (var i = 0; i < poses.size(); i++) {
        if (!okRow(poses[i], 3, logger, "yoga pose " + i)) { return false; }
        var x = poses[i] as Array;
        if (!(x[0] instanceof String) || !(x[1] instanceof String) || !okMedia(x[2])) {
            logger.debug("bad yoga pose " + i); return false;
        }
    }
    var flow = Program.YOGA_FLOW;     // [pose, what to do]
    for (var i = 0; i < flow.size(); i++) {
        if (!okRow(flow[i], 2, logger, "yoga step " + i)) { return false; }
        var x = flow[i] as Array;
        if (!(x[0] instanceof Number) || (x[0] as Number) < 0 || (x[0] as Number) >= poses.size()
                || !(x[1] instanceof String)) {
            logger.debug("bad yoga step " + i); return false;
        }
    }
    return true;
}

function countsFor(items as Array, tops as Array<Number>) as Array<Number> {
    var c = [] as Array<Number>;
    for (var i = 0; i < items.size(); i++) { c.add(Program.homeSetCount(items[i] as Array, tops[i])); }
    return c;
}

(:test)
function homeLaddersAndRotation(logger as Logger) as Boolean {
    var vest = Program.HOME[0] as Array;   // pull-ups/dips 3-2-1 paired, negatives, HLR 3, plank 2 + 1
    var v = Program.homeSteps(vest, countsFor(vest, [3, 3, 0, 8, 60, 0]));
    var bw = Program.HOME[2] as Array;     // 8-7-6-5-4 paired, negatives, HLR 3, plank 2 + 1
    var b = Program.homeSteps(bw, countsFor(bw, [8, 8, 0, 8, 60, 0]));
    var legs = Program.HOME[1] as Array;
    var l = Program.homeSteps(legs, countsFor(legs, [10, 6, 8, 60, 0, 15]));
    var pull = vest[0] as Array;
    var pullBw = bw[0] as Array;
    return v.size() == 13 && v[0][0] == 0 && v[1][0] == 1 && v[2][0] == 0 && v[2][1] == 2 && v[6][0] == 2
        && b.size() == 17 && b[9][0] == 1 && b[9][1] == 5 && b[10][0] == 2 && l.size() == 14
        && Program.homeGoal(pull, 3, 1) == 3 && Program.homeGoal(pull, 3, 3) == 1
        && Program.homeGoal(pullBw, 8, 5) == 4
        && Program.nextLadderTop(pull, 3, true) == 4 && Program.nextLadderTop(pull, 5, true) == 5
        && Program.nextLadderTop(pull, 3, false) == 3 && Program.nextLadderTop(pullBw, 8, true) == 8
        && Program.homeRotation(0) == 0 && Program.homeRotation(1) == 1
        && Program.homeRotation(2) == 2 && Program.homeRotation(3) == 1 && Program.homeRotation(4) == 0;
}

(:test)
function homeProgression(logger as Logger) as Boolean {
    return Program.nextSetReps(5, true, 10) == 6 && Program.nextSetReps(5, true, 9) == 5
        && Program.nextSetReps(5, false, 15) == 5 && Program.nextSetReps(8, true, 20) == 8
        && Program.nextHold(60, 90) == 70 && Program.nextHold(60, 89) == 60;
}

(:test)
function yogaFlowIsValid(logger as Logger) as Boolean {
    var flow = Program.YOGA_FLOW;
    for (var i = 0; i < flow.size(); i++) {
        var p = (flow[i] as Array)[0] as Number;
        if (p < 0 || p >= Program.YOGA_POSES.size()) { return false; }
        var m = (Program.YOGA_POSES[p] as Array)[2] as Number;
        if (m >= Media.COUNT) { return false; }
    }
    return flow.size() == 60 && Program.modeFor(1) == Program.MODE_YOGA && Program.modeFor(3) == Program.MODE_LIFT;
}

(:test)
function homeItemsAreWellFormed(logger as Logger) as Boolean {
    for (var d = 0; d < Program.HOME.size(); d++) {
        var items = Program.HOME[d] as Array;
        for (var i = 0; i < items.size(); i++) {
            var it = items[i] as Array;
            if (it.size() != 9 || !(it[0] instanceof String) || !(it[5] instanceof String)
                    || !(it[6] instanceof String) || !(it[7] instanceof Boolean) || !okMedia(it[8])
                    || !(it[1] instanceof Number) || !(it[2] instanceof Number) || !(it[3] instanceof Number)
                    || !(it[4] instanceof Number)) {
                logger.debug("bad home item " + d + "/" + i);
                return false;
            }
            // A burnout / hold-max key must be another item's key + "B" (it drives that progression).
            var t = it[1] as Number;
            if (t == Program.HT_BURN || t == Program.HT_HOLDMAX) {
                var key = it[5] as String;
                var base = key.substring(0, key.length() - 1);
                var found = key.substring(key.length() - 1, key.length()).equals("B") ? false : true;
                for (var j = 0; j < items.size() && !found; j++) {
                    if (((items[j] as Array)[5] as String).equals(base)) { found = true; }
                }
                if (!found || !key.substring(key.length() - 1, key.length()).equals("B")) {
                    logger.debug("burnout key has no lift: " + key);
                    return false;
                }
            }
        }
    }
    return true;
}

(:test)
function walkTiersAndEta(logger as Logger) as Boolean {
    var grades = Program.gradeFor(9999).equals("-") && Program.gradeFor(10000).equals("C")
        && Program.gradeFor(19999).equals("B") && Program.gradeFor(31000).equals("A+++");
    var tiers = Program.nextTierIdx(0) == 0 && Program.nextTierIdx(15000) == 2 && Program.nextTierIdx(30000) == -1;
    var ms = Program.crossedMilestone(1999, 2001) && !Program.crossedMilestone(2001, 2999)
        && Program.crossedTier(9990, 10010) && !Program.crossedTier(10010, 11000);
    // calibrating with no saved pace = 0; saved pace until 100 steps; then this walk's pace
    var pace = Program.paceSpm(60, 30, 0) == 0 && Program.paceSpm(60, 30, 105) == 105
        && Program.paceSpm(240, 120, 105) == 120;
    var eta = Program.etaSec(1000, 120) == 500 && Program.etaSec(10, 0) == 0
        && Program.fmtEta(900).equals("15m") && Program.fmtEta(4800).equals("1:20")
        && Program.fmtEta(3600).equals("1:00");
    var fmt = Program.fmtSteps(999).equals("999") && Program.fmtSteps(12045).equals("12,045");
    if (!(grades && tiers && ms && pace && eta && fmt)) {
        logger.debug("g " + grades + " t " + tiers + " m " + ms + " p " + pace + " e " + eta + " f " + fmt);
    }
    return grades && tiers && ms && pace && eta && fmt;
}
