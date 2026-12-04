const std = @import("std");
const ctx = @import("context.zig");
const Fiber = @import("fiber.zig").Fiber;

pub const Scheduler = struct {
    head: ?*Fiber = null,
    tail: ?*Fiber = null,
    current: ?*Fiber = null,
    context: ctx.Context = std.mem.zeroes(ctx.Context),

    pub fn spawn(self: *Scheduler, f: *Fiber) void {
        f.next = null;
        if (self.tail) |t| {
            t.next = f;
        } else {
            self.head = f;
        }
        self.tail = f;
    }

    fn pop(self: *Scheduler) ?*Fiber {
        const f = self.head orelse return null;
        self.head = f.next;
        if (self.head == null) self.tail = null;
        f.next = null;
        return f;
    }

    pub fn doIt(self: *Scheduler) void {
        _ = ctx.get_context(&self.context);
        if (self.pop()) |f| {
            self.current = f;
            ctx.set_context(f.getContext());
        }
        self.current = null;
    }

    pub fn exit(self: *Scheduler) noreturn {
        ctx.set_context(&self.context);
        unreachable;
    }
}; // <- struct ends here

// ---- global scheduler and public API (file level) ----
pub var s: Scheduler = .{};

pub fn spawn(f: *Fiber) void {
    s.spawn(f);
}

pub fn doIt() void {
    s.doIt();
}

pub fn fiberExit() noreturn {
    s.exit();
}

pub fn getData() ?*anyopaque {
    return if (s.current) |f| f.data else null;
}

pub fn getDataAs(comptime T: type) *T {
    return @ptrCast(@alignCast(s.current.?.data.?));
}

// ---- tests (file level) ----
var order: [4]u8 = undefined;
var n: usize = 0;

fn a() void {
    order[n] = 1;
    n += 1;
    fiberExit();
}
fn b() void {
    order[n] = 2;
    n += 1;
    fiberExit();
}

test "fibers run in FIFO order" {
    n = 0;
    var fa: Fiber = .{};
    fa.init(a, null);
    var fb: Fiber = .{};
    fb.init(b, null);
    spawn(&fb);
    spawn(&fa);
    doIt();
    try std.testing.expectEqualSlices(u8, &.{ 2, 1 }, order[0..n]);
}

test "empty queue returns immediately" {
    doIt();
}

test "get_data returns the pointer given at creation" {
    var v: i32 = 7;
    const Check = struct {
        fn body() void {
            getDataAs(i32).* += 1;
            fiberExit();
        }
    };
    var f: Fiber = .{};
    f.init(Check.body, &v);
    spawn(&f);
    doIt();
    try std.testing.expectEqual(@as(i32, 8), v);
}
