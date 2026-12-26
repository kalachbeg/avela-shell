"use strict";
// Windows of programs: they grow softly out of a slightly smaller size, leave quickly, and glide into full size and back.
// Used in place of KWin's "scale", "maximize" and "fullscreen" while Avela's shell runs, see session/motion.sh. Minimising is KWin's own "magiclamp".

let slow, quick, glide;      // all 0 when animations are off
function times() { slow = animationTime(190); quick = animationTime(110); glide = animationTime(220); }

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
        { type: Effect.Opacity, from: 0, curve: QEasingCurve.OutQuint }] });
}
function closed(w) {
    if (!quick || w.skipsCloseAnimation || !free(w, Effect.WindowClosedGrabRole)) return;
    stop(w, "avelaIn"); blurred(w, true);
    w.avelaOut = animate({ window: w, duration: quick, animations: [
        { type: Effect.Scale, to: .95, curve: QEasingCurve.OutQuad },
        { type: Effect.Opacity, to: 0, curve: QEasingCurve.OutQuad }] });
}

// ---- full size and back. The dock may give way a moment later, so the size can change twice: then the way is only given a new end
const copy = g => ({ x: g.x, y: g.y, width: g.width, height: g.height });
const size = g => ({ value1: g.width, value2: g.height }), middle = g => ({ value1: g.x + g.width / 2, value2: g.y + g.height / 2 });
const same = (a, b) => a.x === b.x && a.y === b.y && a.width === b.width && a.height === b.height;
function fades(w) {      // from the old picture to the new one
    if (!w.avelaFade || !retarget(w.avelaFade, 1, glide)) w.avelaFade = animate({ window: w, duration: glide, animations: [{ type: Effect.CrossFadePrevious, from: 0, to: 1, curve: QEasingCurve.OutQuint }] });
}
function resized(w, from) {
    const g = copy(w.geometry);
    delete w.avelaFrom;
    if (same(from, g)) return;
    blurred(w, true); fades(w);
    if (w.avelaGlide && retarget(w.avelaGlide[0], size(g), glide) && retarget(w.avelaGlide[1], middle(g), glide)) return;
    if (w.avelaGlide) cancel(w.avelaGlide);
    w.avelaGlide = animate({ window: w, duration: glide, animations: [
        { type: Effect.Size, from: size(from), to: size(g), curve: QEasingCurve.OutQuart },
        { type: Effect.Position, from: middle(from), to: middle(g), curve: QEasingCurve.OutQuart }] });
}
// the state changes before or after the size does
function asked(w) { if (glide && w.visible && !w.move && !w.resize && !effects.hasActiveFullScreenEffect) { w.avelaFrom = { was: copy(w.geometry), at: Date.now() }; fades(w); } }
function changed(w) {
    if (!glide || !w.visible || w.move || w.resize || effects.hasActiveFullScreenEffect || w.avelaGlide) return;
    if (w.avelaWas && Date.now() - w.avelaWas.at < 100) resized(w, w.avelaWas.was);
    else if (!w.avelaFrom) w.avelaFrom = { was: copy(w.geometry), at: Date.now() };
}
function moved(w, old) {
    if (w.move || w.resize) { if (w.avelaGlide) { cancel(w.avelaGlide); delete w.avelaGlide; blurred(w, null); } }
    else if (w.avelaGlide) resized(w, old);
    else if (w.avelaFrom && Date.now() - w.avelaFrom.at < 600) resized(w, w.avelaFrom.was);
    else delete w.avelaFrom;
    w.avelaWas = { was: copy(old), at: Date.now() };
}
function manage(w) {
    w.windowMaximizedStateAboutToChange.connect(asked);
    w.windowMaximizedStateChanged.connect(changed);
    w.windowFullScreenChanged.connect(changed);
    w.windowFrameGeometryChanged.connect(moved);
}

times();
effect.configChanged.connect(times);
effect.animationEnded.connect(w => { blurred(w, null); if (!w.deleted) { delete w.avelaIn; delete w.avelaGlide; delete w.avelaFade; } });
effects.stackingOrder.forEach(manage);
effects.windowAdded.connect(w => { manage(w); opened(w); });
effects.windowClosed.connect(closed);
// another effect takes this window over
effects.windowDataChanged.connect((w, role) => {
    if (role === Effect.WindowAddedGrabRole && effect.isGrabbed(w, role)) stop(w, "avelaIn");
    else if (role === Effect.WindowClosedGrabRole && effect.isGrabbed(w, role)) stop(w, "avelaOut");
});
