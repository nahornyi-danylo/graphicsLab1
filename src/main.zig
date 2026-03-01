const std = @import("std");
const glfw = @import("glfw");
const gl = @import("gl");
const zlm = @import("zlm").as(f32);
const window = @import("window.zig");
const shader = @import("shader.zig");
const lab = @import("lab.zig");


pub fn main() !void {
    try window.init();
    defer window.deinit();

    gl.ClearColor(1.0, 1.0, 1.0, 1.0);
    var lastFrame: f64 = glfw.getTime();

    try lab.init();
    defer lab.deinit();

    while (!window.window.shouldClose()) {
        const now: f64 = glfw.getTime();
        const dt = now - lastFrame;
        lastFrame = glfw.getTime();
        window.dt = dt;

        lab.update();

        gl.Clear(gl.COLOR_BUFFER_BIT);
        lab.draw();

        window.window.swapBuffers();
        glfw.pollEvents();

        const after = glfw.getTime() - now;

        if (after < window.targetFrameTime) {
            const sleep_ns = @as(u64, @intFromFloat((window.targetFrameTime - after) * std.time.ns_per_s));

            std.Thread.sleep(sleep_ns);
        }
    }
}
