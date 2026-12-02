const std = @import("std");
const input = @import("input.zig");

pub fn main(init: std.process.Init) !void {
    const in = try input.read(init.io, init.gpa);
    _ = in;
}

