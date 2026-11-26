// whyred: from Droidian's droidian-quirks-firefox
// libhybris EGL reports unreliable buffer ages, so partial redraws leave stale regions that flicker
pref('gfx.webrender.allow-partial-present-buffer-age', false);
