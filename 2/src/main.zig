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
    if (std.mem.eql(u8, assignment, "1")) {
        const distance = totalWaypointDistance(read_buf[0..906]);
        try stdout.print("Distance travelled by program: {d}", .{distance});
    } else if (std.mem.eql(u8, assignment, "2")) {
        var maxProgram: [906]u8 = @splat(0);
        maximizeProgramDistance(read_buf[0..906], &maxProgram);

        const distance = totalWaypointDistance(&maxProgram);
        try stdout.print("Maxxed out distance travelled by program: {d}", .{distance});
    }

    try stdout.flush();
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

test "max program vrvbvg" {
    const program = "vrvbvg";
    var maxProgram: [6]u8 = @splat(0);
    maximizeProgramDistance(program, &maxProgram);
    try std.testing.expectEqualStrings("rvvvbg", &maxProgram);
}

test "max program groovyyoyo" {
    const program = "groovyyoyo";
    var maxProgram: [10]u8 = @splat(0);
    maximizeProgramDistance(program, &maxProgram);
    try std.testing.expectEqual(@as(u64, 55), totalWaypointDistance(&maxProgram));
}
test "max program roygbvroygbvroygbv" {
    const program = "roygbvroygbvroygbv";
    var maxProgram: [18]u8 = @splat(0);
    maximizeProgramDistance(program, &maxProgram);
    try std.testing.expectEqual(@as(u64, 103), totalWaypointDistance(&maxProgram));
}

pub fn maximizeProgramDistance(program: []const u8, maxProgram: [*]u8) void {
    var rCount: u64 = 0;
    var oCount: u64 = 0;
    var yCount: u64 = 0;
    var gCount: u64 = 0;
    var bCount: u64 = 0;
    var vCount: u64 = 0;

    for (program) |waypoint| {
        if (waypoint == 'r') {
            rCount += 1;
        }
        if (waypoint == 'o') {
            oCount += 1;
        }
        if (waypoint == 'y') {
            yCount += 1;
        }
        if (waypoint == 'g') {
            gCount += 1;
        }
        if (waypoint == 'b') {
            bCount += 1;
        }
        if (waypoint == 'v') {
            vCount += 1;
        }
    }

    var index: usize = 0;

    while (rCount > 0) {
        maxProgram[index] = 'r';
        rCount -= 1;
        index += 1;
    }

    while (vCount > 0) {
        maxProgram[index] = 'v';
        vCount -= 1;
        index += 1;
    }

    while (bCount > 0) {
        maxProgram[index] = 'b';
        bCount -= 1;
        index += 1;
    }

    while (gCount > 0) {
        maxProgram[index] = 'g';
        gCount -= 1;
        index += 1;
    }

    while (yCount > 0) {
        maxProgram[index] = 'y';
        yCount -= 1;
        index += 1;
    }

    while (oCount > 0) {
        maxProgram[index] = 'o';
        oCount -= 1;
        index += 1;
    }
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
