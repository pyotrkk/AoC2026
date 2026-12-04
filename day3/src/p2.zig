const std = @import("std");
const input = @import("input.zig");

const epsilon: f32 = 0.000001;

const Point = struct {
    row: isize,
    col: isize,

    pub fn eql(self: Point, other: Point) bool {
        return self.row == other.row and self.col == other.col;
    }
};

const AngleContext = struct {
    row_sum: isize,
    col_sum: isize,
};

pub fn main(init: std.process.Init) !void {
    const grid = try input.read(init.io, init.gpa);
    defer grid.deinit(init.gpa);

    const points = try collectPoints(init.gpa, grid);
    defer init.gpa.free(points);

    std.debug.print("{}\n", .{countSquares(points)});
}

fn countSquares(items: []const Point) usize {
    var count: usize = 0;

    for (0..items.len) |i| {
        const a = items[i];

        for (i + 1..items.len) |j| {
            const b = items[j];
            if (a.eql(b)) continue;

            const ab = distance(a, b);

            for (i + 1..items.len) |k| {
                if (k == j) continue;
                const c = items[k];
                if (a.eql(c) or b.eql(c)) continue;

                const bc = distance(b, c);
                if (ab != bc) continue;

                for (i + 1..items.len) |l| {
                    if (l == j or l == k or j > l) continue;
                    const d = items[l];
                    if (a.eql(d) or b.eql(d) or c.eql(d)) continue;

                    const cd = distance(c, d);
                    if (bc != cd) continue;

                    const da = distance(d, a);
                    if (cd != da) continue;

                    var candidate: [4]Point = .{ a, b, c, d };
                    sortByAngle(&candidate);
                    if (isRectangle(&candidate)) count += 1;
                }
            }
        }
    }

    return count;
}

fn distance(a: Point, b: Point) f32 {
    const x = a.col - b.col;
    const y = a.row - b.row;
    return @sqrt(@floatFromInt(x * x + y * y));
}

fn isRightAngle(a: Point, b: Point, c: Point) bool {
    var ab_x: f32 = @floatFromInt(a.col - b.col);
    var ab_y: f32 = @floatFromInt(a.row - b.row);

    const ab_s = distance(a, b);
    ab_x /= ab_s;
    ab_y /= ab_s;

    var bc_x: f32 = @floatFromInt(c.col - b.col);
    var bc_y: f32 = @floatFromInt(c.row - b.row);

    const bc_s = distance(b, c);
    bc_x /= bc_s;
    bc_y /= bc_s;

    const dot = ab_x * bc_x + ab_y * bc_y;

    return @abs(dot) <= epsilon;
}

fn sortByAngle(nodes: *[4]Point) void {
    const row_sum = nodes[0].row + nodes[1].row + nodes[2].row + nodes[3].row;
    const col_sum = nodes[0].col + nodes[1].col + nodes[2].col + nodes[3].col;

    std.sort.heap(Point, nodes, AngleContext{ .row_sum = row_sum, .col_sum = col_sum }, lessByAngle);
}

fn isRectangle(nodes: *const [4]Point) bool {
    const right_angles = @Vector(4, bool){
        isRightAngle(nodes[0], nodes[1], nodes[2]),
        isRightAngle(nodes[1], nodes[2], nodes[3]),
        isRightAngle(nodes[2], nodes[3], nodes[0]),
        isRightAngle(nodes[3], nodes[0], nodes[1]),
    };

    return @reduce(.And, right_angles);
}

fn lessByAngle(ctx: AngleContext, a: Point, b: Point) bool {
    const dy_a: f32 = @floatFromInt(4 * a.row - ctx.row_sum);
    const dx_a: f32 = @floatFromInt(4 * a.col - ctx.col_sum);
    const dy_b: f32 = @floatFromInt(4 * b.row - ctx.row_sum);
    const dx_b: f32 = @floatFromInt(4 * b.col - ctx.col_sum);

    return std.math.atan2(dy_a, dx_a) < std.math.atan2(dy_b, dx_b);
}

fn collectPoints(alloc: std.mem.Allocator, grid: input.Input) ![]Point {
    var points = std.ArrayList(Point).empty;
    errdefer points.deinit(alloc);

    for (0..grid.rows) |row| {
        for (0..grid.cols) |col| {
            if (grid.isTree(col, row)) {
                try points.append(alloc, .{ .row = @intCast(row), .col = @intCast(col) });
            }
        }
    }

    return points.toOwnedSlice(alloc);
}

fn expectSquareCount(maps: []const []const u8, expected: usize) !void {
    for (maps) |map| {
        const grid = try input.parse(std.testing.allocator, map);
        defer grid.deinit(std.testing.allocator);
        const points = try collectPoints(std.testing.allocator, grid);
        defer std.testing.allocator.free(points);
        try std.testing.expectEqual(expected, countSquares(points));
    }
}

test "task maps with one square" {
    const maps = [_][]const u8{
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
        ,
        \\.#...
        \\....#
        \\.....
        \\#....
        \\...#.
        ,
        \\..#..
        \\.....
        \\#...#
        \\.....
        \\..#..
        ,
        \\....#..
        \\.......
        \\#......
        \\.......
        \\......#
        \\.......
        \\..#....
        ,
    };

    try expectSquareCount(&maps, 1);
}

test "task maps with six squares" {
    const maps = [_][]const u8{
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        ,
        \\..#....
        \\....#..
        \\.#....#
        \\...#...
        \\#....#.
        \\..#....
        \\....#..
        ,
    };

    try expectSquareCount(&maps, 6);
}

test "task map with five squares" {
    const maps = [_][]const u8{
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
        ,
    };

    try expectSquareCount(&maps, 5);
}

test "task map with 196 squares" {
    const maps = [_][]const u8{
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        ,
    };

    try expectSquareCount(&maps, 196);
}
