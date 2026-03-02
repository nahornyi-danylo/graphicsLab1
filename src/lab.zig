const gl = @import("gl");
const zlm = @import("zlm").as(f32);
const objectInterface = @import("objectInterface.zig");
const triangle = @import("triangle.zig");
const quad = @import("quad.zig");
const triangleFan = @import("triangleFan.zig");
const shader = @import("shader.zig");
const window = @import("window.zig");

const vsSource = @embedFile("vertexShader.glsl");
const fsSource = @embedFile("fragmentShader.glsl");

var triangleInstance = triangle{};
var quadInstance = quad{};
var triangleFanInstance = triangleFan{};
var triangleObject = &triangleInstance.int;
var quadObject = &quadInstance.int;
var triangleFanObject = &triangleFanInstance.int;

const states = enum {
    triangle,
    quad,
    triangle_fan,
};

pub var currentState: states = .triangle;

var shaderProgram: c_uint = undefined;

pub fn init() !void {
    shaderProgram = try shader.getShaderProgram(vsSource, fsSource);

    // here because we don't change the shader
    gl.UseProgram(shaderProgram);

    const viewLoc = gl.GetUniformLocation(shaderProgram, "view");
    const projectionLoc = gl.GetUniformLocation(shaderProgram, "projection");

    const projectionMat = zlm.Mat4.createOrthogonal(0.0, @as(f32, @floatFromInt(window.windowWidth)), 0, @as(f32, @floatFromInt(window.windowHeight)), -1, 1);
    const viewMat = zlm.Mat4.identity;

    gl.UniformMatrix4fv(viewLoc, 1, gl.FALSE, @ptrCast(&viewMat.fields));
    gl.UniformMatrix4fv(projectionLoc, 1, gl.FALSE, @ptrCast(&projectionMat.fields));

    const modelLoc = gl.GetUniformLocation(shaderProgram, "model");

    triangleObject.init(modelLoc);
    quadObject.init(modelLoc);
    triangleFanObject.init(modelLoc);
}

pub fn update() void {
    switch (currentState) {
        .triangle => triangleObject.update(),
        .quad => quadObject.update(),
        .triangle_fan => triangleFanObject.update(),
    }
}

pub fn draw() void {
    switch (currentState) {
        .triangle => triangleObject.draw(),
        .quad => quadObject.draw(),
        .triangle_fan => triangleFanObject.draw(),
    }
}

pub fn deinit() void {
    triangleObject.deinit();
    quadObject.deinit();
    triangleFanObject.deinit();
    gl.DeleteProgram(shaderProgram);
}
