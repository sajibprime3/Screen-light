const std = @import("std");
const dvui = @import("dvui");

pub const dvui_app: dvui.App = .{
    .config = .{
        .options = .{
            .size = .{ .w = 800.0, .h = 600.0 },
            .min_size = .{ .w = 250.0, .h = 350.0 },
            .title = "Screenlight",
            // .icon = window_icon_png,
            .window_init_options = .{
                // Could set a default theme here
                // .theme = dvui.Theme.builtin.dracula,
            },
        },
    },
    .frameFn = appFrame,
    .initFn = appInit,
    .deinitFn = appDeinit,
};
pub const main = dvui.App.main;
pub const panic = dvui.App.panic;
pub const std_options: std.Options = .{
    .logFn = dvui.App.logFn,
};

var orig_content_scale: f32 = 1.0;

var selected_color: dvui.Color.HSV = undefined;

// Runs before the first frame, after backend and dvui.Window.init()
// - runs between win.begin()/win.end()
pub fn appInit(win: *dvui.Window) !void {
    orig_content_scale = win.content_scale;

    // Add your own bundled font files...:
    // try dvui.addFont("NOTO", @embedFile("../src/fonts/NotoSansKR-Regular.ttf"), null);

    // If you want a custom theme use something like this:
    const theme = switch (win.backend.preferredColorScheme() orelse .dark) {
        .light => dvui.Theme.builtin.adwaita_light,
        .dark => dvui.Theme.builtin.adwaita_dark,
    };
    win.themeSet(theme);

    selected_color = dvui.Color.HSV.fromColor(.black);
}

// Run as app is shutting down before dvui.Window.deinit()
pub fn appDeinit() void {}

pub fn appFrame() !dvui.App.Result {
    {
        // Here's the dvui example content, replace/modify with your stuff

        var scaler = dvui.scale(@src(), .{ .scale = &dvui.currentWindow().content_scale, .pinch_zoom = .global }, .{ .rect = .cast(dvui.windowRect()) });
        scaler.deinit();

        var scroll = dvui.scrollArea(@src(), .{}, .{ .expand = .both, .style = .window, .color_fill = selected_color.toColor() });
        defer scroll.deinit();

        var selector = dvui.floatingWindow(
            @src(),
            .{},
            .{
                .background = true,
                .color_fill = .fromHex("#000000ff"),
            },
        );
        defer selector.deinit();

        selector.dragAreaSet(dvui.windowHeader("Select Color", "", null));

        if (dvui.colorPicker(@src(), .{ .hsv = &selected_color }, .{})) {}
    }

    return .ok;
}
