const std = @import("std");
const sched = @import("scheduler.zig");
const Fiber = @import("fiber.zig").Fiber;

fn func1() void { std.debug.print("fiber 1\n", .{}); sched.fiberExit(); }
fn func2() void { std.debug.print("fiber 2\n", .{}); sched.fiberExit(); }

pub fn main() void {
    var f2: Fiber = .{}; f2.init(func2, null);
    var f1: Fiber = .{}; f1.init(func1, null);

    sched.spawn(&f1);
    sched.spawn(&f2);
    sched.doIt();
}