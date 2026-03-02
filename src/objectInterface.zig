const zlm = @import("zlm").as(f32);
const gl = @import("gl");

vtable: *const Vtable,

pos: zlm.Vec2 = zlm.vec2(0.0, 0.0),
scale: zlm.Vec2 = zlm.vec2(1.0, 1.0),
rotation: f32 = 0.0,
modelMatLoc: c_int = undefined,
modelMat: zlm.Mat4 = .identity,
scaleMat: zlm.Mat4 = .identity,
translateMat: zlm.Mat4 = .identity,
rotationMat: zlm.Mat4 = .identity,
updateModelMat: bool = true,

const Self = @This();

pub const Vtable = struct {
    init: *const fn(self: *Self) void,
    deinit: *const fn() void,
    update: *const fn(self: *Self) void,
    draw: *const fn() void,
};

pub fn update(self: *Self) void {
    self.vtable.update(self);
    if (self.updateModelMat) {
        const scaledRotated = self.scaleMat.mul(self.rotationMat);
        self.modelMat = scaledRotated.mul(self.translateMat);
        self.updateModelMat = false;
    }
}

pub fn draw(self: *Self) void {
    gl.UniformMatrix4fv(self.modelMatLoc, 1, gl.FALSE, @ptrCast(&self.modelMat.fields));

    self.vtable.draw();
}

pub fn init(self: *Self, modelLoc: c_int) void {
    self.modelMatLoc = modelLoc;
    self.vtable.init(self);
}

pub fn deinit(self: *Self) void {
    self.vtable.deinit();
}

pub fn setPos(self: *Self, pos: zlm.Vec2) void {
    self.pos = pos;
    self.translateMat = .createTranslationXYZ(pos.x, pos.y, 0.0);
    self.updateModelMat = true;
}

pub fn setScale(self: *Self, scale: zlm.Vec2) void {
    self.scale = scale;
    self.scaleMat = .createScale(scale.x, scale.y, 1.0);
    self.updateModelMat = true;
}

pub fn setRotation(self: *Self, angle: f32) void {
    self.rotation = angle;
    self.rotationMat = .createAngleAxis(zlm.vec3(0.0, 0.0, 1.0), zlm.toRadians(angle));
    self.updateModelMat = true;
}
