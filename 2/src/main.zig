const std = @import("std");
const Io = std.Io;

const _2 = @import("_2");
const Waypoint = enum {
    orange,
    yellow,
    green,
    blue,
    violet,
};

pub fn main(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();

    const args = try init.minimal.args.toSlice(arena);
    const filename = args[2];
    const assignment = args[1];

    std.debug.print("Advent of Code 2026 in Zig Day 2 {s}/2 {s}\n\n", .{ assignment, filename });

    // In order to do I/O operations need an `Io` instance.
    const io = init.io;
    var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
    defer file.close(io);

    var read_buf: [907]u8 = undefined;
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
    const distance = totalWaypointDistance(read_buf[0..906]);

    try stdout.print("Distance travelled by program: {d}", .{distance});
    try stdout.flush(); // Don't forget to flush!
}

test "next waypoint r to r" {
    try std.testing.expectEqual(6, nextWaypoint(0, 0));
}

test "next waypoint r to o" {
    try std.testing.expectEqual(1, nextWaypoint(0, 1));
}

test "next waypoint r to v" {
    try std.testing.expectEqual(5, nextWaypoint(0, 5));
}

test "next waypoint v to b" {
    try std.testing.expectEqual(5, nextWaypoint(5, 4));
}

test "robot test program roygbv" {
    const program = "roygbv";
    try std.testing.expectEqual(@as(u64, 11), totalWaypointDistance(program));
}

test "robot test program vbgyor" {
    const program = "vbgyor";
    try std.testing.expectEqual(@as(u64, 30), totalWaypointDistance(program));
}

test "robot test program vvvvvv" {
    const program = "vvvvvv";
    try std.testing.expectEqual(@as(u64, 35), totalWaypointDistance(program));
}

pub fn totalWaypointDistance(program: []const u8) u64 {
    var currentWaypoint: u8 = 0;
    var distance: u64 = 0;
    var counter: u64 = 0;
    for (program) |waypoint| {
        const nextWaypointValue = waypointValue(waypoint);
        distance += nextWaypoint(currentWaypoint, nextWaypointValue);
        currentWaypoint = nextWaypointValue;
        counter += 1;
    }
    std.debug.print("Scanned total {d} waypoints.\n", .{counter});
    return distance;
}

pub fn nextWaypoint(
    currentWaypoint: u8,
    waypoint: u8,
) u64 {
    if (waypoint == currentWaypoint) {
        return 6;
    }
    if (waypoint > currentWaypoint) {
        return waypoint - currentWaypoint;
    }
    if (waypoint < currentWaypoint) {
        return 6 - (currentWaypoint - waypoint);
    }
    return 0;
}

pub fn waypointValue(waypointChar: u8) u8 {
    if (waypointChar == 'r') {
        return 0;
    }
    if (waypointChar == 'o') {
        return 1;
    }
    if (waypointChar == 'y') {
        return 2;
    }
    if (waypointChar == 'g') {
        return 3;
    }
    if (waypointChar == 'b') {
        return 4;
    }
    if (waypointChar == 'v') {
        return 5;
    }
    return 255;
}
