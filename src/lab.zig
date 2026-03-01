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

var triangleInstance: objectInterface = undefined;
var quadInstance: objectInterface = undefined;
var triangleFanInstance: objectInterface = undefined;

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

    triangleInstance = triangle.getInterface();
    quadInstance = quad.getInterface();
    triangleFanInstance = triangleFan.getInterface();

    triangleInstance.init(modelLoc);
    quadInstance.init(modelLoc);
    triangleFanInstance.init(modelLoc);
}

pub fn update() void {
    switch (currentState) {
        .triangle => triangleInstance.update(),
        .quad => quadInstance.update(),
        .triangle_fan => triangleFanInstance.update(),
    }
}

pub fn draw() void {
    switch (currentState) {
        .triangle => triangleInstance.draw(),
        .quad => quadInstance.draw(),
        .triangle_fan => triangleFanInstance.draw(),
    }
}

pub fn deinit() void {
    triangleInstance.deinit();
    quadInstance.deinit();
    triangleFanInstance.deinit();
    gl.DeleteProgram(shaderProgram);
}
