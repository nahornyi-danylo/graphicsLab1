const gl = @import("gl");
const zlm = @import("zlm").as(f32);
const window = @import("window.zig");
const interface = @import("objectInterface.zig");

const vtable = interface.Vtable{
    .init = init,
    .deinit = deinit,
    .update = update,
    .draw = draw,
};

int: interface = .{
    .vtable = &vtable,
},

// vec2 vertex, vec3 color
const vertexData = [_]f32{
    -0.5, -0.5, 1.0, 0.0, 0.0,
    -0.5,  0.5, 0.0, 1.0, 0.0,
     0.5,  0.5, 0.0, 0.0, 1.0,
     0.5, -0.5, 0.0, 0.0, 0.0,
};

const indeces = [_]u32{
    0, 1, 2,
    2, 3, 0,
};

var VBO: [1]c_uint = undefined;
var EBO: [1]c_uint = undefined;
var VAO: [1]c_uint = undefined;
var instanceCount: usize = 0;


fn init(int: *interface) void {
    if (instanceCount == 0) {
        gl.GenBuffers(1, &VBO);
        gl.GenBuffers(1, &EBO);
        gl.GenVertexArrays(1, &VAO);
        gl.BindVertexArray(VAO[0]);

        gl.BindBuffer(gl.ARRAY_BUFFER, VBO[0]);
        gl.BufferData(gl.ARRAY_BUFFER, vertexData.len * @sizeOf(f32), &vertexData, gl.STATIC_DRAW);
        gl.VertexAttribPointer(0, 2, gl.FLOAT, gl.FALSE, 5 * @sizeOf(f32), 0);
        gl.EnableVertexAttribArray(0);
        gl.VertexAttribPointer(1, 3, gl.FLOAT, gl.FALSE, 5 * @sizeOf(f32), 2 * @sizeOf(f32));
        gl.EnableVertexAttribArray(1);
        gl.BindBuffer(gl.ELEMENT_ARRAY_BUFFER, EBO[0]);
        gl.BufferData(gl.ELEMENT_ARRAY_BUFFER, indeces.len * @sizeOf(u32), &indeces, gl.STATIC_DRAW);
        
        int.setScale(zlm.vec2(50, 50));
        int.setPos(zlm.vec2(@as(f32, @floatFromInt(window.windowWidth/2)), @as(f32, @floatFromInt(window.windowHeight/2))));
    }
    instanceCount += 1;
}

fn deinit() void {
    if (instanceCount == 1) {
        gl.DeleteBuffers(1, &VBO);
        gl.DeleteBuffers(1, &EBO);
        gl.DeleteVertexArrays(1, &VAO);
    }
    instanceCount -= 1;
}

fn update(int: *interface) void {
    const speed = 100.0;
    const angle = int.rotation + speed * window.dt;
    int.setRotation(@floatCast(angle));
}

fn draw() void {
    gl.BindVertexArray(VAO[0]);
    gl.DrawElements(gl.TRIANGLES, 6, gl.UNSIGNED_INT, 0);
}
