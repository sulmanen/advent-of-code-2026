const std = @import("std");
const Io = std.Io;
const maxInt = std.math.maxInt;
const _1 = @import("_1");

pub fn main(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();

    const args = try init.minimal.args.toSlice(arena);
    const filename = args[2];
    const assignment = args[1];

    std.debug.print("Advent of Code 2026 in Zig Day 1 {s}/2 {s}\n\n", .{ assignment, filename });

    var threaded: std.Io.Threaded = .init(arena, .{});
    defer threaded.deinit();
    const io = threaded.io();

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
    defer file.close(io);

    var read_buf: [1024]u8 = undefined;
    var file_reader = file.reader(io, &read_buf);
    const reader = &file_reader.interface;

    var count: [999]u64 = @splat(0);

    while (true) {
        var chunk: [4]u8 = undefined;
        const n = try reader.readSliceShort(&chunk);
        if (n == 0) break;

        const string: []const u8 = chunk[0 .. n - 1];
        const number: u64 = parseU64(string, 10) catch |err| switch (err) {
            error.InvalidChar => {
                std.debug.print("Warning: Invalid char: {s}\n", .{string});
                continue;
            },
            else => {
                std.debug.print("Unexpected error while processing {s}: {}\n", .{ string, err });
                continue;
            },
        };
        count[number] += 1;
    }

    if (std.mem.eql(u8, assignment, "1")) {
        const firstIndex = findMaxIndex(&count, &[_]u64{});
        const secondIndex = findMaxIndex(&count, &[_]u64{firstIndex});
        const thirdIndex = findMaxIndex(&count, &[_]u64{ firstIndex, secondIndex });

        try stdout.print("First index {d} with count {d}\n", .{ firstIndex, count[firstIndex] });
        try stdout.print("Second index {d} with count {d}\n", .{ secondIndex, count[secondIndex] });
        try stdout.print("Third index {d} with count {d}\n", .{ thirdIndex, count[thirdIndex] });

        const answer: u128 = firstIndex * secondIndex * thirdIndex;

        try stdout.print("Most common IDs multiplied {d}\n", .{answer});
    } else if (std.mem.eql(u8, assignment, "2")) {
        const firstIndex = findMinIndex(&count, &[_]u64{});
        const secondIndex = findMinIndex(&count, &[_]u64{firstIndex});
        const thirdIndex = findMinIndex(&count, &[_]u64{ firstIndex, secondIndex });

        try stdout.print("First index {d} with count {d}\n", .{ firstIndex, count[firstIndex] });
        try stdout.print("Second index {d} with count {d}\n", .{ secondIndex, count[secondIndex] });
        try stdout.print("Third index {d} with count {d}\n", .{ thirdIndex, count[thirdIndex] });

        const answer: u128 = firstIndex * secondIndex * thirdIndex;

        try stdout.print("Three least prevalent IDs multiplied {d}\n", .{answer});
    }

    try stdout.flush();
}

pub fn findMaxIndex(buf: []const u64, except: []const u64) u64 {
    var maxIndex: u64 = 0;
    var max: u64 = 0;
    for (buf, 0..) |val, index| {
        if (val > max and std.mem.indexOfScalar(u64, except, index) == null) {
            max = val;
            maxIndex = index;
        }
    }
    return maxIndex;
}

pub fn findMinIndex(buf: []const u64, except: []const u64) u64 {
    var minIndex: u64 = 0;
    var min: u64 = 999;
    for (buf, 0..) |val, index| {
        if (val < min and val != 0 and std.mem.indexOfScalar(u64, except, index) == null) {
            min = val;
            minIndex = index;
        }
    }
    return minIndex;
}

pub fn parseU64(buf: []const u8, radix: u8) !u64 {
    var x: u64 = 0;

    for (buf) |c| {
        const digit = charToDigit(c);

        if (digit >= radix) {
            return error.InvalidChar;
        }

        // x *= radix
        var ov = @mulWithOverflow(x, radix);
        if (ov[1] != 0) return error.OverFlow;

        // x += digit
        ov = @addWithOverflow(ov[0], digit);
        if (ov[1] != 0) return error.OverFlow;
        x = ov[0];
    }

    return x;
}

fn charToDigit(c: u8) u8 {
    return switch (c) {
        '0'...'9' => c - '0',
        'A'...'Z' => c - 'A' + 10,
        'a'...'z' => c - 'a' + 10,
        else => maxInt(u8),
    };
}

test "parse u64" {
    const result = try parseU64("1234", 10);
    try std.testing.expectEqual(1234, result);
}

test "simple test" {
    const gpa = std.testing.allocator;
    var list: std.ArrayList(i32) = .empty;
    defer list.deinit(gpa); // Try commenting this out and see if zig detects the memory leak!
    try list.append(gpa, 42);
    try std.testing.expectEqual(@as(i32, 42), list.pop());
}

test "fuzz example" {
    try std.testing.fuzz({}, testOne, .{});
}

fn testOne(context: void, smith: *std.testing.Smith) !void {
    _ = context;
    // Try command `zig build test --fuzz -Doptimize=ReleaseFast` to see if it manages to fail this test case!

    const gpa = std.testing.allocator;
    var list: std.ArrayList(u8) = .empty;
    defer list.deinit(gpa);
    while (!smith.eos()) switch (smith.value(enum { add_data, dup_data })) {
        .add_data => {
            const slice = try list.addManyAsSlice(gpa, smith.value(u4));
            smith.bytes(slice);
        },
        .dup_data => {
            if (list.items.len == 0) continue;
            if (list.items.len > std.math.maxInt(u32)) return error.SkipZigTest;
            const len = smith.valueRangeAtMost(u32, 1, @min(32, list.items.len));
            const off = smith.valueRangeAtMost(u32, 0, @intCast(list.items.len - len));
            try list.appendSlice(gpa, list.items[off..][0..len]);
            try std.testing.expectEqualSlices(
                u8,
                list.items[off..][0..len],
                list.items[list.items.len - len ..],
            );
        },
    };
}
