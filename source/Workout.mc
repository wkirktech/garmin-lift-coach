import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.Application;
import Toybox.FitContributor;
import Toybox.Lang;
import Toybox.Sensor;
import Toybox.System;
import Toybox.Time;

// Today's session: which day, what's done, the set list, and the FIT recording.
class Workout {

    var day as Number;
    var home as Boolean = false;
    var week as Number;
    var night as Number;

    var warmDone as Boolean = false;
    var strengthDone as Boolean = false;
    var auxDone as Boolean = false;
    var finDone as Boolean = false;
    var kneeDone as Boolean = false;

    var warmTicks as Array<Boolean> = [] as Array<Boolean>;
    var kneeTicks as Array<Boolean> = [] as Array<Boolean>;

    // Strength block: [weight, reps, isWork(0/1)], built when the block starts.
    var sets as Array<Array<Number> > = [] as Array<Array<Number> >;
    var setIdx as Number = 0;
    var strengthStarted as Boolean = false;
    var lowestWork as Number = 9999;
    var allHit as Boolean = true;

    var auxStep as Number = 0;   // pair * 6 + round * 2 + exercise
    const AUX_ROUNDS = 3;

    var today as Number;
    var kneeAdv as Boolean = false;
    var powerDone as Boolean = false;
    var powerStep as Number = 0;

    private var _session as ActivityRecording.Session? = null;
    private var _fWeight as FitContributor.Field? = null;
    private var _fReps as FitContributor.Field? = null;
    private var _fKind as FitContributor.Field? = null;
    private var _fDay as FitContributor.Field? = null;
    private var _fWeek as FitContributor.Field? = null;
    private var _fFlags as FitContributor.Field? = null;
    private var _fHome as FitContributor.Field? = null;
    private var _fCount as FitContributor.Field? = null;
    private var _setCount as Number = 0;

    function initialize() {
        var done = doneCount();
        day = Program.suggestedDay(done);
        week = Program.weekOf(done);
        today = epochDay();
        night = Program.kneeNight(today);
        var adv = Application.Storage.getValue("kneeAdv");
        kneeAdv = (adv instanceof Boolean) ? adv : false;
        resetTicks();
    }

    // ---- program lookups ----

    function dayInfo() as Dictionary {
        return Program.DAYS[day] as Dictionary;
    }

    function lift() as Array {
        return dayInfo()[home ? :home : :gym] as Array;
    }

    function liftName() as String { return lift()[0] as String; }
    function liftKind() as Number { return lift()[1] as Number; }
    function liftReps() as Number { return lift()[3] as Number; }
    function liftNote() as String { return lift()[5] as String; }

    function warmMoves() as Array<String> {
        return dayInfo()[:warm] as Array<String>;
    }

    function auxPairs() as Array {
        return dayInfo()[:aux] as Array;
    }

    function kneeMoves() as Array {
        return Program.kneeMoves(night, kneeAdv);
    }

    function setNight(n as Number) as Void {
        night = n;
        resetKnee();
    }

    function toggleKneeLevel() as Void {
        kneeAdv = !kneeAdv;
        Application.Storage.setValue("kneeAdv", kneeAdv);
        resetKnee();
    }

    function resetKnee() as Void {
        kneeTicks = [] as Array<Boolean>;
        for (var i = 0; i < kneeMoves().size(); i++) { kneeTicks.add(false); }
        kneeDone = false;
    }

    // ---- power block: sets of one jump move, no timer ----

    function powerMove() as Array? {
        return Program.powerMove(day, today);
    }

    function powerSets() as Number {
        var p = powerMove();
        return p == null ? 0 : p[1] as Number;
    }

    function powerNext() as Void {
        ensureRecording();
        lap(0, 0, 5);
        powerStep += 1;
        if (powerStep >= powerSets()) {
            powerDone = true;
        }
    }

    function resetTicks() as Void {
        warmTicks = [] as Array<Boolean>;
        for (var i = 0; i < warmMoves().size(); i++) { warmTicks.add(false); }
        kneeTicks = [] as Array<Boolean>;
        for (var i = 0; i < kneeMoves().size(); i++) { kneeTicks.add(false); }
    }

