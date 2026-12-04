const std = @import("std");
const input = @import("input.zig");

pub fn main(init: std.process.Init) !void {
    const grid = try input.read(init.io, init.gpa);
    defer grid.deinit(init.gpa);

    std.debug.print("{}\n", .{countSquares(grid)});
}

fn countSquares(grid: input.Input) usize {
    var count: usize = 0;

    for (0..grid.rows) |row| {
        for (0..grid.cols) |col| {
            if (!grid.isTree(col, row)) continue;
            for (1..@min(grid.rows - row, grid.cols - col)) |side| {
                if (hasSquare(grid, col, row, side)) count += 1;
            }
        }
    }

    return count;
}

fn hasSquare(grid: input.Input, col: usize, row: usize, side: usize) bool {
    const corners = @Vector(4, bool){
        grid.isTree(col, row),
        grid.isTree(col + side, row),
        grid.isTree(col, row + side),
        grid.isTree(col + side, row + side),
    };

    return @reduce(.And, corners);
}

fn expectSquareCount(maps: []const []const u8, expected: usize) !void {
    for (maps) |map| {
        const grid = try input.parse(std.testing.allocator, map);
        defer grid.deinit(std.testing.allocator);
        try std.testing.expectEqual(expected, countSquares(grid));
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
        \\.#..#
        \\.....
        \\.....
        \\.#..#
        \\.....
        ,
        \\.....
        \\.....
        \\.##..
        \\.##..
        \\.....
        ,
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
        ,
    };

    try expectSquareCount(&maps, 1);
}

test "task maps with two squares" {
    const maps = [_][]const u8{
        \\#..#
        \\.##.
        \\.##.
        \\#..#
        ,
        \\#...#
        \\.....
        \\..#.#
        \\.....
        \\#.#.#
        ,
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
        ,
        \\.##..
        \\.##.#
        \\.....
        \\#.##.
        \\..##.
        ,
    };

    try expectSquareCount(&maps, 2);
}

test "task map with five squares" {
    const maps = [_][]const u8{
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
        ,
    };

    try expectSquareCount(&maps, 5);
}

test "task map with thirty squares" {
    const maps = [_][]const u8{
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
        ,
    };

    try expectSquareCount(&maps, 30);
}
