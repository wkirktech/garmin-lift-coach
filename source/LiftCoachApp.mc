import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

var gWorkout as Workout? = null;

function workout() as Workout {
    if (gWorkout == null) {
        gWorkout = new Workout();
    }
    return gWorkout as Workout;
}

class LiftCoachApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        var v = new TodayView();
        return [v, new TodayDelegate(v)];
    }
}