    // Day and gym/home can change until the strength block starts.
    function cycleDay() as Void {
        if (strengthStarted) { return; }
        day = (day + 1) % 4;
        var keepWarm = warmDone;
        resetTicks();
        if (keepWarm) { warmDone = false; }
        auxDone = false;
        auxStep = 0;
        powerDone = false;
        powerStep = 0;
    }

    function toggleHome() as Void {
        if (!strengthStarted) { home = !home; }
    }

    // ---- weights ----

    function weightKey() as String {
        return "w" + day + (home ? "h" : "g");
    }

    function baseWeight() as Number {
        var v = Application.Storage.getValue(weightKey());
        return (v instanceof Number) ? v : (lift()[2] as Number);
    }

    function plannedWork() as Number {
        return Program.plannedWeight(liftKind(), baseWeight(), week);
    }

    // ---- strength block ----

    function startStrength() as Void {
        if (strengthStarted) { return; }
        strengthStarted = true;
        var work = plannedWork();
        var reps = liftReps();
        sets = [] as Array<Array<Number> >;
        var warm = Program.warmupSets(liftKind(), work);
        for (var i = 0; i < warm.size(); i++) {
            sets.add([warm[i][0], warm[i][1], 0]);
        }
        for (var i = 0; i < Program.WORK_SETS; i++) {
            sets.add([work, reps, 1]);
        }
        setIdx = 0;
    }

    function currentSet() as Array<Number>? {
        return setIdx < sets.size() ? sets[setIdx] : null;
    }

    // UP/DOWN on a working set changes it and the working sets after it.
    function adjustWeight(delta as Number) as Void {
        var s = currentSet();
        if (s == null || liftKind() == Program.KIND_BW) { return; }
        var w = s[0] + delta;
        if (w < 0) { w = 0; }
        if (s[2] == 0) {
            s[0] = w;
            return;
        }
        for (var i = setIdx; i < sets.size(); i++) {
            sets[i][0] = w;
        }
    }

    function adjustReps(delta as Number) as Void {
        var s = currentSet();
        if (s == null) { return; }
        var r = s[1] + delta;
        s[1] = r < 1 ? 1 : r;
    }

    // Returns true when this was a working set with more working sets after it (rest time).
    function completeSet() as Boolean {
        var s = currentSet();
        if (s == null) { return false; }
        ensureRecording();
        lap(s[0], s[1], s[2] == 1 ? 1 : 0);
        if (s[2] == 1) {
            if (s[0] < lowestWork) { lowestWork = s[0]; }
            if (s[1] < liftReps()) { allHit = false; }
        }
        setIdx += 1;
        if (setIdx >= sets.size()) {
            strengthDone = true;
            return false;
        }
        return s[2] == 1;
    }

    function workSetNumber() as Number {
        var n = 0;
        for (var i = 0; i <= setIdx && i < sets.size(); i++) {
            if (sets[i][2] == 1) { n += 1; }
        }
        return n;
    }

    function warmSetNumber() as Number {
        var n = 0;
        for (var i = 0; i <= setIdx && i < sets.size(); i++) {
            if (sets[i][2] == 0) { n += 1; }
        }
        return n;
    }

    function warmSetCount() as Number {
        var n = 0;
        for (var i = 0; i < sets.size(); i++) {
            if (sets[i][2] == 0) { n += 1; }
        }
        return n;
    }

    // ---- aux circuit: 2 pairs x 3 rounds, no rest timer ----

    function auxTotal() as Number {
        return (auxPairs().size() / 2) * AUX_ROUNDS * 2;
    }

    function auxCurrent() as Array {
        var pair = auxStep / (AUX_ROUNDS * 2);
        var ex = auxStep % 2;
        return auxPairs()[pair * 2 + ex] as Array;
    }

    function auxRound() as Number {
        return (auxStep % (AUX_ROUNDS * 2)) / 2 + 1;
    }

