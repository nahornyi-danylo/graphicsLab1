const glfw = @import("glfw");
const gl = @import("gl");
const lab = @import("lab.zig");

var procs: gl.ProcTable = undefined;
pub var window: glfw.Window = undefined;
pub var dt: f64 = 0;

pub const targetFPS: f64 = 240.0;
pub const targetFrameTime: f64 = 1/targetFPS;
pub var windowWidth: u32 = 640;
pub var windowHeight: u32 = 480;


pub fn init() !void {
    if (!glfw.init(.{})) {
        return error.InitGLFWFailed;
    }

    window = glfw.Window.create(windowWidth, windowHeight, "Lab 1", null, null, .{}) orelse {
        return error.CreateWindowFailed;
    };

    glfw.makeContextCurrent(window);

    if(!procs.init(glfw.getProcAddress)) return error.InitProcsFailed;
    gl.makeProcTableCurrent(&procs);

    window.setSizeCallback(resizeHandler);
    window.setKeyCallback(inputHandler);
}

pub fn deinit() void {
    window.destroy();
    glfw.terminate();
}

fn resizeHandler(w: glfw.Window, width: i32, height: i32) void {
    _ = w;
    windowWidth = @intCast(width);
    windowHeight = @intCast(height);

    gl.Viewport(0, 0, @intCast(windowWidth), @intCast(windowHeight));
}

fn inputHandler(w: glfw.Window, key: glfw.Key, scancode: i32, action: glfw.Action, mods: glfw.Mods) void {
    _ = scancode;
    _ = mods;
    _ = w;

    if(action == .press){
        switch(key){
            .one => lab.currentState = .triangle,
            .two => lab.currentState = .quad,
            .three => lab.currentState = .triangle_fan,
            else => return,
        }
    }
}
