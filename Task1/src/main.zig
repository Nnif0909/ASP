const std = @import("std");
const Io = std.Io;
const os = std.os;
const Zig_EQ_Test = @import("Zig_EQ_Test");
const c = @import("c");

const Context = extern struct {
    rip: ?*anyopaque,
    rsp: ?*anyopaque,
    rbx: ?*anyopaque,
    rbp: ?*anyopaque,
    r12: ?*anyopaque,
    r13: ?*anyopaque,
    r14: ?*anyopaque,
    r15: ?*anyopaque,
};

extern fn get_context(ctx: *Context) c_int;
extern fn set_context(ctx: *Context) void;

var moo: Context = std.mem.zeroes(Context);
var goo_data: [4096]u8 = undefined; // foo will access keep global

pub fn foo() callconv(.c) noreturn {
    std.debug.print("you called foo!", .{});
    set_context(&moo);
    std.process.exit(0);
}

fn goo() callconv(.c) noreturn {
    std.debug.print("you called goo\n", .{});
    std.process.exit(0);
}

pub fn main() void {
    std.debug.print("Hi Hello Finn How Are You WEWEWEWEWEOWOWOEOOWOOOEW", .{});

    // foo!
    var foo_data: [4096]u8 = undefined;
    var foo_sp: [*]u8 = &foo_data; //pointer!
    foo_sp = @ptrFromInt(@intFromPtr(foo_sp) & ~@as(usize, 15));
    foo_sp -= 128;

    // goo!
    var goo_sp: [*]u8 = &goo_data; //pointer!
    goo_sp = @ptrFromInt(@intFromPtr(goo_sp) & ~@as(usize, 15));
    goo_sp -= 128;

    moo.rip = @ptrCast(@constCast(&goo));
    moo.rsp = goo_sp;

    var foo_ctxt: Context = std.mem.zeroes(Context);
    foo_ctxt.rip = @ptrCast(@constCast(&foo));
    foo_ctxt.rsp = @ptrCast(foo_sp);

    set_context(&foo_ctxt);
}
