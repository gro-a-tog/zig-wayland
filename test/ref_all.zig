const std = @import("std");
const wayland = @import("wayland");

// Reference each generated interface and its declarations. The examples,
// built alongside, exercise the API in use.
test {
    refInterfaces(wayland.client.wl);
    refInterfaces(wayland.server.wl);
}

fn refInterfaces(comptime namespace: type) void {
    std.testing.refAllDecls(namespace);
    inline for (@typeInfo(namespace).@"struct".decl_names) |name| {
        const decl = @field(namespace, name);
        if (@TypeOf(decl) == type) switch (@typeInfo(decl)) {
            .@"struct", .@"opaque", .@"enum", .@"union" => std.testing.refAllDecls(decl),
            else => {},
        };
    }
}

// Generic and inline, the event loop helpers escape refAllDecls; call them.
test "event loop fd sources" {
    const wl = wayland.server.wl;
    const linux = std.os.linux;

    const loop = try wl.EventLoop.create();
    defer loop.destroy();

    var fds: [2]linux.fd_t = undefined;
    try std.testing.expectEqual(.SUCCESS, linux.errno(linux.pipe(&fds)));
    defer for (fds) |fd| {
        _ = linux.close(fd);
    };

    const Seen = struct {
        mask: ?wl.EventMask = null,

        fn handle(_: c_int, mask: wl.EventMask, seen: *@This()) c_int {
            seen.mask = mask;
            return 0;
        }
    };
    var seen: Seen = .{};
    const source = try loop.addFd(*Seen, fds[0], .{ .readable = true }, Seen.handle, &seen);
    defer source.remove();
    try source.fdUpdate(.{ .readable = true });

    try std.testing.expectEqual(1, linux.write(fds[1], "x", 1));
    try loop.dispatch(0);
    try std.testing.expect(seen.mask.?.readable);
}
