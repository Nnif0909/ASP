//! Declarations for the provided libcontext assembly library.
pub const Context = extern struct {
    rip: ?*anyopaque,
    rsp: ?*anyopaque,
    rbx: ?*anyopaque,
    rbp: ?*anyopaque,
    r12: ?*anyopaque,
    r13: ?*anyopaque,
    r14: ?*anyopaque,
    r15: ?*anyopaque,
};
pub extern fn get_context(c: *Context) c_int;
pub extern fn set_context(c: *Context) void;