    function auxNext() as Void {
        ensureRecording();
        lap(0, 0, 2);
        auxStep += 1;
        if (auxStep >= auxTotal()) {
            auxDone = true;
        }
    }

    // ---- recording ----

    function isRecording() as Boolean {
        return _session != null;
    }

    function ensureRecording() as Void {
        if (_session != null) { return; }
        Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE] as Array<Sensor.SensorType>);
        var s = ActivityRecording.createSession({
            :name => "Lift Coach",
            :sport => Activity.SPORT_TRAINING,
            :subSport => Activity.SUB_SPORT_STRENGTH_TRAINING
        });
        // Sets go in per-second record fields, not laps: laps make Garmin Connect
        // read "Lap 1..." aloud on the phone. A new set = set_count goes up by one.
        var recOpt = { :mesgType => FitContributor.MESG_TYPE_RECORD };
        var sesOpt = { :mesgType => FitContributor.MESG_TYPE_SESSION };
        _fWeight = s.createField("set_weight", 0, FitContributor.DATA_TYPE_UINT16,
            { :mesgType => FitContributor.MESG_TYPE_RECORD, :units => "lb" });
        _fReps = s.createField("set_reps", 1, FitContributor.DATA_TYPE_UINT8, recOpt);
        _fKind = s.createField("set_kind", 2, FitContributor.DATA_TYPE_UINT8, recOpt);
        _fCount = s.createField("set_count", 7, FitContributor.DATA_TYPE_UINT16, recOpt);
        _fDay = s.createField("lift_day", 3, FitContributor.DATA_TYPE_UINT8, sesOpt);
        _fWeek = s.createField("lift_week", 4, FitContributor.DATA_TYPE_UINT8, sesOpt);
        _fFlags = s.createField("done_flags", 5, FitContributor.DATA_TYPE_UINT8, sesOpt);
        _fHome = s.createField("at_home", 6, FitContributor.DATA_TYPE_UINT8, sesOpt);
        s.start();
        _session = s;
    }

    // kind: 0 warm-up set, 1 working set, 2 aux round, 3 knee move, 4 warm-up done, 5 power set
    function lap(weight as Number, reps as Number, kind as Number) as Void {
        if (_session == null) { return; }
        (_fWeight as FitContributor.Field).setData(weight);
        (_fReps as FitContributor.Field).setData(reps);
        (_fKind as FitContributor.Field).setData(kind);
        _setCount += 1;
        (_fCount as FitContributor.Field).setData(_setCount);
    }

    function flags() as Number {
        return (warmDone ? 1 : 0) + (strengthDone ? 2 : 0) + (auxDone ? 4 : 0)
            + (finDone ? 8 : 0) + (kneeDone ? 16 : 0) + (powerDone ? 32 : 0);
    }

    // Save the activity and set next session's weight + rotation.
    function save() as Void {
        if (_session != null) {
            var s = _session as ActivityRecording.Session;
            (_fDay as FitContributor.Field).setData(day + 1);
            (_fWeek as FitContributor.Field).setData(week);
            (_fFlags as FitContributor.Field).setData(flags());
            (_fHome as FitContributor.Field).setData(home ? 1 : 0);
            s.stop();
            s.save();
            _session = null;
        }
        if (strengthDone) {
            var step = lift()[4] as Number;
            var lowest = lowestWork == 9999 ? plannedWork() : lowestWork;
            if (week == 4) { lowest = baseWeight(); }
            Application.Storage.setValue(weightKey(),
                Program.nextBase(baseWeight(), step, week, lowest, allHit));
            Application.Storage.setValue("done", doneCount() + 1);
        }
    }

    function discard() as Void {
        if (_session != null) {
            var s = _session as ActivityRecording.Session;
            s.stop();
            s.discard();
            _session = null;
        }
    }

    // ---- helpers ----

    static function doneCount() as Number {
        var v = Application.Storage.getValue("done");
        return (v instanceof Number) ? v : 0;
    }

    static function epochDay() as Number {
        var off = System.getClockTime().timeZoneOffset;
        return (Time.now().value() + off) / 86400;
    }
}
