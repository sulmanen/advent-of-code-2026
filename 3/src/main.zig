const std = @import("std");
const Io = std.Io;

const _3 = @import("_3");

pub fn main(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();

    const args = try init.minimal.args.toSlice(arena);
    const filename = args[2];
    const assignment = args[1];

    std.debug.print("Advent of Code 2026 in Zig Day 3 {s}/2 {s}\n\n", .{ assignment, filename });

    // In order to do I/O operations need an `Io` instance.
    const io = init.io;
    var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
    defer file.close(io);

    var read_buf: [20022]u8 = undefined;
    var file_reader = file.reader(io, &read_buf);
    const reader = &file_reader.interface;
    reader.readSliceAll(&read_buf) catch |err| switch (err) {
        error.EndOfStream => {
            std.debug.print("Read all\n", .{});
        },
        else => {
            std.debug.print("Unexpected error while processing. \n", .{});
        },
    };

    // Stdout is for the actual output of your application, for example if you
    // are implementing gzip, then only the compressed bytes should be sent to
    // stdout, not any debugging messages.
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout = &stdout_file_writer.interface;
    if (std.mem.eql(u8, assignment, "1")) {
        const inputWidth = 142;
        const squareCount = findSquares(&read_buf, inputWidth);
        try stdout.print("Number of artificial forests is: {d}", .{squareCount});
    } else if (std.mem.eql(u8, assignment, "2")) {}

    try stdout.flush();
}

pub fn findSquares(input: []const u8, forestWidth: u8) u64 {
    var squareCount: u64 = 0;
    for (input, 0..) |maybeTree, index| {
        if (maybeTree == '#') {
            const maxSize = forestWidth - (index % forestWidth);
            var size: u64 = 2;
            while (size <= maxSize) {
                if (isArtificialForest(input, index, forestWidth, size)) {
                    squareCount += 1;
                }
                size += 1;
            }
        }
    }
    return squareCount;
}

fn isTopRightInsideForest(index: usize, forestWidth: u8, scanWidth: usize) bool {
    return (index % forestWidth) < ((index + scanWidth) % forestWidth);
}

fn isTopRightTree(input: []const u8, index: usize, forestWidth: u8, scanWidth: usize) bool {
    const topRightIndex = index + scanWidth - 1;
    if (topRightIndex >= input.len or !isTopRightInsideForest(index, forestWidth, scanWidth)) {
        return false;
    }
    if (input[topRightIndex] != '#') {
        return false;
    }
    return true;
}

fn isBottomLeftTree(input: []const u8, index: usize, forestWidth: u8, scanWidth: usize) bool {
    const bottomLeftIndex = index + ((scanWidth - 1) * forestWidth);

    if (bottomLeftIndex >= input.len) {
        return false;
    }

    if (input[bottomLeftIndex] != '#') {
        return false;
    }
    return true;
}

fn isBottomRightTree(input: []const u8, index: usize, forestWidth: u8, scanWidth: usize) bool {
    const bottomRightIndex = index + (scanWidth - 1) * forestWidth + scanWidth - 1;
    if (bottomRightIndex >= input.len) {
        return false;
    }

    if (input[bottomRightIndex] != '#') {
        return false;
    }
    return true;
}

fn isArtificialForest(input: []const u8, index: usize, forestWidth: u8, scanWidth: usize) bool {
    if (!isTopRightTree(input, index, forestWidth, scanWidth)) {
        return false;
    }

    if (!isBottomLeftTree(input, index, forestWidth, scanWidth)) {
        return false;
    }

    if (!isBottomRightTree(input, index, forestWidth, scanWidth)) {
        return false;
    }

    return true;
}

test "top right inside forest scanWidth 1" {
    try std.testing.expectEqual(true, isTopRightInsideForest(0, 6, 1));
}

test "top right inside forest scanWidth 3" {
    try std.testing.expectEqual(true, isTopRightInsideForest(0, 6, 3));
}

test "top right not inside forest" {
    try std.testing.expectEqual(false, isTopRightInsideForest(5, 6, 1));
}

test "is artificial forest top left width 2" {
    const input =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;
    try std.testing.expectEqual(false, isArtificialForest(input, 0, 6, 2));
}

test "is artificial forest top left width 3" {
    const input =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;
    try std.testing.expectEqual(true, isArtificialForest(input, 0, 6, 3));
}

test "is artificial forest top left width 5" {
    const input =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;
    try std.testing.expectEqual(true, isArtificialForest(input, 0, 6, 5));
}

test "top right tree scan width 3" {
    const input =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;
    try std.testing.expectEqual(true, isTopRightTree(input, 0, 6, 3));
}

test "bottom left tree scan width 3" {
    const input =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;

    try std.testing.expectEqual(true, isBottomLeftTree(input, 0, 6, 3));
}

test "bottom right tree scan width 3" {
    const input =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;

    try std.testing.expectEqual(true, isBottomRightTree(input, 0, 6, 3));
}

test "find five squares" {
    const input =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;

    try std.testing.expectEqual(@as(u64, 5), findSquares(input, 6));
}
