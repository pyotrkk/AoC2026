const std = @import("std");
const input = @import("input.zig");

const HashMap = std.AutoHashMap(u32, usize);

pub fn main(init: std.process.Init) !void {
    const in = try input.read(init.io, init.gpa);
    defer init.gpa.free(in);

    var hashmap = HashMap.init(init.gpa);
    defer hashmap.deinit();
    var keys = std.ArrayList(u32).empty;
    defer keys.deinit(init.gpa);

    for (in) |id| {
        if (hashmap.getPtr(id)) |counter| {
            counter.* += 1;
        } else {
            try hashmap.put(id, 0);
            try keys.append(init.gpa, id);
        }
    }

    std.sort.heap(u32, keys.items, hashmap, lessThan);
    var result: usize = 1;

    for (keys.items[0..3], 0..3) |k, _| {
        const v = hashmap.get(k).?;
        result *= k;
        std.debug.print("{}: {}\n", .{ k, v });
    }
    std.debug.print("{}\n", .{ result });
}

fn lessThan(hashmap: HashMap, a: u32, b: u32) bool {
    return hashmap.get(a).? < hashmap.get(b).?;
}


