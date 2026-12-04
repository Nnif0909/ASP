// imports
const std = @import("std");
const Io = std.Io;
const Zig_EQ_Test = @import("Zig_EQ_Test");
const c = @import("c");

// lil' lib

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
// functions from context.h
extern fn get_context(ctx: *Context) c_int;
extern fn set_context(ctx: *Context) void;

pub fn main() void{
    var x: i32 = 0; // zig too new for volatile, im sorry? must be i/o interactions...
    var co: Context = undefined;
    _ = get_context(&co); // set save state
    std.debug.print(("Zig and Zag, but never both... \n"), .{});
    if (x == 0) {
        x = (x+1);
        set_context(&co);
    }
}

