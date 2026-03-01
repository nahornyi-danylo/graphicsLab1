const gl = @import("gl");
const std = @import("std");

fn compileShader(source: [] const u8, sType: c_uint) !c_uint {
    const shader = gl.CreateShader(sType);
    const src = [_][*] const u8{source.ptr};
    gl.ShaderSource(shader, 1, &src, null);
    gl.CompileShader(shader);

    var success: [1]c_int = undefined;
    var buf: [1024]u8 = undefined;
    var len: c_int = undefined;
    gl.GetShaderiv(shader, gl.COMPILE_STATUS, &success);

    if (success[0] == 0) {
        gl.GetShaderInfoLog(shader, 1024, &len, &buf);
        std.debug.print("Shader compilation error: {s}\n", .{buf[0..@intCast(len)]});
        return error.ShaderCompilationError;
    }

    return shader;
}

pub fn getShaderProgram(vsSource: [] const u8, fsSource: [] const u8) !c_uint {
    const vs = try compileShader(vsSource, gl.VERTEX_SHADER);
    defer gl.DeleteShader(vs);
    const fs = try compileShader(fsSource, gl.FRAGMENT_SHADER);
    defer gl.DeleteShader(fs);

    const shaderProgram = gl.CreateProgram();
    gl.AttachShader(shaderProgram, vs);
    gl.AttachShader(shaderProgram, fs);
    gl.LinkProgram(shaderProgram);

    var success: [1]c_int = undefined;
    var buf: [1024]u8 = undefined;
    var len: c_int = undefined;
    gl.GetProgramiv(shaderProgram, gl.LINK_STATUS, &success);

    if (success[0] == 0) {
        gl.GetProgramInfoLog(shaderProgram, 1024, &len, &buf);
        std.debug.print("Shader link error: {s}\n", .{buf[0..@intCast(len)]});
        return error.ShaderLinkError;
    }

    return shaderProgram;
}
