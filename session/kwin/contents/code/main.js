"use strict";
// Windows of programs: they grow softly out of a slightly smaller size, and leave quickly. Used in place of KWin's "scale" while Avela's shell runs, see session/motion.py.
// Minimising is KWin's own "magiclamp", maximising and full screen its "maximize" and "fullscreen".

let slow, quick;      // both 0 when animations are off
function times() { slow = animationTime(300); quick = animationTime(140); }

// drawn by others at that moment, or with a movement of their own
const others = /^(ksmserver|ksplashqml|kscreenlocker_greet|plasmashell|spectacle)/;
function ours(w) {
    if (others.test(w.windowClass) && !w.hasDecoration) return false;
    return w.managed && !w.popupWindow && !w.lockScreen && !w.outline && (w.normalWindow || w.dialog);
}
function free(w, role) { return !effects.hasActiveFullScreenEffect && w.visible && ours(w) && !effect.isGrabbed(w, role); }

// the background stays blurred on the way
function blurred(w, on) { w.setData(Effect.WindowForceBlurRole, on); w.setData(Effect.WindowForceBackgroundContrastRole, on); }
function stop(w, which) { if (w[which]) { cancel(w[which]); delete w[which]; blurred(w, null); } }

function opened(w) {
    if (!slow || !free(w, Effect.WindowAddedGrabRole)) return;
    blurred(w, true);
    w.avelaIn = animate({ window: w, duration: slow, animations: [
        { type: Effect.Scale, from: w.dialog ? .94 : .9, curve: QEasingCurve.OutQuint },
        { type: Effect.Opacity, from: 0, duration: Math.round(slow * .6), curve: QEasingCurve.OutCubic }] });
}
function closed(w) {
    if (!quick || w.skipsCloseAnimation || !free(w, Effect.WindowClosedGrabRole)) return;
    stop(w, "avelaIn"); blurred(w, true);
    w.avelaOut = animate({ window: w, duration: quick, animations: [
        { type: Effect.Scale, to: .95, curve: QEasingCurve.OutQuad },
        { type: Effect.Opacity, to: 0, curve: QEasingCurve.OutQuad }] });
}

times();
effect.configChanged.connect(times);
effect.animationEnded.connect(w => { if (!w.deleted) delete w.avelaIn; blurred(w, null); });
effects.windowAdded.connect(opened);
effects.windowClosed.connect(closed);
// another effect takes this window over
effects.windowDataChanged.connect((w, role) => {
    if (role === Effect.WindowAddedGrabRole && effect.isGrabbed(w, role)) stop(w, "avelaIn");
    else if (role === Effect.WindowClosedGrabRole && effect.isGrabbed(w, role)) stop(w, "avelaOut");
});
