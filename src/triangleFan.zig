const gl = @import("gl");
const std = @import("std");
const zlm = @import("zlm").as(f32);
const glfw = @import("glfw");
const window = @import("window.zig");
const interface = @import("objectInterface.zig");

const Self = @This();
const vtable = interface.Vtable{
    .init = init,
    .deinit = deinit,
    .update = update,
    .draw = draw,
};

int: interface = .{
    .vtable = &vtable,
},

sign: f32 = 1,

// vec2 vertex, vec3 color
const vertexData = [_]f32{
     0.0,  0.0, 1.0, 1.0, 1.0,
     1.0,  0.0, 1.0, 0.0, 0.0,
     0.5,  1.0, 1.0, 1.0, 0.0,
    -0.5,  1.0, 0.0, 1.0, 0.0,
    -1.0,  0.0, 0.0, 1.0, 1.0,
    -0.5, -1.0, 0.0, 0.0, 1.0,
     0.5, -1.0, 1.0, 0.0, 1.0,
     1.0,  0.0, 1.0, 0.0, 0.0,
};


const size = 25;

var VBO: [1]c_uint = undefined;
var VAO: [1]c_uint = undefined;
var instanceCount: usize = 0;

fn init(int: *interface) void {
    if (instanceCount == 0) {
        gl.GenBuffers(1, &VBO);
        gl.GenVertexArrays(1, &VAO);
        gl.BindVertexArray(VAO[0]);

        gl.BindBuffer(gl.ARRAY_BUFFER, VBO[0]);
        gl.BufferData(gl.ARRAY_BUFFER, vertexData.len * @sizeOf(f32), &vertexData, gl.STATIC_DRAW);
        gl.VertexAttribPointer(0, 2, gl.FLOAT, gl.FALSE, 5 * @sizeOf(f32), 0);
        gl.EnableVertexAttribArray(0);
        gl.VertexAttribPointer(1, 3, gl.FLOAT, gl.FALSE, 5 * @sizeOf(f32), 2 * @sizeOf(f32));
        gl.EnableVertexAttribArray(1);

        int.setScale(zlm.vec2(size, size));
        int.setPos(zlm.vec2(@as(f32, @floatFromInt(window.windowWidth/2)), size));
    }
    instanceCount += 1;
}

fn update(int: *interface) void {
    const self: *Self = @fieldParentPtr("int", int);
    const speed = 100.0;
    var pos = int.pos.y;
    if (pos > @as(f32, @floatFromInt(window.windowHeight)) - size) self.sign = -1;
    if (pos < size) self.sign = 1;

    pos += @floatCast(self.sign * speed * window.dt);

    int.setPos(zlm.vec2(int.pos.x, pos));
}


fn deinit() void {
    if (instanceCount == 1) {
        gl.DeleteBuffers(1, &VBO);
        gl.DeleteVertexArrays(1, &VAO);
    }
    instanceCount -= 1;
}


fn draw() void {
    gl.BindVertexArray(VAO[0]);
    gl.DrawArrays(gl.TRIANGLE_FAN, 0, 8);
}
