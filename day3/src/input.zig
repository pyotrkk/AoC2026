const std = @import("std");

pub const Input = struct {
    rows: usize,
    cols: usize,
    trees: []const bool,

    pub fn deinit(self: Input, gpa: std.mem.Allocator) void {
        gpa.free(self.trees);
    }

    pub fn isTree(self: Input, col: usize, row: usize) bool {
        return self.trees[col + row * self.cols];
    }
};

pub fn read(io: std.Io, alloc: std.mem.Allocator) !Input {
    const text = try std.Io.Dir.cwd().readFileAlloc(io, "input.txt", alloc, .unlimited);
    defer alloc.free(text);

    return parse(alloc, text);
}

pub fn parse(alloc: std.mem.Allocator, text: []const u8) !Input {
    const trimmed = std.mem.trimEnd(u8, text, "\n");
    if (trimmed.len == 0) return error.EmptyInput;

    var lines = std.mem.splitScalar(u8, trimmed, '\n');
    const first = lines.next() orelse return error.EmptyInput;
    const cols = first.len;

    var trees = std.ArrayList(bool).empty;
    defer trees.deinit(alloc);

    var rows: usize = 0;
    var current: ?[]const u8 = first;
    while (current) |line| : (current = lines.next()) {
        try trees.ensureUnusedCapacity(alloc, line.len);
        for (line) |char| {
            trees.appendAssumeCapacity(char == '#');
        }
        rows += 1;
    }

    return .{
        .rows = rows,
        .cols = cols,
        .trees = try trees.toOwnedSlice(alloc),
    };
}
