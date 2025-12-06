const std = @import("std");

const Rotation = struct {
    const DirectionType = enum { Left, Right };
    directon: DirectionType,
    magnitude: u32,
};

fn parse(input: []const u8, rotation: *Rotation) !void {
    if (input.len < 2) {
        return error{InvalidInput}.InvalidInput;
    }

    var dir: Rotation.DirectionType = undefined;
    if (input[0] == 'L') {
        dir = Rotation.DirectionType.Left;
    } else {
        dir = Rotation.DirectionType.Right;
    }

    const mag = try std.fmt.parseInt(u32, input[1..], 10);
    rotation.* = Rotation{ .directon = dir, .magnitude = mag };
}

fn solve(rotations: std.ArrayList(Rotation), comptime part: enum { Part1, Part2 }) u32 {
    var ans: u32 = 0;

    var dial: u32 = 50;
    for (rotations.items) |rot| {
        switch (rot.directon) {
            .Right => {
                const current = dial + rot.magnitude;
                dial = current % 100;
                if (part == .Part2) {
                    ans += current / 100;
                }
            },
            // .Left => {
            //     if (dial > rot.magnitude) {
            //         dial = dial - rot.magnitude;
            //     } else if (dial == rot.magnitude % 100) {
            //         dial = 0;
            //         ans += 1 + (rot.magnitude / 100);
            //     } else if (dial > rot.magnitude % 100) {
            //         dial = dial - (rot.magnitude % 100);
            //         ans += 1;
            //     } else {
            //         dial = 100 - (rot.magnitude % 100) + dial;
            //         ans += 1 + (rot.magnitude / 100);
            //     }
            // },
            .Left => {
                if (part == .Part2) {
                    if (dial == 0) {
                        ans += rot.magnitude / 100;
                    } else if (dial <= rot.magnitude) {
                        ans += 1 + (rot.magnitude - dial) / 100;
                    }
                }

                if (rot.magnitude % 100 > dial) {
                    dial = 100 - (rot.magnitude % 100) + dial;
                } else {
                    dial = dial - (rot.magnitude % 100);
                }
            },
        }
        if (part == .Part1 and dial == 0) {
            ans += 1;
        }
        //std.debug.print("after rot: {}, dial: {} ans: {} \n", .{ rot, dial, ans });
    }
    return ans;
}

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();

    var alloc = gpa.allocator();

    const buffer = try alloc.alloc(u8, 20 * 1000);
    defer alloc.free(buffer);

    const input = try std.fs.cwd().readFile("input.txt", buffer);

    var lines = std.mem.splitScalar(u8, input, '\n');

    var rotations: std.ArrayList(Rotation) = .empty;
    defer rotations.deinit(alloc);

    while (lines.next()) |line| {
        if (line.len < 1) {
            continue;
        }

        const rot = try rotations.addOne(alloc);

        try parse(line, rot);
    }

    std.debug.print("part1 solution: {}, expected: 1076\n", .{solve(rotations, .Part1)});
    std.debug.print("part2 solution: {}, expected: 6379\n", .{solve(rotations, .Part2)});
}
