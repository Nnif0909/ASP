const std = @import("std");
const ctx = @import("context.zig");

pub const STACK_SIZE = 16 * 1024;

pub const Fiber = struct {
    context: ctx.Context = std.mem.zeroes(ctx.Context),
    stack: [STACK_SIZE]u8 align(16) = undefined,
    data: ?*anyopaque = null,
    next: ?*Fiber = null, // link used by the scheduler's queue

    /// Initialise in place. `rsp` points into `self.stack`, so a Fiber must
    /// never be copied or moved after this call.
    pub fn init(self: *Fiber, body: *const fn () void, data: ?*anyopaque) void {
        var sp: [*]u8 = &self.stack;
        sp += STACK_SIZE; // stack grows down: start at top
        sp = @ptrFromInt(@intFromPtr(sp) & ~@as(usize, 15)); // 16-byte aligned
        sp -= 128; // red zone
        sp -= 8; // entry offset, as if `call` pushed a return address

        self.context.rip = @ptrFromInt(@intFromPtr(body));
        self.context.rsp = sp;
        self.data = data;
    }

    pub fn getContext(self: *Fiber) *ctx.Context {
        return &self.context;
    }
};
