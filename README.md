Co-op fiber scheduler
---------------------



In build.zig, the test binary is linked explicitly, instead of implicetly 
(1)In context.zig, a few type changes made the difference. Like a normal struct had to become an extern struct, pointers from optional u64 to optional anyopaque, u64 claims an 8-byte alignment. 

I access the variable through a *volatile pointer so the compiler doesnt get confused and repeat infitnately.
Setting up the stack was bad. The handout only says to add 4096 to the array's address. Figuring out the alignment that i needed for the stack, including redzone, the stack ends up aligned with the red zone and -8 bytes (8 bytes bigger).

(3)The stack pointer has to start at the top of the array and work downwards. (4)A fiber entered through a new context has to print and then exit cleanly, because it has no return address and would otherwise run into garbage. Pass contexts by pointer rather than by value, so set_context loads the saved registers and not a copy. The stack pointer has to start at the top of the array and work downwards. A fiber entered through a new context has to print and then exit cleanly, because it has no return address and would otherwise run into garbage. I made the contexts global so one function can reach another's, and I use a helper function to build each stack.

The SP starts at top and works down, then fiber is created throough a new context the exits. Contexts are passed by pointer so real vA fiber must never be copied after it is initialised as it holds its own pointer.
(2)The scheduler is a loop built from get_context and set_context, scheduler is global because fiber bodies take no parameters. Shared data can live safely in main, because doIt doesn't return until every fiber has finished.

Task 3 adds yield. Ending a fiber discards it, while yielding saves its context first and puts it back in the queue. Using swap_context makes yield return only once, no need for volatile guards everywhere. Fibers write into global variables, for testing, so the main stack can run the assertions after doIt returns.



(1)
pub extern fn get_context(ctx: [*c]Context) i32;
pub extern fn set_context(ctx: [*c]Context) void;
Changed to 
extern fn get_context(ctx: *Context) c_int;
extern fn set_context(ctx: *Context) void;

(2)
pub fn doIt(self: *Scheduler) void {
    _ = ctx.get_context(&self.context);        // loop head: fiberExit lands back here
    if (self.pop()) |f| {
        self.current = f;
        ctx.set_context(f.getContext());       // jump into the fiber
    }
    self.current = null;                       // queue empty, so doIt returns
}

pub fn exit(self: *Scheduler) noreturn {
    ctx.set_context(&self.context);            // jump back to the loop head
    unreachable;
}

(3)
pub var s: Scheduler = .{};

pub fn fiberExit() noreturn { s.exit(); }

pub fn main() void {
    var d: i32 = 10;               // lives in main's frame
    var f2: Fiber = .{};
    f2.init(func2, &d);
    var f1: Fiber = .{};
    f1.init(func1, &d);
    sched.spawn(&f1);
    sched.spawn(&f2);
    sched.doIt();                  // doesn't return until both fibers finish
}                                  // d stays valid for all of that time

(4)
var sp: [*]u8 = &self.stack;
sp += STACK_SIZE;                                          // top of the array
sp = @ptrFromInt(@intFromPtr(sp) & ~@as(usize, 15));       // align down to 16
sp -= 128;                                                 // red zone
sp -= 8;                                                   // fake return-address slot













extern fn fiber_exit() noreturn;
extern fn getDATA() ?*anyopaque;
extern fn yield() void;
extern fn spawn(
    function: *const fn () void,
    data: ?*anyopaque,
) void;
extern fn doIT() void;


fn func1() void {
    std.debug.print("fiber 1\n", .{});
    fiber_exit();
}

fn func2() void {
    std.debug.print("fiber 2\n", .{});
    fiber_exit();
}

pub fn main() !void {
    var f1 = Fiber.init(func1);
    var f2 = Fiber.init(func2);

    try spawn(&f1);
    try spawn(&f2);

    doIt();
}


learn it


task 2

throguh fiber 1

const std = @import("std");
const ctx = @import("context.zig");
const Fiber = @import("fiber.zig").Fiber;

fn foo() void {
    std.debug.print("you called foo\n", .{});
    std.process.exit(0); // no scheduler yet, so exit directly
}

pub fn main() void {
    var f: Fiber = .{};
    f.init(foo, null);
    ctx.set_context(f.getContext());
}

tests.root_module.addLibraryPath(.{ .cwd_relative = "/opt/asp/lib" });   // <- DELETE
tests.root_module.linkSystemLibrary("context", .{});  