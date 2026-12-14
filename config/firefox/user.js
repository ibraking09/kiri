// 霧 KIRI — Firefox prefs, linked into the default profile by install.sh.
// user.js re-applies these at every start. To undo one, delete its line here
// AND reset it in about:config (values stay in prefs.js once written).

// load chrome/userChrome.css and chrome/userContent.css
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// look: dark, compact, tabs in the title bar (no window buttons — GTK layout is ":")
user_pref("layout.css.prefers-color-scheme.content-override", 0);
user_pref("browser.compactmode.show", true);
user_pref("browser.uidensity", 1);
user_pref("browser.tabs.inTitlebar", 1);

// quiet new tab: shortcuts stay, sponsored tiles and the stories feed go
user_pref("browser.newtabpage.activity-stream.showSponsored", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredCheckboxes", false);
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
user_pref("browser.newtabpage.activity-stream.feeds.topsites", true);

// file dialogs through the desktop portal (styled like the rest of the desktop)
user_pref("widget.use-xdg-desktop-portal.file-picker", 1);

// NVIDIA hardware video decoding via libva-nvidia-driver (LIBVA_DRIVER_NAME=nvidia
// is set in env.conf). The RDD sandbox is deliberately left on.
user_pref("media.ffmpeg.vaapi.enabled", true);
user_pref("media.hardware-video-decoding.force-enabled", true);
user_pref("widget.dmabuf.force-enabled", true);
