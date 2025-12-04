// Solution for day 1
// Build me:
// zig build-exe 1.zig

const std = @import("std");
const mem = std.mem;
const heap = std.heap;
const debug = std.debug;
const fmt = std.fmt;
const math = std.math;

const panic = debug.panic;
const print = debug.print;
const assert = debug.assert;

const Arena = heap.ArenaAllocator;
const Allocator = mem.Allocator;

pub fn main() void {
    // @rem(-103, 100) = -3
    // @mod(-103, 100) = 97
    var arena = Arena.init(heap.page_allocator);
    const allocator = arena.allocator();
    var input = read_input(allocator);
    var password: i32 = 0;
    var dial: i32 = 50;
    while (input.len > 1) {
        const line_end = mem.indexOfPosLinear(u8, input, 0, "\n") orelse break;
        const direction: i32 = if (input[0] == 'R') 1 else -1;
        var rotation = fmt.parseInt(i32, input[1..line_end], 10) catch unreachable;
        password += @divFloor(rotation, 100);
        rotation = @rem(rotation, 100);
        const rotated_dial = dial + rotation * direction;
        if (rotated_dial >= 100 or (rotated_dial <= 0 and dial != 0)) {
            password += 1;
        }
        dial = @mod(rotated_dial, 100);
        input = input[line_end + 1 ..];
    }
    std.debug.print("Password is: {d}\n", .{password});
}

/// TIL: I/O interface is a brainfuck
fn read_input(allocator: Allocator) []u8 {
    const cwd = std.fs.cwd();
    const file = cwd.openFile("1.input", .{ .mode = .read_only }) catch @panic("bruh");
    defer file.close();
    const stat = file.stat() catch @panic("bruh2");
    const buffer = allocator.alloc(u8, stat.size) catch @panic("zig programs operate **correctly** even in the craziest edge-cases, like OOM!");
    const bytes_read = file.read(buffer) catch @panic("yare yare");
    assert(bytes_read == stat.size);
    return buffer;
}
